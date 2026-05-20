import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/colors.dart';
import '../base/cursed_game.dart';
import '../effects/death_effect.dart';
import 'components/runner_obstacle.dart';
import 'components/runner_player.dart';

class RunnerGame extends CursedGame
    with TapDetector, HasCollisionDetection {
  RunnerGame({required super.preset});

  late RunnerPlayer _player;
  double _speed = GameTuning.runnerStartSpeed;
  double _spawnTimer = 0;
  double _scoreTimer = 0;
  final _rng = Random();

  @override
  Future<void> buildGame() async {
    final groundY = size.y - 60;
    _player = RunnerPlayer(
      sprite: sprites.get('player'),
      groundY: groundY,
    );
    add(_player);
    // Visual ground bar
    add(_GroundBar(y: groundY + 6, width: size.x));
  }

  @override
  void onTap() {
    _player.jump();
    audio.play('sfx_jump');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!running) return;
    _speed += GameTuning.runnerSpeedRamp * dt;
    _spawnTimer += dt;
    _scoreTimer += dt;

    // Spawn obstacles with shrinking interval as speed ramps.
    final interval = (1.6 - (_speed - GameTuning.runnerStartSpeed) / 800)
        .clamp(0.7, 1.6);
    if (_spawnTimer >= interval) {
      _spawnTimer = 0;
      final obs = RunnerObstacle(
        sprite: sprites.get('obstacle'),
        speedRef: _speed,
      )..position = Vector2(size.x + 60, size.y - 60);
      add(obs);
    }

    if (_scoreTimer >= 0.25) {
      _scoreTimer = 0;
      if (scores.add(1)) onScoreMilestone();
    }

    // Collision check (cheap manual — no need for full physics here)
    for (final c in children) {
      if (c is RunnerObstacle && c.toRect().overlaps(_player.toRect())) {
        _crash();
        break;
      }
    }
  }

  void _crash() {
    if (!running) return;
    _player.alive = false;
    audio.play('sfx_death');
    add(DeathEffect(
      position: _player.position - Vector2(0, 30),
      catchphrase: AppStrings.defaultMemeTexts[
          scores.score % AppStrings.defaultMemeTexts.length],
    ));
    Future<void>.delayed(const Duration(milliseconds: 350),
        () => endRun(won: false));
  }
}

class _GroundBar extends PositionComponent {
  _GroundBar({required double y, required double width})
      : super(
          position: Vector2(0, y),
          size: Vector2(width, 6),
          anchor: Anchor.topLeft,
        );
  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = CursedColors.lime.withOpacity(0.7),
    );
  }
}
