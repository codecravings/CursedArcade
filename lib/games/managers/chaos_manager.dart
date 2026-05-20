import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/colors.dart';
import '../../data/services/storage_service.dart';
import '../base/cursed_game.dart';
import '../components/meme_text.dart';

/// The brainrot engine.
///
/// Periodically fires absurd events to make every run feel different and
/// clip-worthy. Intensity scales with the user's chaos slider AND with
/// score milestones — late game gets unhinged on purpose.
class ChaosManager extends Component with HasGameReference<CursedGame> {
  final Random _rng = Random();
  double _timer = 0;
  double _nextAt = 4;
  int _milestoneBoost = 0;

  List<String> get _texts {
    final custom = game.memeTextPool;
    return custom.isNotEmpty ? custom : AppStrings.defaultMemeTexts;
  }

  /// Call when a score milestone hits — temporarily ramps frequency.
  void boost() {
    _milestoneBoost += 3;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _timer += dt;
    if (_timer < _nextAt) return;
    _timer = 0;
    _scheduleNext();
    if (StorageService.chaosLevel <= 0.05) return;
    _fire();
  }

  void _scheduleNext() {
    final min = GameTuning.chaosBaseIntervalMin;
    final max = GameTuning.chaosBaseIntervalMax;
    final base = max - (max - min) * StorageService.chaosLevel.clamp(0, 1);
    final boostMult = _milestoneBoost > 0 ? 0.4 : 1.0;
    _nextAt = (base + _rng.nextDouble() * 2) * boostMult;
    if (_milestoneBoost > 0) _milestoneBoost--;
  }

  void _fire() {
    final pick = _rng.nextInt(100);
    if (pick < 55) {
      _memeTextPop();
    } else if (pick < 80) {
      _borderFlash();
    } else if (pick < 92) {
      _airHorn();
    } else {
      _whiteFlash();
    }
  }

  void _memeTextPop() {
    final text = _texts[_rng.nextInt(_texts.length)];
    final size = game.size;
    final pos = Vector2(
      40 + _rng.nextDouble() * (size.x - 80),
      80 + _rng.nextDouble() * (size.y * 0.5),
    );
    final color = [
      CursedColors.lime,
      CursedColors.hotPink,
      CursedColors.cyan,
      CursedColors.sun,
    ][_rng.nextInt(4)];
    game.add(MemeTextBurst(text: text, position: pos, color: color));
  }

  void _borderFlash() {
    // 4 thin rectangles around the edge that pulse — works without a camera.
    final color = [
      CursedColors.hotPink,
      CursedColors.lime,
      CursedColors.cyan,
    ][_rng.nextInt(3)];
    final size = game.size;
    const thickness = 12.0;
    final pieces = <RectangleComponent>[
      RectangleComponent(
          size: Vector2(size.x, thickness),
          position: Vector2.zero(),
          paint: Paint()..color = color,
          priority: 9000),
      RectangleComponent(
          size: Vector2(size.x, thickness),
          position: Vector2(0, size.y - thickness),
          paint: Paint()..color = color,
          priority: 9000),
      RectangleComponent(
          size: Vector2(thickness, size.y),
          position: Vector2.zero(),
          paint: Paint()..color = color,
          priority: 9000),
      RectangleComponent(
          size: Vector2(thickness, size.y),
          position: Vector2(size.x - thickness, 0),
          paint: Paint()..color = color,
          priority: 9000),
    ];
    for (final p in pieces) {
      p.add(OpacityEffect.fadeOut(
        EffectController(duration: 0.4),
        onComplete: p.removeFromParent,
      ));
      game.add(p);
    }
  }

  void _airHorn() {
    final sfx = game.findChaosHonkSlot();
    if (sfx != null) {
      game.audio.play(sfx, volume: 0.55);
    }
  }

  void _whiteFlash() {
    final overlay = RectangleComponent(
      size: game.size,
      paint: Paint()..color = Colors.white.withOpacity(0.55),
      priority: 9999,
    );
    overlay.add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.2),
        onComplete: overlay.removeFromParent,
      ),
    );
    game.add(overlay);
  }
}
