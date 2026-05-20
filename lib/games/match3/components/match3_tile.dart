import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';

class Match3Tile extends PositionComponent {
  int kind;
  final Sprite? sprite;
  bool matched = false;

  Match3Tile({required this.kind, this.sprite, required Vector2 size})
      : super(size: size, anchor: Anchor.topLeft);

  @override
  void render(Canvas canvas) {
    final inset = 4.0;
    final r = Rect.fromLTWH(inset, inset, size.x - inset * 2, size.y - inset * 2);
    if (sprite != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(14)),
        Paint()..color = Colors.black.withOpacity(0.3),
      );
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(14)),
      );
      sprite!.renderRect(canvas, r);
      canvas.restore();
    } else {
      const palette = [
        CursedColors.hotPink,
        CursedColors.lime,
        CursedColors.cyan,
        CursedColors.sun,
        CursedColors.violet,
      ];
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(14)),
        Paint()..color = palette[kind % palette.length],
      );
      final tp = TextPainter(
        text: TextSpan(
          text: ['🤡', '🥶', '💀', '🥵', '😈'][kind % 5],
          style: const TextStyle(fontSize: 30),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(r.center.dx - tp.width / 2, r.center.dy - tp.height / 2),
      );
    }
    if (matched) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(14)),
        Paint()
          ..color = Colors.white.withOpacity(0.6)
          ..blendMode = BlendMode.plus,
      );
    }
  }
}
