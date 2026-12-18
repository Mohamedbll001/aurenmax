import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/date_key.dart';
import '../../today/application/today_providers.dart';
import '../domain/habit_journey.dart';

/// Lifetime credits come from the encrypted ledger, outside the score window.
final rankProgressProvider = StreamProvider.autoDispose<RankProgress>((
  ref,
) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.gamificationDao.watchTaskCredits().map(
    (credits) => RankProgress.fromCredits(xp: credits.xp, days: credits.days),
  );
});

final habitJourneyProvider = StreamProvider.autoDispose<HabitJourney>((
  ref,
) async* {
  final day = ref.watch(todayKeyProvider);
  final today = DateTime.parse(day);
  final from = dateKey(DateTime(today.year, today.month, today.day - 30));
  final currentRank = ref.watch(
    rankProgressProvider.selectAsync((p) => p.rank),
  );
  final db = await ref.watch(appDatabaseProvider.future);
  final rank = await currentRank;
  final firstPlan = await db.dailyTasksDao.firstPlanDate();
  yield* db.dailyTasksDao
      .watchRange(from, day)
      .asyncMap(
        (tasks) async => buildHabitJourney(
          tasks.map((task) => (day: task.date, done: task.done)),
          today: today,
          rank: rank,
          firstPlan: firstPlan ?? await db.dailyTasksDao.firstPlanDate(),
        ),
      );
});
