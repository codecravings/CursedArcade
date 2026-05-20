import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/utils/haptics.dart';
import 'platformer_game.dart';

/// Flutter-side touch pad for the platformer. Tap-and-hold left/right pads
/// to walk; tap the jump pad to jump. We use raw GestureDetectors instead
/// of Material InkWell so taps feel zero-latency on iOS.
class PlatformerControlsOverlay extends StatelessWidget {
  final PlatformerGame game;
  const PlatformerControlsOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                _Pad(
                  icon: CupertinoIcons.arrow_left,
                  onDown: () {
                    Haptics.tap();
                    game.moveLeft();
                  },
                  onUp: game.releaseMove,
                ),
                const SizedBox(width: 10),
                _Pad(
                  icon: CupertinoIcons.arrow_right,
                  onDown: () {
                    Haptics.tap();
                    game.moveRight();
                  },
                  onUp: game.releaseMove,
                ),
              ]),
              _Pad(
                icon: CupertinoIcons.arrow_up,
                color: CursedColors.lime,
                onDown: () {
                  Haptics.pop();
                  game.jump();
                },
                onUp: () {},
                size: 84,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pad extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onDown;
  final VoidCallback onUp;
  const _Pad({
    required this.icon,
    required this.onDown,
    required this.onUp,
    this.color = const Color(0xCCFFFFFF),
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => onDown(),
      onTapUp: (_) => onUp(),
      onTapCancel: onUp,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.18),
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.7), width: 2),
        ),
        child: Icon(icon, color: color, size: size * 0.55),
      ),
    );
  }
}
