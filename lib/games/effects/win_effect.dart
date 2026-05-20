import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';

/// Confetti-style burst for win moments.
class WinEffect extends Component {
  final Vector2 position;
  WinEffect({required this.position});

  @override
  Future<void> onLoad() async {
    super.onLoad();
    final rng = Random();
    const emojis = ['🎉', '✨', '🏆', '💸', '🔥', '⚡', '👑'];
    for (int i = 0; i < 24; i++) {
      final angle = rng.nextDouble() * pi * 2;
      final speed = 120 + rng.nextDouble() * 300;
      parent?.add(
        TextComponent(
          text: emojis[rng.nextInt(emojis.length)],
          position: position.clone(),
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: TextStyle(
              fontSize: 24 + rng.nextDouble() * 22,
              color: [
                CursedColors.lime,
                CursedColors.sun,
                CursedColors.cyan,
                CursedColors.hotPink,
              ][rng.nextInt(4)],
            ),
          ),
        )..addAll([
            MoveByEffect(
              Vector2(cos(angle), sin(angle)) * speed,
              EffectController(duration: 1.0, curve: Curves.decelerate),
            ),
            RotateEffect.by(
              rng.nextDouble() * 6 - 3,
              EffectController(duration: 1.0),
            ),
            OpacityEffect.fadeOut(
              EffectController(duration: 1.0, startDelay: 0.4),
              onComplete: () {},
            ),
          ]),
      );
    }
  }
}
