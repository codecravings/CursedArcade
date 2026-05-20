import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../base/cursed_game.dart';
import '../components/meme_text.dart';
import '../effects/death_effect.dart';
import 'components/flappy_player.dart';
import 'components/pipe_pair.dart';

class FlappyGame extends CursedGame
    with TapDetector, HasCollisionDetection {
  FlappyGame({required super.preset});

  late FlappyPlayer _player;
  double _spawnTimer = 0;

  @override
  Future<void> buildGame() async {
    _player = FlappyPlayer(sprite: sprites.get('player'))
      ..position = Vector2(size.x * 0.3, size.y * 0.5)
      ..onCrash = _onPlayerCrash;
    add(_player);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!running) return;
    _spawnTimer += dt;
    if (_spawnTimer >= GameTuning.flappyPipeInterval) {
      _spawnTimer = 0;
      add(PipePair(
        sprite: sprites.get('obstacle'),
        onPass: _onScore,
      ));
    }
  }

  void _onScore() {
    audio.play('sfx_flap', volume: 0.6);
    if (scores.add(1)) onScoreMilestone();
  }

  @override
  void onTap() {
    _player.flap();
    audio.play('sfx_flap');
  }

  void _onPlayerCrash() {
    audio.play('sfx_death');
    final phrase = slot('death_text')?.text;
    add(DeathEffect(
      position: _player.position.clone(),
      catchphrase: phrase?.isNotEmpty == true
          ? phrase!
          : AppStrings.defaultMemeTexts[
              scores.score % AppStrings.defaultMemeTexts.length],
    ));
    // Brief end-of-run delay so the user sees the splash before the overlay.
    Future<void>.delayed(const Duration(milliseconds: 350),
        () => endRun(won: false));
  }
}
