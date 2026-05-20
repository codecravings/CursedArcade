import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';

enum BlockKind { solid, goal, enemy }

class PlatformBlock extends PositionComponent with CollisionCallbacks {
  final BlockKind kind;
  final Sprite? sprite;

  PlatformBlock({
    required this.kind,
    this.sprite,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size, anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    switch (kind) {
      case BlockKind.solid:
        if (sprite != null) {
          sprite!.renderRect(canvas, rect);
        } else {
          final p = Paint()..color = CursedColors.violet;
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(8)),
            p,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(0, 0, size.x, 6),
              const Radius.circular(4),
            ),
            Paint()..color = Colors.white.withOpacity(0.18),
          );
        }
        break;
      case BlockKind.goal:
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(10)),
          Paint()..color = CursedColors.sun,
        );
        canvas.drawRect(
          Rect.fromLTWH(size.x / 2 - 1, 0, 2, size.y),
          Paint()..color = Colors.white,
        );
        break;
      case BlockKind.enemy:
        if (sprite != null) {
          sprite!.renderRect(canvas, rect);
        } else {
          final p = Paint()..color = CursedColors.danger;
          canvas.drawOval(rect, p);
          canvas.drawCircle(
              Offset(size.x * 0.35, size.y * 0.4), 4, Paint()..color = Colors.white);
          canvas.drawCircle(
              Offset(size.x * 0.65, size.y * 0.4), 4, Paint()..color = Colors.white);
        }
        break;
    }
  }
}
