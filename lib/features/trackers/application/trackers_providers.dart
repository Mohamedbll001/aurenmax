import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../../today/application/today_providers.dart';
import '../domain/sleep_logic.dart';
import '../domain/water_logic.dart';

final waterGoalProvider = StreamProvider<int>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.settingsDao
      .watchValue(waterGoalSettingKey)
      .map((v) => parseWaterGoal(v));
});

/// Total ml drunk today.
final todayWaterMlProvider = StreamProvider<int>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  ref.watch(todayKeyProvider);
  final now = ref.read(clockProvider)();
  final from = startOfDay(now);
  final to = DateTime(now.year, now.month, now.day + 1);
  yield* db.trackersDao
      .watchWaterBetween(from, to)
      .map((logs) => logs.fold<int>(0, (sum, l) => sum + l.amountMl));
});

/// Last 7 days, oldest first: (date key, ml).
final weekWaterProvider = StreamProvider<List<(String, int)>>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  ref.watch(todayKeyProvider);
  final now = ref.read(clockProvider)();
  final days = lastNDays(now, 7);
  final from = DateTime(now.year, now.month, now.day - 6);
  final to = DateTime(now.year, now.month, now.day + 1);
  yield* db.trackersDao.watchWaterBetween(from, to).map((logs) {
    final totals = waterTotalsByDay([
      for (final l in logs) (at: l.loggedAt, ml: l.amountMl),
    ], days);
    return [for (final d in days) (d, totals[d]!)];
  });
});

/// Last 7 days, oldest first: (date key, minutes).
final weekSleepProvider = StreamProvider<List<(String, int)>>((ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  ref.watch(todayKeyProvider);
  final days = lastNDays(ref.read(clockProvider)(), 7);
  yield* db.trackersDao.watchSleepBetweenDates(days.first, days.last).map((
    rows,
  ) {
    final minutes = sleepMinutesByDay([
      for (final r in rows)
        (date: r.date, minutes: sleepMinutes(r.bedtime, r.wakeTime)),
    ], days);
    return [for (final d in days) (d, minutes[d]!)];
  });
});

class TrackersActions {
  final AppDatabase db;
  final DateTime Function() clock;

  TrackersActions(this.db, this.clock);

  Future<void> addGlass() => db.trackersDao.addWater(clock(), glassMl);

  Future<bool> undoGlass() {
    final now = clock();
    return db.trackersDao.removeLastWater(
      startOfDay(now),
      DateTime(now.year, now.month, now.day + 1),
    );
  }

  Future<void> setWaterGoal(int ml) =>
      db.settingsDao.setValue(waterGoalSettingKey, '${clampWaterGoal(ml)}');

  /// Returns false (and saves nothing) if the times are not plausible.
  Future<bool> saveSleepFromTimes({
    required int bedHour,
    required int bedMinute,
    required int wakeHour,
    required int wakeMinute,
    int? quality,
  }) async {
    final now = clock();
    final t = sleepFromClockTimes(
      wakeDate: DateTime(now.year, now.month, now.day),
      bedHour: bedHour,
      bedMinute: bedMinute,
      wakeHour: wakeHour,
      wakeMinute: wakeMinute,
    );
    if (!isValidSleep(t.bedtime, t.wake)) return false;
    await db.trackersDao.saveSleep(
      date: wakeDateKey(t.wake),
      bedtime: t.bedtime,
      wakeTime: t.wake,
      quality: quality,
    );
    return true;
  }
}

final trackersActionsProvider = FutureProvider<TrackersActions>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return TrackersActions(db, ref.read(clockProvider));
});
