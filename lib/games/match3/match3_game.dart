import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/sprite.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/colors.dart';
import '../base/cursed_game.dart';
import '../components/meme_text.dart';
import 'components/match3_tile.dart';

/// Tap a tile, then tap an adjacent tile to swap. Matches of 3+ pop, drop,
/// refill, repeat. Each match scores +10 per tile. 60s clock.
class Match3Game extends CursedGame {
  Match3Game({required super.preset});

  late final int cols = GameTuning.matchGridCols;
  late final int rows = GameTuning.matchGridRows;
  late final double cell;
  late final Vector2 boardOrigin;
  late final List<List<Match3Tile?>> grid;
  Match3Tile? _selected;
  bool _busy = false;
  double _timeLeft = 60;

  List<Sprite?> get _tileSprites => [
        sprites.get('tile1'),
        sprites.get('tile2'),
        sprites.get('tile3'),
        sprites.get('tile4'),
        sprites.get('tile5'),
      ];

  @override
  Future<void> buildGame() async {
    final pad = 16.0;
    cell = (size.x - pad * 2) / cols;
    final boardH = cell * rows;
    boardOrigin = Vector2(pad, (size.y - boardH) / 2 + 20);

    grid = List.generate(rows, (_) => List<Match3Tile?>.filled(cols, null));
    final rng = Random(preset.id.hashCode);
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        _spawnAt(r, c, rng);
      }
    }
    add(_TouchSurface(onTap: _handleTap, areaSize: size));
    // Settle any initial matches without scoring.
    await _resolveCascade(scoreEach: false);
  }

  void _spawnAt(int r, int c, Random rng) {
    int k;
    do {
      k = rng.nextInt(GameTuning.matchUniqueTiles);
    } while (_wouldStartMatched(r, c, k));
    final tile = Match3Tile(
      kind: k,
      sprite: _tileSprites[k % _tileSprites.length],
      size: Vector2.all(cell),
    )..position = _posFor(r, c);
    grid[r][c] = tile;
    add(tile);
  }

  bool _wouldStartMatched(int r, int c, int k) {
    final left1 = c >= 1 ? grid[r][c - 1]?.kind : null;
    final left2 = c >= 2 ? grid[r][c - 2]?.kind : null;
    final up1 = r >= 1 ? grid[r - 1][c]?.kind : null;
    final up2 = r >= 2 ? grid[r - 2][c]?.kind : null;
    return (left1 == k && left2 == k) || (up1 == k && up2 == k);
  }

  Vector2 _posFor(int r, int c) =>
      boardOrigin + Vector2(c * cell, r * cell);

  (int, int)? _coordAt(Vector2 worldPos) {
    final local = worldPos - boardOrigin;
    if (local.x < 0 || local.y < 0) return null;
    final c = (local.x / cell).floor();
    final r = (local.y / cell).floor();
    if (c < 0 || c >= cols || r < 0 || r >= rows) return null;
    return (r, c);
  }

  void _handleTap(Vector2 worldPos) {
    if (_busy) return;
    final coord = _coordAt(worldPos);
    if (coord == null) return;
    final (r, c) = coord;
    final tile = grid[r][c];
    if (tile == null) return;
    if (_selected == null) {
      _selected = tile;
      tile.add(ScaleEffect.to(
          Vector2.all(0.85), EffectController(duration: 0.1, alternate: true, repeatCount: 2)));
      return;
    }
    final sel = _selected!;
    _selected = null;
    final selCoord = _findCoord(sel);
    if (selCoord == null) return;
    if (!_isAdjacent(selCoord, coord)) {
      // Treat as new selection.
      _selected = tile;
      return;
    }
    _trySwap(selCoord, coord);
  }

  (int, int)? _findCoord(Match3Tile t) {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (identical(grid[r][c], t)) return (r, c);
      }
    }
    return null;
  }

  bool _isAdjacent((int, int) a, (int, int) b) {
    final dr = (a.$1 - b.$1).abs();
    final dc = (a.$2 - b.$2).abs();
    return dr + dc == 1;
  }

  Future<void> _trySwap((int, int) a, (int, int) b) async {
    _busy = true;
    _swap(a, b);
    await _moveToPositions(duration: 0.12);
    final matched = _findMatches();
    if (matched.isEmpty) {
      // Bounce back.
      _swap(a, b);
      await _moveToPositions(duration: 0.12);
    } else {
      await _resolveCascade();
    }
    _busy = false;
  }

  void _swap((int, int) a, (int, int) b) {
    final t = grid[a.$1][a.$2];
    grid[a.$1][a.$2] = grid[b.$1][b.$2];
    grid[b.$1][b.$2] = t;
  }

  Future<void> _moveToPositions({double duration = 0.18}) async {
    final futures = <Future>[];
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final t = grid[r][c];
        if (t == null) continue;
        final target = _posFor(r, c);
        if ((t.position - target).length < 0.5) continue;
        final eff = MoveToEffect(target, EffectController(duration: duration, curve: Curves.easeOut));
        t.add(eff);
        futures.add(eff.removed);
      }
    }
    await Future.wait(futures);
  }

  Set<Match3Tile> _findMatches() {
    final out = <Match3Tile>{};
    // Horizontal
    for (int r = 0; r < rows; r++) {
      int runStart = 0;
      for (int c = 1; c <= cols; c++) {
        final prev = grid[r][c - 1];
        final cur = c < cols ? grid[r][c] : null;
        if (cur == null || prev == null || cur.kind != prev.kind) {
          if (c - runStart >= 3) {
            for (int x = runStart; x < c; x++) out.add(grid[r][x]!);
          }
          runStart = c;
        }
      }
    }
    // Vertical
    for (int c = 0; c < cols; c++) {
      int runStart = 0;
      for (int r = 1; r <= rows; r++) {
        final prev = grid[r - 1][c];
        final cur = r < rows ? grid[r][c] : null;
        if (cur == null || prev == null || cur.kind != prev.kind) {
          if (r - runStart >= 3) {
            for (int y = runStart; y < r; y++) out.add(grid[y][c]!);
          }
          runStart = r;
        }
      }
    }
    return out;
  }

  Future<void> _resolveCascade({bool scoreEach = true}) async {
    while (true) {
      final matched = _findMatches();
      if (matched.isEmpty) return;
      if (scoreEach) {
        audio.play('sfx_match');
        final delta = matched.length * 10;
        if (scores.add(delta)) onScoreMilestone();
        // Splash
        final centroid = matched.fold<Vector2>(
              Vector2.zero(),
              (acc, t) => acc + t.position + Vector2.all(cell / 2),
            ) /
            matched.length.toDouble();
        add(MemeTextBurst(
          text: '+$delta',
          position: centroid,
          color: CursedColors.lime,
          size: 38,
        ));
      }
      // Pop animation + remove
      for (final t in matched) {
        t.matched = true;
        t.add(ScaleEffect.to(Vector2.zero(),
            EffectController(duration: 0.18, curve: Curves.easeIn),
            onComplete: t.removeFromParent));
        final coord = _findCoord(t);
        if (coord != null) grid[coord.$1][coord.$2] = null;
      }
      await Future<void>.delayed(const Duration(milliseconds: 180));
      _gravity();
      _refill();
      await _moveToPositions(duration: 0.22);
    }
  }

  void _gravity() {
    for (int c = 0; c < cols; c++) {
      int writeRow = rows - 1;
      for (int r = rows - 1; r >= 0; r--) {
        if (grid[r][c] != null) {
          grid[writeRow][c] = grid[r][c];
          if (writeRow != r) grid[r][c] = null;
          writeRow--;
        }
      }
    }
  }

  void _refill() {
    final rng = Random();
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] != null) continue;
        final k = rng.nextInt(GameTuning.matchUniqueTiles);
        final t = Match3Tile(
          kind: k,
          sprite: _tileSprites[k % _tileSprites.length],
          size: Vector2.all(cell),
        )..position = _posFor(-1, c); // start above
        grid[r][c] = t;
        add(t);
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!running) return;
    _timeLeft -= dt;
    if (_timeLeft <= 0) {
      _timeLeft = 0;
      endRun(won: scores.score >= 100);
    }
  }
}

/// Invisible full-screen tap surface. Components with [TapCallbacks] get
/// position-aware events out of the box — we forward them up to the game.
class _TouchSurface extends PositionComponent with TapCallbacks {
  final void Function(Vector2 local) onTap;
  _TouchSurface({required this.onTap, required Vector2 areaSize}) {
    size = areaSize;
    priority = -100; // behind tiles so visual tap on a tile still routes here
  }

  @override
  bool containsLocalPoint(Vector2 p) => true;

  @override
  void onTapDown(TapDownEvent event) => onTap(event.localPosition);
}
