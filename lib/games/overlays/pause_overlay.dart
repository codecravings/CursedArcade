import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../base/cursed_game.dart';

class PauseOverlay extends StatelessWidget {
  final CursedGame game;
  final VoidCallback onExit;
  const PauseOverlay({super.key, required this.game, required this.onExit});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.all(28),
        margin: const EdgeInsets.symmetric(horizontal: 32),
        decoration: BoxDecoration(
          color: CursedColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: CursedColors.stroke),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('PAUSED', style: AppTheme.display(size: 36)),
            const SizedBox(height: 24),
            _PauseBtn(
              icon: CupertinoIcons.play_fill,
              label: 'RESUME',
              color: CursedColors.lime,
              onTap: () {
                game.overlays.remove(CursedGame.pauseOverlay);
                game.resumeEngine();
              },
            ),
            const SizedBox(height: 12),
            _PauseBtn(
              icon: CupertinoIcons.refresh,
              label: 'RESTART',
              color: CursedColors.cyan,
              onTap: () {
                game.overlays.remove(CursedGame.pauseOverlay);
                game.restart();
              },
            ),
            const SizedBox(height: 12),
            _PauseBtn(
              icon: CupertinoIcons.xmark,
              label: 'QUIT',
              color: CursedColors.danger,
              onTap: onExit,
            ),
          ],
        ),
      ),
    );
  }
}

class _PauseBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _PauseBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.black, size: 22),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}
