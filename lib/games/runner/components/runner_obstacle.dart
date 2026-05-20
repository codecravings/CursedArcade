import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';

class RunnerObstacle extends PositionComponent
    with CollisionCallbacks, HasGameReference {
  final Sprite? sprite;
  final double speedRef;
  RunnerObstacle({required this.sprite, required this.speedRef});

  @override
  Future<void> onLoad() async {
    super.onLoad();
    anchor = Anchor.bottomCenter;
    size = Vector2(60, 80);
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    x -= speedRef * dt;
    if (x < -100) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final r = Rect.fromLTWH(0, 0, size.x, size.y);
    if (sprite != null) {
      sprite!.renderRect(canvas, r);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(8)),
        Paint()..color = CursedColors.danger,
      );
      canvas.drawRect(
        Rect.fromLTWH(8, size.y * 0.4, size.x - 16, 4),
        Paint()..color = Colors.white,
      );
    }
  }
}
