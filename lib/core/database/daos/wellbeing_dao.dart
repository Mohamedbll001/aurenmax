import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'wellbeing_dao.g.dart';

@DriftAccessor(tables: [WellbeingFlags])
class WellbeingDao extends DatabaseAccessor<AppDatabase>
    with _$WellbeingDaoMixin {
  WellbeingDao(super.db);

  /// Adds one unresolved flag per kind. Repeated signals refresh nothing:
  /// the first open flag is enough to keep the gentle path active.
  Future<bool> ensureOpen({
    required String kind,
    required int severity,
    required DateTime at,
  }) async {
    final open =
        await (select(wellbeingFlags)
              ..where((flag) => flag.kind.equals(kind) & flag.resolved.not())
              ..limit(1))
            .getSingleOrNull();
    if (open != null) return false;
    await into(wellbeingFlags).insert(
      WellbeingFlagsCompanion.insert(
        kind: kind,
        severity: severity,
        createdAt: Value(at.toUtc()),
      ),
    );
    return true;
  }

  Stream<List<WellbeingFlag>> watchOpen() =>
      (select(wellbeingFlags)
            ..where((flag) => flag.resolved.not())
            ..orderBy([(flag) => OrderingTerm.desc(flag.createdAt)]))
          .watch();

  Future<List<WellbeingFlag>> open() =>
      (select(wellbeingFlags)
            ..where((flag) => flag.resolved.not())
            ..orderBy([(flag) => OrderingTerm.desc(flag.createdAt)]))
          .get();

  Future<int> resolve(String kind) =>
      (update(wellbeingFlags)
            ..where((flag) => flag.kind.equals(kind) & flag.resolved.not()))
          .write(const WellbeingFlagsCompanion(resolved: Value(true)));

  Future<int> resolveAll() =>
      (update(wellbeingFlags)..where((flag) => flag.resolved.not())).write(
        const WellbeingFlagsCompanion(resolved: Value(true)),
      );
}
