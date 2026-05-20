import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';

/// Giant slap-style text that pops, wiggles, and fades. Used by ChaosManager,
/// score-up callouts, and end-of-game catchphrases.
class MemeTextBurst extends TextComponent {
  MemeTextBurst({
    required String text,
    required Vector2 position,
    Color color = Colors.white,
    double size = 56,
  }) : super(
          text: text,
          position: position,
          anchor: Anchor.center,
          priority: 1000,
          textRenderer: TextPaint(
            style: TextStyle(
              color: color,
              fontSize: size,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 0, offset: Offset(3, 3)),
                Shadow(color: Colors.black, blurRadius: 8, offset: Offset(0, 0)),
              ],
            ),
          ),
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    scale = Vector2.all(0.2);
    add(ScaleEffect.to(
      Vector2.all(1.0),
      EffectController(duration: 0.18, curve: Curves.elasticOut),
    ));
    add(RotateEffect.by(
      0.15,
      EffectController(duration: 0.4, alternate: true, repeatCount: 2),
    ));
    add(MoveByEffect(
      Vector2(0, -30),
      EffectController(
        duration: GameTuning.memeTextPopupDuration,
        curve: Curves.easeOut,
      ),
    ));
    add(
      OpacityEffect.fadeOut(
        EffectController(
          duration: 0.4,
          startDelay: GameTuning.memeTextPopupDuration - 0.2,
        ),
        onComplete: removeFromParent,
      ),
    );
  }
}
