import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/game_preset.dart';
import '../../data/models/game_template.dart';
import '../../data/providers/app_providers.dart';
import '../flappy/flappy_game.dart';
import '../match3/match3_game.dart';
import '../overlays/game_over_overlay.dart';
import '../overlays/hud_overlay.dart';
import '../overlays/pause_overlay.dart';
import '../platformer/controls_overlay.dart';
import '../platformer/platformer_game.dart';
import '../runner/runner_game.dart';
import 'cursed_game.dart';

/// The screen that hosts any CursedGame instance. Owns the GlobalKey used
/// for screenshots, and is responsible for tearing down + rebuilding the
/// game on "Restart" (cleanest reset path).
class CursedGameScreen extends ConsumerStatefulWidget {
  final GamePreset preset;
  const CursedGameScreen({super.key, required this.preset});

  @override
  ConsumerState<CursedGameScreen> createState() => _CursedGameScreenState();
}

class _CursedGameScreenState extends ConsumerState<CursedGameScreen> {
  late CursedGame _game;
  final GlobalKey _shotKey = GlobalKey();
  int _instanceId = 0;

  @override
  void initState() {
    super.initState();
    _spawn();
  }

  void _spawn() {
    _game = _build(widget.preset);
    _game.onRestartRequested = _restart;
  }

  CursedGame _build(GamePreset p) {
    switch (p.templateType) {
      case GameTemplateType.flappy:
        return FlappyGame(preset: p);
      case GameTemplateType.platformer:
        return PlatformerGame(preset: p);
      case GameTemplateType.runner:
        return RunnerGame(preset: p);
      case GameTemplateType.match3:
        return Match3Game(preset: p);
    }
  }

  void _restart() {
    // Persist high score before tearing down.
    final s = _game.scores.score;
    if (s > 0) {
      ref.read(presetsProvider.notifier).bumpScore(widget.preset, s);
    }
    setState(() {
      _instanceId++;
      _spawn();
    });
  }

  void _exit() {
    final s = _game.scores.score;
    if (s > 0) {
      ref.read(presetsProvider.notifier).bumpScore(widget.preset, s);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: RepaintBoundary(
        key: _shotKey,
        child: GameWidget<CursedGame>.controlled(
          key: ValueKey(_instanceId),
          gameFactory: () => _game,
          overlayBuilderMap: {
            CursedGame.hudOverlay: (ctx, g) =>
                HudOverlay(game: g, onExit: _exit),
            CursedGame.pauseOverlay: (ctx, g) =>
                PauseOverlay(game: g, onExit: _exit),
            CursedGame.gameOverOverlay: (ctx, g) => GameOverOverlay(
                  game: g,
                  won: false,
                  onExit: _exit,
                  screenshotKey: _shotKey,
                ),
            CursedGame.winOverlay: (ctx, g) => GameOverOverlay(
                  game: g,
                  won: true,
                  onExit: _exit,
                  screenshotKey: _shotKey,
                ),
            PlatformerGame.controlsOverlay: (ctx, g) =>
                PlatformerControlsOverlay(game: g as PlatformerGame),
          },
          initialActiveOverlays: const [CursedGame.hudOverlay],
        ),
      ),
    );
  }
}
