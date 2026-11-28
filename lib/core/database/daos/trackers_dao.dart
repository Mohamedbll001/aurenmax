import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'trackers_dao.g.dart';

@DriftAccessor(tables: [WaterLogs, SleepLogs])
class TrackersDao extends DatabaseAccessor<AppDatabase>
    with _$TrackersDaoMixin {
  TrackersDao(super.db);

  // ---- Water ----

  Future<void> addWater(DateTime at, int amountMl) =>
      into(waterLogs)
          .insert(WaterLogsCompanion.insert(loggedAt: at, amountMl: amountMl));

  /// Logs in [from] (inclusive) to [to] (exclusive), oldest first.
  Stream<List<WaterLog>> watchWaterBetween(DateTime from, DateTime to) =>
      (select(waterLogs)
            ..where((t) => t.loggedAt.isBiggerOrEqualValue(from))
            ..where((t) => t.loggedAt.isSmallerThanValue(to))
            ..orderBy([(t) => OrderingTerm.asc(t.loggedAt)]))
          .watch();

  Future<List<WaterLog>> waterBetween(DateTime from, DateTime to) =>
      (select(waterLogs)
            ..where((t) => t.loggedAt.isBiggerOrEqualValue(from))
            ..where((t) => t.loggedAt.isSmallerThanValue(to))
            ..orderBy([(t) => OrderingTerm.asc(t.loggedAt)]))
          .get();

  /// Removes the latest log in the given range. Returns true if one existed.
  Future<bool> removeLastWater(DateTime from, DateTime to) async {
    final logs = await waterBetween(from, to);
    if (logs.isEmpty) return false;
    await (delete(waterLogs)..where((t) => t.id.equals(logs.last.id))).go();
    return true;
  }

  // ---- Sleep ----

  Future<void> saveSleep({
    required String date,
    required DateTime bedtime,
    required DateTime wakeTime,
    int? quality,
  }) {
    final row = SleepLogsCompanion.insert(
      date: date,
      bedtime: bedtime,
      wakeTime: wakeTime,
      quality: Value(quality),
    );
    // `date` is UNIQUE (not the primary key), so say it is the conflict target.
    return into(
      sleepLogs,
    ).insert(row, onConflict: DoUpdate((old) => row, target: [sleepLogs.date]));
  }

  Future<SleepLog?> sleepFor(String date) =>
      (select(sleepLogs)..where((t) => t.date.equals(date))).getSingleOrNull();

  Stream<List<SleepLog>> watchSleepBetweenDates(String from, String to) =>
      (select(sleepLogs)
            ..where((t) => t.date.isBiggerOrEqualValue(from))
            ..where((t) => t.date.isSmallerOrEqualValue(to))
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .watch();
}
