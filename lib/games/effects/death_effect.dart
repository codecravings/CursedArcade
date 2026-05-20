import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../components/meme_text.dart';

/// Splashy "you died" — used by every template so death always feels juicy.
class DeathEffect extends Component {
  final Vector2 position;
  final String catchphrase;
  final Color color;

  DeathEffect({
    required this.position,
    this.catchphrase = 'L + RATIO',
    this.color = const Color(0xFFFF3D6E),
  });

  @override
  Future<void> onLoad() async {
    super.onLoad();
    final rng = Random();
    // Particle splash of mini text bursts
    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * pi * 2;
      final pos = position + Vector2(cos(angle), sin(angle)) * 10;
      parent?.add(
        TextComponent(
          text: '💀',
          position: pos,
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: const TextStyle(fontSize: 32),
          ),
        )..addAll([
            MoveByEffect(
              Vector2(cos(angle), sin(angle)) * (120 + rng.nextDouble() * 80),
              EffectController(duration: 0.7, curve: Curves.easeOut),
            ),
            OpacityEffect.fadeOut(
              EffectController(duration: 0.7),
              onComplete: () {},
            ),
          ]),
      );
    }
    parent?.add(MemeTextBurst(
      text: catchphrase,
      position: position,
      color: color,
      size: 64,
    ));
  }
}
