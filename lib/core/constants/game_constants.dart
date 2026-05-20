/// Tunables used across game templates. Keep gameplay knobs HERE so designers
/// (read: you, at 2am) can iterate without grepping for magic numbers.
class GameTuning {
  GameTuning._();

  // Flappy-style
  static const double flappyGravity = 1800;
  static const double flappyJumpVelocity = -540;
  static const double flappyPipeSpeed = 220;
  static const double flappyPipeGap = 220;
  static const double flappyPipeInterval = 1.5;

  // Platformer
  static const double platformGravity = 2200;
  static const double platformJumpVelocity = -780;
  static const double platformMoveSpeed = 260;

  // Runner
  static const double runnerStartSpeed = 320;
  static const double runnerSpeedRamp = 12; // px/s per second
  static const double runnerJumpVelocity = -720;
  static const double runnerGravity = 2200;

  // Match-3
  static const int matchGridCols = 6;
  static const int matchGridRows = 8;
  static const int matchUniqueTiles = 5;

  // Chaos
  static const double chaosBaseIntervalMin = 4.0;
  static const double chaosBaseIntervalMax = 9.0;
  static const double memeTextPopupDuration = 1.2;
}
