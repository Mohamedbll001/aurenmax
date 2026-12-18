import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'daily_tasks_dao.g.dart';

@DriftAccessor(tables: [DailyTasks])
class DailyTasksDao extends DatabaseAccessor<AppDatabase>
    with _$DailyTasksDaoMixin {
  DailyTasksDao(super.db);

  Future<List<DailyTask>> tasksFor(String date) =>
      (select(dailyTasks)
            ..where((t) => t.date.equals(date))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  Stream<List<DailyTask>> watchTasksFor(String date) =>
      (select(dailyTasks)
            ..where((t) => t.date.equals(date))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch();

  Stream<List<DailyTask>> watchRange(String from, String until) => (select(
    dailyTasks,
  )..where((t) => t.date.isBetweenValues(from, until))).watch();

  Future<String?> firstPlanDate() async {
    final date = dailyTasks.date;
    final query = selectOnly(dailyTasks)
      ..addColumns([date])
      ..orderBy([OrderingTerm.asc(date)])
      ..limit(1);
    return (await query.getSingleOrNull())?.read(date);
  }

  /// Inserts the plan only if this day has no tasks yet.
  /// Returns true if the plan was created.
  Future<bool> createPlanIfMissing(String date, List<String> taskKeys) {
    return transaction(() async {
      final existing = await tasksFor(date);
      if (existing.isNotEmpty) return false;
      for (final key in taskKeys) {
        await into(dailyTasks).insert(
          DailyTasksCompanion.insert(date: date, taskKey: key),
          mode: InsertMode.insertOrIgnore,
        );
      }
      return true;
    });
  }

  /// A missing task or a repeated tap leaves the original timestamp intact.
  Future<bool> setDone(String date, String taskKey, bool done) async {
    final changed =
        await (update(dailyTasks)..where(
              (t) =>
                  t.date.equals(date) &
                  t.taskKey.equals(taskKey) &
                  t.done.equals(!done),
            ))
            .write(
              DailyTasksCompanion(
                done: Value(done),
                doneAt: Value(done ? DateTime.now() : null),
              ),
            );
    return changed == 1;
  }
}
