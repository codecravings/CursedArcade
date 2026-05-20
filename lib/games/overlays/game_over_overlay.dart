import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/services/share_service.dart';
import '../base/cursed_game.dart';

/// Game over + win screens share this overlay — the [won] flag changes copy,
/// emoji, and confetti. Houses the share button (THE viral hook).
class GameOverOverlay extends StatefulWidget {
  final CursedGame game;
  final bool won;
  final VoidCallback onExit;
  final GlobalKey screenshotKey;

  const GameOverOverlay({
    super.key,
    required this.game,
    required this.won,
    required this.onExit,
    required this.screenshotKey,
  });

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay> {
  // Fake achievement bank — one fires per death/win to make every screen
  // feel like a story moment.
  static const _achievements = <String>[
    'unlocked: ABSOLUTELY COOKED',
    'unlocked: NPC ENERGY',
    'unlocked: NEGATIVE AURA',
    'unlocked: RIZZLESS',
    'unlocked: SIGMA START',
    'unlocked: OHIO FINAL BOSS',
    'unlocked: SKIBIDI TIER',
  ];

  String get _achievement {
    final i = (widget.game.scores.score + DateTime.now().second) %
        _achievements.length;
    return _achievements[i];
  }

  Future<void> _share() async {
    final boundary = widget.screenshotKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return;
    final img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ImageByteFormat.png);
    if (bytes == null) return;
    await ShareService.instance
        .shareScreenshot(bytes.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.game.scores;
    final rng = Random(s.score);
    final tilt = (rng.nextDouble() - 0.5) * 0.08;

    return Container(
      color: Colors.black.withOpacity(0.78),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: tilt,
              child: Text(
                widget.won ? 'W TAKEN' : 'YOU DIED',
                style: AppTheme.display(
                  size: 64,
                  color: widget.won ? CursedColors.lime : CursedColors.hotPink,
                ),
              ).animate().scale(
                    begin: const Offset(0.4, 0.4),
                    duration: 350.ms,
                    curve: Curves.elasticOut,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              s.isNewHigh && s.score > 0 ? 'NEW HIGH SCORE 🔥' : _achievement,
              style: const TextStyle(
                color: CursedColors.sun,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
              decoration: BoxDecoration(
                color: CursedColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: CursedColors.stroke, width: 1.5),
              ),
              child: Column(
                children: [
                  Text('SCORE',
                      style: TextStyle(
                          color: CursedColors.textLo,
                          fontSize: 12,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('${s.score}', style: AppTheme.display(size: 56)),
                  if (s.high > 0)
                    Text('best ${s.high}',
                        style: const TextStyle(
                            color: CursedColors.textMd, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: _BigBtn(
                    label: 'AGAIN',
                    icon: CupertinoIcons.refresh,
                    bg: CursedColors.cyan,
                    onTap: widget.game.restart,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BigBtn(
                    label: 'SHARE',
                    icon: CupertinoIcons.share,
                    bg: CursedColors.lime,
                    onTap: _share,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _BigBtn(
              label: 'EXIT',
              icon: CupertinoIcons.xmark,
              bg: CursedColors.surfaceAlt,
              fg: CursedColors.textHi,
              onTap: widget.onExit,
            ),
          ],
        ),
      ),
    );
  }
}

class _BigBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  const _BigBtn({
    required this.label,
    required this.icon,
    required this.bg,
    required this.onTap,
    this.fg = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
