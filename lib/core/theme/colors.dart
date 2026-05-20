import 'package:flutter/material.dart';

/// Brand palette — chaotic, dopamine-saturated, but pinned to a small set
/// of accent colors so screens stay coherent. Pick gradients from [chaosGradients]
/// when you need a hero surface.
class CursedColors {
  CursedColors._();

  // Base canvas
  static const bg = Color(0xFF0B0014);
  static const surface = Color(0xFF160726);
  static const surfaceAlt = Color(0xFF22103A);
  static const stroke = Color(0xFF35185A);

  // Text
  static const textHi = Color(0xFFFDF6FF);
  static const textMd = Color(0xFFC9B6E6);
  static const textLo = Color(0xFF7A6A9A);

  // Accents (the loud ones)
  static const hotPink = Color(0xFFFF2D87);
  static const lime = Color(0xFFB8FF3D);
  static const cyan = Color(0xFF36E3FF);
  static const violet = Color(0xFF8A5BFF);
  static const sun = Color(0xFFFFD23F);
  static const danger = Color(0xFFFF3D6E);

  // Reusable gradients
  static const chaosGradients = <List<Color>>[
    [Color(0xFFFF2D87), Color(0xFF8A5BFF)], // pink → violet
    [Color(0xFFB8FF3D), Color(0xFF36E3FF)], // lime → cyan
    [Color(0xFFFFD23F), Color(0xFFFF2D87)], // sun → pink
    [Color(0xFF36E3FF), Color(0xFF8A5BFF)], // cyan → violet
  ];

  static LinearGradient gradient(int seed) {
    final pair = chaosGradients[seed.abs() % chaosGradients.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: pair,
    );
  }
}
