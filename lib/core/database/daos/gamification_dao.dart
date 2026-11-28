import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'gamification_dao.g.dart';

@DriftAccessor(tables: [XpEvents, Streaks, UserAchievements])
class GamificationDao extends DatabaseAccessor<AppDatabase>
    with _$GamificationDaoMixin {
  GamificationDao(super.db);

  // ---- XP ledger ----

  Future<bool> hasEvent(String sourceType, String sourceId) async {
    final row =
        await (select(xpEvents)..where(
              (t) =>
                  t.sourceType.equals(sourceType) & t.sourceId.equals(sourceId),
            ))
            .getSingleOrNull();
    return row != null;
  }

  Future<void> addEvent(String sourceType, String sourceId, int xp) async {
    await into(xpEvents).insert(
      XpEventsCompanion.insert(
        sourceType: sourceType,
        sourceId: sourceId,
        xp: xp,
      ),
    );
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
