import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../base/cursed_game.dart';

/// Always-visible HUD: score (live), back, pause. Lightweight + listens
/// directly to the game's ScoreManager so we don't pay Riverpod overhead
/// inside the hot game loop.
class HudOverlay extends StatefulWidget {
  final CursedGame game;
  final VoidCallback onExit;
  const HudOverlay({super.key, required this.game, required this.onExit});

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> {
  @override
  void initState() {
    super.initState();
    widget.game.scores.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.game.scores.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final s = widget.game.scores;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HudPill(
              child: const Icon(CupertinoIcons.chevron_left,
                  color: CursedColors.textHi, size: 22),
              onTap: widget.onExit,
            ),
            const Spacer(),
            _ScorePanel(score: s.score, high: s.high),
            const Spacer(),
            _HudPill(
              child: const Icon(CupertinoIcons.pause_fill,
                  color: CursedColors.textHi, size: 20),
              onTap: () {
                widget.game.pauseEngine();
                widget.game.overlays.add(CursedGame.pauseOverlay);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HudPill extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _HudPill({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  final int score;
  final int high;
  const _ScorePanel({required this.score, required this.high});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Text('$score',
              style: AppTheme.display(size: 28, color: CursedColors.textHi)),
          if (high > 0)
            Text('best $high',
                style: const TextStyle(
                    color: CursedColors.textLo, fontSize: 11, height: 1.0)),
        ],
      ),
    );
  }
}
