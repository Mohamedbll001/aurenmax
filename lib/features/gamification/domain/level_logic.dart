/// Persisted ledger identifier. Keep stable across upgrades.
const String taskSourceType = 'task';

/// XP given for the first completion of a task.
const int xpPerTask = 10;

/// Total XP needed to REACH [level]: L1=0, L2=50, L3=150, L4=300, L5=500...
int xpToReachLevel(int level) => 25 * (level - 1) * level;

int levelForXp(int xp) {
  final safe = xp < 0 ? 0 : xp;
  var level = 1;
  while (safe >= xpToReachLevel(level + 1)) {
    level++;
  }
  return level;
}

class LevelProgress {
  final int level;
  final int totalXp;

  /// XP at which the next level starts (the "500" in "XP 340 / 500").
  final int nextLevelXp;

  /// 0.0 to 1.0 inside the current level.
  final double fraction;

  const LevelProgress({
    required this.level,
    required this.totalXp,
    required this.nextLevelXp,
    required this.fraction,
  });
}

LevelProgress levelProgress(int xp) {
  final safe = xp < 0 ? 0 : xp;
  final level = levelForXp(safe);
  final start = xpToReachLevel(level);
  final next = xpToReachLevel(level + 1);
  return LevelProgress(
    level: level,
    totalXp: safe,
    nextLevelXp: next,
    fraction: (safe - start) / (next - start),
  );
}
