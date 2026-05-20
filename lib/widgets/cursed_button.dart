import 'package:flutter/material.dart';

import '../core/theme/colors.dart';
import '../core/utils/haptics.dart';

/// Loud, juicy press button used as the primary call-to-action across
/// the app. Has a built-in "press" scale animation + haptic.
class CursedButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final EdgeInsets padding;
  final double radius;
  final bool expanded;

  const CursedButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.background = CursedColors.hotPink,
    this.foreground = Colors.white,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
    this.radius = 20,
    this.expanded = false,
  });

  @override
  State<CursedButton> createState() => _CursedButtonState();
}

class _CursedButtonState extends State<CursedButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    final btn = AnimatedScale(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      scale: _scale,
      child: Container(
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.background,
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: [
            BoxShadow(
              color: widget.background.withOpacity(0.45),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: widget.foreground, size: 22),
              const SizedBox(width: 10),
            ],
            Text(
              widget.label,
              style: TextStyle(
                color: widget.foreground,
                fontWeight: FontWeight.w900,
                fontSize: 17,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _scale = 0.94),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        Haptics.tap();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: widget.expanded ? SizedBox(width: double.infinity, child: btn) : btn,
    );
  }
}
