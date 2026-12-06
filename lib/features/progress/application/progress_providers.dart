import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/date_key.dart';
import '../../today/application/today_providers.dart';
import '../data/routine_store.dart';
import '../domain/habit_report.dart';
import '../domain/skincare_routine.dart';

final habitReportProvider = StreamProvider.autoDispose
    .family<HabitReport, ReportPeriod>((ref, period) async* {
      final day = ref.watch(todayKeyProvider);
      final now = DateTime.parse(day);
      final from = dateKey(DateTime(now.year, now.month, now.day - 29));
      final db = await ref.watch(appDatabaseProvider.future);
      yield* db.dailyTasksDao
          .watchRange(from, day)
          .map(
            (tasks) => summarizeHabits(
              tasks.map((task) => (day: task.date, done: task.done)),
              now,
              period,
            ),
          );
    });

final routineStoreProvider = FutureProvider<RoutineStore>((ref) async {
  return RoutineStore(await ref.watch(appDatabaseProvider.future));
});

final routineStepsProvider = StreamProvider.autoDispose
    .family<List<RoutineStep>, RoutineTime>((ref, time) async* {
      final store = await ref.watch(routineStoreProvider.future);
      yield* store.watchSteps(time);
    });

final routineCompleteProvider = StreamProvider.autoDispose
    .family<bool, RoutineTime>((ref, time) async* {
      final day = ref.watch(todayKeyProvider);
      final store = await ref.watch(routineStoreProvider.future);
      yield* store.watchCompletion(time, day);
    });

final skinObservationProvider = StreamProvider.autoDispose<SkinObservation?>((
  ref,
) async* {
  final day = ref.watch(todayKeyProvider);
  final store = await ref.watch(routineStoreProvider.future);
  yield* store.watchObservation(day);
});

final recentSkinObservationsProvider =
    StreamProvider.autoDispose<List<({DateTime day, SkinObservation note})>>((
      ref,
    ) async* {
      final day = ref.watch(todayKeyProvider);
      final store = await ref.watch(routineStoreProvider.future);
      yield* store.watchRecent(day);
    });
