import 'package:drift/drift.dart';

import '../../../features/gamification/domain/level_logic.dart';
import '../app_database.dart';
import '../tables.dart';

part 'gamification_dao.g.dart';

@DriftAccessor(tables: [XpEvents, Streaks, UserAchievements])
class GamificationDao extends DatabaseAccessor<AppDatabase>
    with _$GamificationDaoMixin {
  GamificationDao(super.db);

  // ---- XP ledger ----

  /// Credit only a saved, completed task. Use the affected row count because
  /// the last insert id can belong to an earlier award after a conflict.
  Future<bool> creditTaskOnce(String date, String taskKey) async {
    final inserted = await customUpdate(
      '''
      INSERT INTO xp_events (source_type, source_id, xp)
      SELECT ?, date || ':' || task_key, ?
      FROM daily_tasks WHERE date = ? AND task_key = ? AND done = 1
      ON CONFLICT(source_type, source_id) DO NOTHING
      ''',
      variables: [
        Variable.withString(taskSourceType),
        Variable.withInt(xpPerTask),
        Variable.withString(date),
        Variable.withString(taskKey),
      ],
      updates: {xpEvents},
      updateKind: UpdateKind.insert,
    );
    return inserted == 1;
  }

  /// Match the original plan even after undo. Orphan events from older
  /// versions stay in total XP but cannot qualify for habit rank.
  Stream<({int xp, int days})> watchTaskCredits() => watchTaskCreditCounts()
      .map((counts) => (xp: counts.tasks * xpPerTask, days: counts.days));

  /// The same eligibility rule applies to lifetime and local calendar totals.
  /// Date bounds refer to saved plan keys, independent of insertion time.
  Stream<({int tasks, int days})> watchTaskCreditCounts({
    ({String start, String endExclusive})? range,
  }) {
    return customSelect(
          '''
      SELECT COUNT(*) AS tasks, COUNT(DISTINCT t.date) AS days
      FROM daily_tasks t JOIN xp_events e
        ON e.source_type = ? AND e.source_id = t.date || ':' || t.task_key
      WHERE e.xp = ?
      ${range == null ? '' : 'AND t.date >= ? AND t.date < ?'}
      ''',
          variables: [
            Variable.withString(taskSourceType),
            Variable.withInt(xpPerTask),
            if (range != null) ...[
              Variable.withString(range.start),
              Variable.withString(range.endExclusive),
            ],
          ],
          readsFrom: {xpEvents, attachedDatabase.dailyTasks},
        )
        .map(
          (row) => (tasks: row.read<int>('tasks'), days: row.read<int>('days')),
        )
        .watchSingle()
        .distinct();
  }

  Stream<int> watchTotalXp() {
    final total = xpEvents.xp.sum();
    final query = selectOnly(xpEvents)..addColumns([total]);
    return query.map((row) => (row.read(total) ?? 0).toInt()).watchSingle();
  }

  Future<int> totalXp() {
    final total = xpEvents.xp.sum();
    final query = selectOnly(xpEvents)..addColumns([total]);
    return query.map((row) => (row.read(total) ?? 0).toInt()).getSingle();
  }

  Future<int> countEvents(String sourceType) {
    final count = xpEvents.id.count();
    final query = selectOnly(xpEvents)
      ..addColumns([count])
      ..where(xpEvents.sourceType.equals(sourceType));
    return query.map((row) => row.read(count) ?? 0).getSingle();
  }

  // ---- Streak ----

  Future<StreakEntry?> getStreak(String kind) =>
      (select(streaks)..where((t) => t.kind.equals(kind))).getSingleOrNull();

  Stream<StreakEntry?> watchStreak(String kind) =>
      (select(streaks)..where((t) => t.kind.equals(kind))).watchSingleOrNull();

  Future<void> saveStreak({
    required String kind,
    required int current,
    required int best,
    required String? lastActiveDate,
  }) => into(streaks).insertOnConflictUpdate(
    StreaksCompanion(
      kind: Value(kind),
      currentCount: Value(current),
      bestCount: Value(best),
      lastActiveDate: Value(lastActiveDate),
    ),
  );

  // ---- Achievements ----

  Future<Set<String>> unlockedKeys() async {
    final rows = await select(userAchievements).get();
    return rows.map((r) => r.achievementKey).toSet();
  }

  Stream<List<UserAchievement>> watchUnlocked() => (select(
    userAchievements,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<void> unlock(String key) async {
    await into(userAchievements).insert(
      UserAchievementsCompanion.insert(achievementKey: key),
      mode: InsertMode.insertOrIgnore,
    );
  }
}
