import '../../../core/database/app_database.dart';
import '../../../core/date_key.dart';
import '../domain/achievement_rules.dart';
import '../domain/level_logic.dart';
import '../domain/streak_logic.dart';

class GamificationResult {
  final int xpGained;
  final int totalXp;
  final int level;
  final bool leveledUp;
  final StreakState streak;
  final List<String> unlocked;

  const GamificationResult({
    required this.xpGained,
    required this.totalXp,
    required this.level,
    required this.leveledUp,
    required this.streak,
    required this.unlocked,
  });
}

class GamificationService {
  final AppDatabase db;

  GamificationService(this.db);

  /// Marks the task done AND gives the rewards (XP once, streak,
  /// achievements) in ONE transaction.
  Future<GamificationResult> completeTask(String date, String taskKey) {
    return db.transaction(() async {
      final g = db.gamificationDao;
      final day = DateTime.tryParse('${date}T00:00:00Z');
      final changed =
          day != null &&
          dateKey(day) == date &&
          taskKey.trim().isNotEmpty &&
          await db.dailyTasksDao.setDone(date, taskKey, true);
      final credited = changed && await g.creditTaskOnce(date, taskKey);
      final gained = credited ? xpPerTask : 0;
      final xpAfter = await g.totalXp();
      final level = levelForXp(xpAfter);
      final row = await g.getStreak(dailyStreakKind);
      final previous = StreakState(
        current: row?.currentCount ?? 0,
        best: row?.bestCount ?? 0,
        lastActiveDate: row?.lastActiveDate,
      );
      if (!changed) {
        return GamificationResult(
          xpGained: 0,
          totalXp: xpAfter,
          level: level,
          leveledUp: false,
          streak: previous,
          unlocked: const [],
        );
      }
      final streak = credited ? applyActivity(previous, date) : previous;
      if (streak != previous) {
        await g.saveStreak(
          kind: dailyStreakKind,
          current: streak.current,
          best: streak.best,
          lastActiveDate: streak.lastActiveDate,
        );
      }

      final tasks = await db.dailyTasksDao.tasksFor(date);
      final unlocked = newlyUnlocked(
        AchievementContext(
          totalTasksDone: await g.countEvents(taskSourceType),
          bestStreak: streak.best,
          perfectDay: tasks.isNotEmpty && tasks.every((t) => t.done),
          level: level,
        ),
        await g.unlockedKeys(),
      );
      for (final key in unlocked) {
        await g.unlock(key);
      }

      return GamificationResult(
        xpGained: gained,
        totalXp: xpAfter,
        level: level,
        leveledUp: level > levelForXp(xpAfter - gained),
        streak: streak,
        unlocked: unlocked,
      );
    });
  }

  /// Undo only changes the task. XP, streak and achievements are kept.
  Future<void> uncompleteTask(String date, String taskKey) =>
      db.dailyTasksDao.setDone(date, taskKey, false);
}
