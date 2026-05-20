import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/haptics.dart';
import '../../data/models/asset_slot.dart';
import '../../data/models/game_preset.dart';
import '../../data/services/storage_service.dart';
import '../components/parallax_bg.dart';
import '../managers/audio_manager.dart';
import '../managers/chaos_manager.dart';
import '../managers/score_manager.dart';
import '../managers/sprite_manager.dart';

/// Base class for every Cursed Arcade game. Wires up:
///   - Sprite + audio managers
///   - Chaos / score managers
///   - Background
///   - Overlay routing (HUD, Pause, GameOver)
///
/// Subclasses implement [buildGame] for their actual mechanics.
abstract class CursedGame extends FlameGame {
  CursedGame({required this.preset});

  final GamePreset preset;
  final sprites = SpriteManager();
  final audio = AudioManager();
  late final ScoreManager scores;
  late final ChaosManager chaos;

  // Public overlay keys (subclasses can show/hide via overlays.add/remove).
  static const hudOverlay = 'hud';
  static const pauseOverlay = 'pause';
  static const gameOverOverlay = 'game_over';
  static const winOverlay = 'win';

  bool _running = true;
  bool get running => _running;

  /// Templates can override to set a SFX slot the ChaosManager will trigger
  /// as the "honk" event. Default: any sound-ish slot they have.
  String? findChaosHonkSlot() {
    for (final v in preset.slots.values) {
      if (!v.isEmpty && (v.filePath != null || v.assetKey != null)) {
        // crude check: anything not the player/enemy sprite
        if (v.slotId.startsWith('sfx_')) return v.slotId;
      }
    }
    return null;
  }

  /// Meme text bank: pull from any `text` / `textPack` slots in the preset.
  List<String> get memeTextPool {
    final pool = <String>[];
    for (final v in preset.slots.values) {
      if (v.text != null && v.text!.trim().isNotEmpty) pool.add(v.text!);
      if (v.texts != null) pool.addAll(v.texts!);
    }
    return pool;
  }

  AssetSlotValue? slot(String id) => preset.slots[id];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    scores = ScoreManager(highScore: preset.highScore);

    // Load all sprite/background slots.
    for (final v in preset.slots.values) {
      if (v.isEmpty) continue;
      if (v.filePath != null || v.assetKey != null) {
        await sprites.load(v);
      }
      audio.register(v);
    }

    // Background — first available BG slot OR gradient fallback.
    AssetSlotValue? bgSlot;
    for (final v in preset.slots.values) {
      if (v.slotId == 'background' && !v.isEmpty) {
        bgSlot = v;
        break;
      }
    }
    add(ChaosBackground(
      slot: bgSlot,
      gradientSeed: preset.id.hashCode,
    ));

    chaos = ChaosManager();
    add(chaos);

    overlays.add(hudOverlay);

    await buildGame();
  }

  /// Subclasses implement their gameplay setup here.
  Future<void> buildGame();

  /// Helper: subclasses call this on milestone score events.
  void onScoreMilestone() {
    chaos.boost();
    if (StorageService.hapticsEnabled) Haptics.success();
  }

  /// End-of-run. [won] decides which overlay we show.
  void endRun({required bool won}) {
    if (!_running) return;
    _running = false;
    pauseEngine();
    if (StorageService.hapticsEnabled) {
      won ? Haptics.success() : Haptics.rage();
    }
    overlays.add(won ? winOverlay : gameOverOverlay);
  }

  void restart() {
    // Caller (UI screen) should rebuild the game instance — simpler than
    // tearing down every component cleanly. We expose this hook so overlays
    // can request a reset without knowing about the screen.
    onRestartRequested?.call();
  }

  VoidCallback? onRestartRequested;

  @override
  void onRemove() {
    audio.dispose();
    sprites.dispose();
    super.onRemove();
  }
}
