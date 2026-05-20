import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);

    final textTheme = GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
      bodyColor: CursedColors.textHi,
      displayColor: CursedColors.textHi,
    );

    return base.copyWith(
      scaffoldBackgroundColor: CursedColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: CursedColors.hotPink,
        secondary: CursedColors.lime,
        tertiary: CursedColors.cyan,
        surface: CursedColors.surface,
        error: CursedColors.danger,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
        iconTheme: const IconThemeData(color: CursedColors.textHi),
      ),
      cardTheme: CardTheme(
        color: CursedColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: CursedColors.stroke, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CursedColors.hotPink,
          foregroundColor: CursedColors.textHi,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: CursedColors.hotPink,
        thumbColor: CursedColors.lime,
        inactiveTrackColor: CursedColors.surfaceAlt,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CursedColors.surfaceAlt,
        contentTextStyle: textTheme.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }

  /// Heavy display font for headlines + game HUDs.
  static TextStyle display({
    double size = 32,
    Color color = CursedColors.textHi,
    FontWeight weight = FontWeight.w900,
  }) =>
      GoogleFonts.archivoBlack(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: -0.5,
        height: 1.05,
      );
}
