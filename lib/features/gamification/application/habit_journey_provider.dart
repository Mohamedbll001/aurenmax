import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/date_key.dart';
import '../../today/application/today_providers.dart';
import '../domain/habit_journey.dart';

final habitJourneyProvider = StreamProvider.autoDispose<HabitJourney>((
  ref,
) async* {
  final day = ref.watch(todayKeyProvider);
  final today = DateTime.parse(day);
  final from = dateKey(DateTime(today.year, today.month, today.day - 30));
  final db = await ref.watch(appDatabaseProvider.future);
  final firstPlan = await db.dailyTasksDao.firstPlanDate();
  yield* db.dailyTasksDao
      .watchRange(from, day)
      .asyncMap(
        (tasks) async => buildHabitJourney(
          tasks.map((task) => (day: task.date, done: task.done)),
          today: today,
          firstPlan: firstPlan ?? await db.dailyTasksDao.firstPlanDate(),
        ),
      );
});
