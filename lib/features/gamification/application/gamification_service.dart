import '../../../core/database/app_database.dart';
import '../domain/achievement_rules.dart';
import '../domain/level_logic.dart';
import '../domain/streak_logic.dart';

const String taskSourceType = 'task';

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
      await db.dailyTasksDao.setDone(date, taskKey, true);

      final xpBefore = await g.totalXp();
      var gained = 0;
      final sourceId = '$date:$taskKey';
      if (!await g.hasEvent(taskSourceType, sourceId)) {
        await g.addEvent(taskSourceType, sourceId, xpPerTask);
        gained = xpPerTask;
      }
      final xpAfter = xpBefore + gained;

      final row = await g.getStreak(dailyStreakKind);
      final streak = applyActivity(
        StreakState(
          current: row?.currentCount ?? 0,
          best: row?.bestCount ?? 0,
          lastActiveDate: row?.lastActiveDate,
        ),
        date,
      );
      await g.saveStreak(
        kind: dailyStreakKind,
        current: streak.current,
        best: streak.best,
        lastActiveDate: streak.lastActiveDate,
      );

      final tasks = await db.dailyTasksDao.tasksFor(date);
      final level = levelForXp(xpAfter);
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
        leveledUp: level > levelForXp(xpBefore),
        streak: streak,
        unlocked: unlocked,
      );
    });
  }

  /// Undo only changes the task. XP, streak and achievements are kept.
  Future<void> uncompleteTask(String date, String taskKey) =>
      db.dailyTasksDao.setDone(date, taskKey, false);
}
