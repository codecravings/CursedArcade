import 'package:flutter/material.dart';

import '../core/theme/colors.dart';

/// Reusable dark scaffold with a soft radial gradient — used for every
/// non-game screen so the brand feels coherent without effort per page.
class GradientScaffold extends StatelessWidget {
  final Widget child;
  final List<Color>? accent;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;

  const GradientScaffold({
    super.key,
    required this.child,
    this.accent,
    this.appBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final pair = accent ?? CursedColors.chaosGradients[0];
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: 1.2,
            colors: [
              pair.first.withOpacity(0.35),
              CursedColors.bg,
            ],
            stops: const [0.0, 0.75],
          ),
        ),
        child: child,
      ),
    );
  }
}
