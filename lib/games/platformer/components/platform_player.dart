import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/game_constants.dart';

class PlatformPlayer extends SpriteComponent
    with CollisionCallbacks, HasGameReference {
  PlatformPlayer({Sprite? sprite})
      : super(
          sprite: sprite,
          size: Vector2(60, 80),
          anchor: Anchor.bottomCenter,
        );

  double vy = 0;
  double moveDir = 0; // -1, 0, +1
  bool grounded = false;
  bool alive = true;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox(
      size: Vector2(size.x * 0.7, size.y * 0.95),
      position: Vector2(size.x * 0.15, size.y * 0.05),
    ));
    if (sprite == null) add(_FallbackBody(size: size));
  }

  void jump() {
    if (!alive || !grounded) return;
    vy = GameTuning.platformJumpVelocity;
    grounded = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!alive) return;
    vy += GameTuning.platformGravity * dt;
    y += vy * dt;
    x += moveDir * GameTuning.platformMoveSpeed * dt;
    // Wall clamps
    x = x.clamp(size.x / 2, game.size.x - size.x / 2);
    // Floor as a fall threshold (level acts as ground bound)
    if (y > game.size.y + 100) {
      alive = false;
    }
  }
}

class _FallbackBody extends PositionComponent {
  _FallbackBody({required Vector2 size}) : super(size: size);
  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final p = Paint()..color = const Color(0xFF36E3FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      p,
    );
    canvas.drawCircle(
        Offset(size.x * 0.32, size.y * 0.35), 5, Paint()..color = Colors.black);
    canvas.drawCircle(
        Offset(size.x * 0.68, size.y * 0.35), 5, Paint()..color = Colors.black);
  }
}
