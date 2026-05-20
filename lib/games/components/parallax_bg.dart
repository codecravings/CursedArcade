import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/utils/image_utils.dart';
import '../../data/models/asset_slot.dart';

/// Full-screen background. If the user supplied a custom image, we use it.
/// Otherwise we draw a chaotic gradient based on the preset's template type.
class ChaosBackground extends PositionComponent with HasGameReference {
  final AssetSlotValue? slot;
  final int gradientSeed;
  ui.Image? _img;

  ChaosBackground({this.slot, this.gradientSeed = 0});

  @override
  Future<void> onLoad() async {
    super.onLoad();
    priority = -1000;
    size = game.size;
    if (slot != null) {
      try {
        if (slot!.filePath != null) {
          _img = await ImageUtils.decodeFile(slot!.filePath!);
        } else if (slot!.assetKey != null) {
          _img = await ImageUtils.decodeAsset(slot!.assetKey!);
        }
      } catch (_) {
        _img = null;
      }
    }
  }

  @override
  void onGameResize(Vector2 newSize) {
    super.onGameResize(newSize);
    size = newSize;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    if (_img != null) {
      // Cover fit
      final srcRatio = _img!.width / _img!.height;
      final dstRatio = size.x / size.y;
      Rect src;
      if (srcRatio > dstRatio) {
        final w = _img!.height * dstRatio;
        final dx = (_img!.width - w) / 2;
        src = Rect.fromLTWH(dx, 0, w, _img!.height.toDouble());
      } else {
        final h = _img!.width / dstRatio;
        final dy = (_img!.height - h) / 2;
        src = Rect.fromLTWH(0, dy, _img!.width.toDouble(), h);
      }
      canvas.drawImageRect(_img!, src, rect, Paint());
      // Slight dark vignette so HUD text is always readable.
      canvas.drawRect(
        rect,
        Paint()..color = Colors.black.withOpacity(0.25),
      );
    } else {
      final pair = CursedColors.chaosGradients[
          gradientSeed.abs() % CursedColors.chaosGradients.length];
      final paint = Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.x, size.y),
          pair,
        );
      canvas.drawRect(rect, paint);
    }
  }
}
