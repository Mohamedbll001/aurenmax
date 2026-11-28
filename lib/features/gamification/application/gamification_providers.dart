import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../today/application/today_providers.dart';
import '../domain/level_logic.dart';
import '../domain/streak_logic.dart';
import 'gamification_service.dart';

final gamificationServiceProvider = FutureProvider<GamificationService>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return GamificationService(db);
});

final totalXpProvider = StreamProvider<int>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.gamificationDao.watchTotalXp();
});

final levelProgressProvider = Provider<LevelProgress>(
  (ref) => levelProgress(ref.watch(totalXpProvider).valueOrNull ?? 0),
);

/// Streak to show today (0 if it is already broken).
final streakDaysProvider = StreamProvider<int>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  final today = ref.watch(todayKeyProvider);
  yield* db.gamificationDao.watchStreak(dailyStreakKind).map((row) {
    if (row == null) return 0;
    return displayStreak(
      StreakState(
        current: row.currentCount,
        best: row.bestCount,
        lastActiveDate: row.lastActiveDate,
      ),
      today,
    );
  });
});

final unlockedAchievementsProvider = StreamProvider<Set<String>>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.gamificationDao.watchUnlocked().map(
    (rows) => rows.map((r) => r.achievementKey).toSet(),
  );
});

/// Not used by providers, only a typedef-free helper for the UI.
typedef UnlockedRow = UserAchievement;
