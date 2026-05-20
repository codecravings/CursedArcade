import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/game_constants.dart';
import '../../../core/theme/colors.dart';

/// A pair of obstacles (top & bottom) with a passable gap. Scrolls left.
class PipePair extends PositionComponent with HasGameReference {
  static const _width = 80.0;
  final Sprite? sprite;
  late final double _gapY;
  bool _scored = false;

  /// Called once when the player has fully passed the pipes.
  final VoidCallback onPass;

  PipePair({required this.sprite, required this.onPass});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(_width, game.size.y);
    final rng = Random();
    // Random gap center, clamped away from screen edges.
    _gapY = 120 + rng.nextDouble() * (game.size.y - 240);
    position = Vector2(game.size.x + _width, 0);

    final topH = _gapY - GameTuning.flappyPipeGap / 2;
    final botY = _gapY + GameTuning.flappyPipeGap / 2;
    final botH = game.size.y - botY;

    add(_Pipe(
      sprite: sprite,
      flipped: true,
      position: Vector2(0, 0),
      size: Vector2(_width, topH),
    ));
    add(_Pipe(
      sprite: sprite,
      flipped: false,
      position: Vector2(0, botY),
      size: Vector2(_width, botH),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    x -= GameTuning.flappyPipeSpeed * dt;
    if (!_scored && x + _width < game.size.x / 2 - 30) {
      _scored = true;
      onPass();
    }
    if (x < -_width * 2) removeFromParent();
  }
}

class _Pipe extends PositionComponent with CollisionCallbacks {
  final Sprite? sprite;
  final bool flipped;
  _Pipe({
    required this.sprite,
    required this.flipped,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    if (sprite != null) {
      // Repeat the user image along the height with cover-fit
      canvas.save();
      if (flipped) {
        canvas.translate(0, size.y);
        canvas.scale(1, -1);
      }
      final p = Paint();
      sprite!.renderRect(canvas, rect, overridePaint: p);
      canvas.restore();
    } else {
      final p = Paint()..color = CursedColors.lime;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        p,
      );
      // Cap detail
      final capRect = flipped
          ? Rect.fromLTWH(-4, size.y - 18, size.x + 8, 18)
          : Rect.fromLTWH(-4, 0, size.x + 8, 18);
      canvas.drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(6)),
        Paint()..color = CursedColors.violet,
      );
    }
  }
}
