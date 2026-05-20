import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/game_constants.dart';
import '../../../core/theme/colors.dart';

class RunnerPlayer extends SpriteComponent
    with CollisionCallbacks, HasGameReference {
  RunnerPlayer({Sprite? sprite, required this.groundY})
      : super(
          sprite: sprite,
          size: Vector2(72, 72),
          anchor: Anchor.bottomCenter,
        );

  final double groundY;
  double vy = 0;
  bool grounded = true;
  bool alive = true;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    position = Vector2(120, groundY);
    add(RectangleHitbox(
      size: size * 0.8,
      position: Vector2(size.x * 0.1, size.y * 0.1),
    ));
    if (sprite == null) add(_FallbackSquare(size: size));
  }

  void jump() {
    if (!alive || !grounded) return;
    vy = GameTuning.runnerJumpVelocity;
    grounded = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!alive) return;
    vy += GameTuning.runnerGravity * dt;
    y += vy * dt;
    if (y >= groundY) {
      y = groundY;
      vy = 0;
      grounded = true;
    }
  }
}

class _FallbackSquare extends PositionComponent {
  _FallbackSquare({required Vector2 size}) : super(size: size);
  @override
  void render(Canvas canvas) {
    final r = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(14)),
      Paint()..color = CursedColors.sun,
    );
    canvas.drawCircle(
        Offset(size.x * 0.5, size.y * 0.4), 14, Paint()..color = Colors.black);
  }
}
