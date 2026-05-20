import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/colors.dart';
import '../base/cursed_game.dart';
import '../components/meme_text.dart';
import '../effects/death_effect.dart';
import '../effects/win_effect.dart';
import 'components/platform_block.dart';
import 'components/platform_player.dart';

/// A short, hand-authored single-screen level. Beat the level → win overlay.
/// Movement uses a Flutter overlay pad (see [controlsOverlay]) — touch areas
/// call into [moveLeft] / [moveRight] / [releaseMove] / [jump].
class PlatformerGame extends CursedGame with HasCollisionDetection {
  PlatformerGame({required super.preset});

  static const controlsOverlay = 'platformer_controls';

  late PlatformPlayer _player;
  final List<PlatformBlock> _blocks = [];
  PlatformBlock? _goal;

  @override
  Future<void> buildGame() async {
    _player = PlatformPlayer(sprite: sprites.get('player'))
      ..position = Vector2(size.x * 0.15, size.y * 0.6);
    add(_player);

    _layoutLevel();
    overlays.add(controlsOverlay);
  }

  void _layoutLevel() {
    final w = size.x;
    final h = size.y;
    // Ground
    _add(PlatformBlock(
      kind: BlockKind.solid,
      position: Vector2(0, h - 80),
      size: Vector2(w, 80),
    ));
    final rng = Random(preset.id.hashCode);
    for (int i = 0; i < 5; i++) {
      final px = 80 + i * (w - 160) / 5 + rng.nextDouble() * 30;
      final py = h * 0.4 + (i.isEven ? 0 : 80) + rng.nextDouble() * 30;
      _add(PlatformBlock(
        kind: BlockKind.solid,
        position: Vector2(px, py),
        size: Vector2(100, 22),
      ));
    }
    // Enemy
    _add(PlatformBlock(
      kind: BlockKind.enemy,
      sprite: sprites.get('enemy'),
      position: Vector2(w * 0.55, h - 120),
      size: Vector2(50, 40),
    ));
    // Goal
    _goal = PlatformBlock(
      kind: BlockKind.goal,
      position: Vector2(w - 60, h - 180),
      size: Vector2(40, 100),
    );
    _add(_goal!);
  }

  void _add(PlatformBlock b) {
    _blocks.add(b);
    add(b);
  }

  // ----- Public control API (called by the Flutter overlay pad) -----
  void moveLeft() => _player.moveDir = -1;
  void moveRight() => _player.moveDir = 1;
  void releaseMove() => _player.moveDir = 0;
  void jump() {
    if (!running) return;
    _player.jump();
    audio.play('sfx_jump');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!running) return;
    _resolveCollisions();
    if (!_player.alive) _crash();
  }

  void _resolveCollisions() {
    _player.grounded = false;
    for (final b in List.of(_blocks)) {
      final pr = _player.toRect();
      final br = b.toRect();
      if (!pr.overlaps(br)) continue;

      if (b.kind == BlockKind.enemy) {
        if (_player.vy > 0 && pr.bottom - _player.vy * 0.05 < br.top + 12) {
          b.removeFromParent();
          _blocks.remove(b);
          _player.vy = -560;
          audio.play('sfx_hit');
          if (scores.add(5)) onScoreMilestone();
        } else {
          _player.alive = false;
        }
        continue;
      }
      if (b.kind == BlockKind.goal) {
        _win();
        return;
      }
      // Solid: separate on minimum overlap axis.
      final dx = pr.center.dx - br.center.dx;
      final dy = pr.center.dy - br.center.dy;
      final overlapX = (pr.width + br.width) / 2 - dx.abs();
      final overlapY = (pr.height + br.height) / 2 - dy.abs();
      if (overlapX < overlapY) {
        _player.x += dx > 0 ? overlapX : -overlapX;
      } else {
        if (dy < 0) {
          _player.y -= overlapY;
          _player.vy = 0;
          _player.grounded = true;
        } else {
          _player.y += overlapY;
          _player.vy = 0;
        }
      }
    }
  }

  void _crash() {
    audio.play('sfx_hit');
    add(DeathEffect(
      position: _player.position - Vector2(0, 30),
      catchphrase: AppStrings.defaultMemeTexts[
          scores.score % AppStrings.defaultMemeTexts.length],
    ));
    overlays.remove(controlsOverlay);
    Future<void>.delayed(const Duration(milliseconds: 350),
        () => endRun(won: false));
  }

  void _win() {
    if (!running) return;
    scores.add(20);
    audio.play('sfx_hit');
    add(WinEffect(position: _player.position - Vector2(0, 80)));
    final phrase = slot('win_text')?.text;
    add(MemeTextBurst(
      text: phrase?.isNotEmpty == true ? phrase! : 'W TAKEN 🏆',
      position: Vector2(size.x / 2, size.y * 0.3),
      color: CursedColors.lime,
      size: 72,
    ));
    overlays.remove(controlsOverlay);
    Future<void>.delayed(const Duration(milliseconds: 700),
        () => endRun(won: true));
  }
}
