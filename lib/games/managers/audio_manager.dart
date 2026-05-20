import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../../data/models/asset_slot.dart';
import '../../data/services/storage_service.dart';

/// Plays SFX from either bundled assets or device file paths. We pool a few
/// AudioPlayer instances so overlapping sounds (e.g. flap + tap + meme) don't
/// fight each other for a single channel.
class AudioManager {
  static const _poolSize = 4;
  final List<AudioPlayer> _pool = List.generate(_poolSize, (_) => AudioPlayer());
  int _next = 0;
  final Map<String, AssetSlotValue> _slots = {};

  void register(AssetSlotValue v) => _slots[v.slotId] = v;

  Future<void> play(String slotId, {double volume = 1.0}) async {
    if (!StorageService.sfxEnabled) return;
    final v = _slots[slotId];
    if (v == null || v.isEmpty) return;
    final player = _pool[_next % _poolSize];
    _next++;
    try {
      await player.stop();
      await player.setVolume(volume);
      if (v.filePath != null) {
        await player.play(DeviceFileSource(v.filePath!));
      } else if (v.assetKey != null) {
        // Asset key looks like 'assets/sounds/foo.mp3'. AssetSource expects
        // the path relative to the `assets/` folder (e.g. 'sounds/foo.mp3').
        final key = v.assetKey!.replaceFirst('assets/', '');
        await player.play(AssetSource(key));
      }
    } catch (e) {
      debugPrint('[AudioManager] play $slotId failed: $e');
    }
  }

  Future<void> dispose() async {
    for (final p in _pool) {
      await p.dispose();
    }
  }
}
