class LevelConfig {
  final int level;
  final int shapeCount; // Level N → N+1 shapes
  final double airplaneSpeed; // px/sec

  static const int maxLevel = 10;

  const LevelConfig({
    required this.level,
    required this.shapeCount,
    required this.airplaneSpeed,
  });

  /// Level N → shapeCount = N + 1
  /// Level 1 = 2 shapes, Level 2 = 3, ... Level 10 = 11 shapes
  /// Speed increases gradually with each level.
  factory LevelConfig.forLevel(int level) {
    final count = level + 1; // Level N = N+1 shapes
    // Speed: starts at 110 px/s, adds 15 per level, capped at 280
    final speed = (110.0 + (level - 1) * 15).clamp(110.0, 280.0);
    return LevelConfig(level: level, shapeCount: count, airplaneSpeed: speed);
  }

  bool get isFinalLevel => level >= maxLevel;
}
