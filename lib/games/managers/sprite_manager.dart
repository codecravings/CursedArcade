import 'dart:ui' as ui;

import 'package:flame/sprite.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/image_utils.dart';
import '../../data/models/asset_slot.dart';

/// Loads sprites either from a bundled asset key or from a device file path.
/// Caches per-game so reload during runtime is free.
///
/// **Why custom?** Flame's `Images` cache is asset-bundle-centric. User photos
/// live outside the bundle, so we sidestep with raw `ui.Image` → `Sprite`.
class SpriteManager {
  final Map<String, Sprite> _cache = {};

  Sprite? get(String slotId) => _cache[slotId];

  Future<Sprite?> load(AssetSlotValue v) async {
    try {
      ui.Image image;
      if (v.filePath != null) {
        image = await ImageUtils.decodeFile(v.filePath!);
      } else if (v.assetKey != null) {
        image = await ImageUtils.decodeAsset(v.assetKey!);
      } else {
        return null;
      }
      final sprite = Sprite(image);
      _cache[v.slotId] = sprite;
      return sprite;
    } catch (e, st) {
      debugPrint('[SpriteManager] failed slot=${v.slotId}: $e\n$st');
      return null;
    }
  }

  void dispose() {
    // ui.Image instances are reference-counted by Skia; clearing refs is enough.
    _cache.clear();
  }
}
