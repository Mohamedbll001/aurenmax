/// Static catalog (habit-based only, never looks-based).
/// Keys are stored in the database: never rename one, add a new one instead.
class AchievementDef {
  final String key;
  final String title;
  final String description;

  const AchievementDef(this.key, this.title, this.description);
}

const List<AchievementDef> achievementCatalog = [
  AchievementDef('first_step', 'First step', 'Complete your first task.'),
  AchievementDef('streak_3', '3-day streak', 'Be active 3 days in a row.'),
  AchievementDef('streak_7', '7-day streak', 'Be active 7 days in a row.'),
  AchievementDef('streak_30', '30-day streak', 'Be active 30 days in a row.'),
  AchievementDef('tasks_10', '10 tasks', 'Complete 10 tasks.'),
  AchievementDef('tasks_50', '50 tasks', 'Complete 50 tasks.'),
  AchievementDef('perfect_day', 'Perfect day', 'Complete every task of a day.'),
  AchievementDef('level_5', 'Level 5', 'Reach level 5.'),
];

class AchievementContext {
  final int totalTasksDone;
  final int bestStreak;
  final bool perfectDay;
  final int level;

  const AchievementContext({
    required this.totalTasksDone,
    required this.bestStreak,
    required this.perfectDay,
    required this.level,
  });
}

bool _isMet(String key, AchievementContext c) => switch (key) {
  'first_step' => c.totalTasksDone >= 1,
  'streak_3' => c.bestStreak >= 3,
  'streak_7' => c.bestStreak >= 7,
  'streak_30' => c.bestStreak >= 30,
  'tasks_10' => c.totalTasksDone >= 10,
  'tasks_50' => c.totalTasksDone >= 50,
  'perfect_day' => c.perfectDay,
  'level_5' => c.level >= 5,
  _ => false,
};

/// Keys that are met by [context] and not unlocked yet.
List<String> newlyUnlocked(
  AchievementContext context,
  Set<String> alreadyUnlocked,
) => [
  for (final a in achievementCatalog)
    if (!alreadyUnlocked.contains(a.key) && _isMet(a.key, context)) a.key,
];
