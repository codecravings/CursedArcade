import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/game_constants.dart';

class FlappyPlayer extends SpriteComponent
    with CollisionCallbacks, HasGameReference {
  FlappyPlayer({Sprite? sprite})
      : super(
          sprite: sprite,
          size: Vector2.all(72),
          anchor: Anchor.center,
        );

  double vy = 0;
  bool alive = true;
  bool _started = false;

  /// Subclasses / parents wire this so we don't import the FlappyGame here
  /// (one-way dep keeps things tidy).
  VoidCallback? onCrash;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox(radius: 28, anchor: Anchor.center, position: size / 2));
    if (sprite == null) {
      // Placeholder colored disc so the game still runs without custom assets.
      add(_FallbackDisc(size: size));
    }
  }

  void flap() {
    if (!alive) return;
    _started = true;
    vy = GameTuning.flappyJumpVelocity;
    add(RotateEffect.to(-0.35, EffectController(duration: 0.08)));
  }

  void crash() {
    if (!alive) return;
    alive = false;
    onCrash?.call();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_started || !alive) return;
    vy += GameTuning.flappyGravity * dt;
    y += vy * dt;
    // Nose-dive rotation as we fall.
    if (vy > 0) {
      angle = (angle + dt * 2).clamp(-0.4, 1.4);
    }
    // Floor / ceiling
    if (y > game.size.y - 30 || y < 30) {
      crash();
    }
  }
}

class _FallbackDisc extends PositionComponent {
  _FallbackDisc({required Vector2 size}) : super(size: size);
  @override
  void render(Canvas canvas) {
    final p = Paint()..color = const Color(0xFFFFD23F);
    canvas.drawCircle(
        (size / 2).toOffset(), size.x / 2, p);
    canvas.drawCircle(Offset(size.x * 0.7, size.y * 0.35), 6,
        Paint()..color = Colors.black);
  }
}
