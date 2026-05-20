import 'package:flutter/foundation.dart';

/// Tracks score + emits "milestone hit" events so the ChaosManager can react
/// (more meme spam at higher scores). Lives in plain Dart — no Flame deps —
/// so it's trivially unit-testable.
class ScoreManager extends ChangeNotifier {
  int _score = 0;
  int _high = 0;
  final List<int> _milestones;
  int _nextMilestoneIdx = 0;

  ScoreManager({List<int>? milestones, int highScore = 0})
      : _milestones = milestones ?? const [5, 10, 25, 50, 100, 200],
        _high = highScore;

  int get score => _score;
  int get high => _high;
  bool get isNewHigh => _score > _high;

  /// Returns true if a milestone was just crossed.
  bool add(int n) {
    _score += n;
    bool milestone = false;
    while (_nextMilestoneIdx < _milestones.length &&
        _score >= _milestones[_nextMilestoneIdx]) {
      _nextMilestoneIdx++;
      milestone = true;
    }
    notifyListeners();
    return milestone;
  }

  void reset() {
    _score = 0;
    _nextMilestoneIdx = 0;
    notifyListeners();
  }
}
