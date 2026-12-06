import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'wellbeing_dao.g.dart';

@DriftAccessor(tables: [WellbeingFlags])
class WellbeingDao extends DatabaseAccessor<AppDatabase>
    with _$WellbeingDaoMixin {
  WellbeingDao(super.db);

  /// Adds one unresolved flag per kind. Repeated signals never create a second
  /// row; a more urgent signal raises the stored severity without lowering it.
  ///
  /// The upsert is one SQLite statement and the partial unique index is the
  /// final backstop, so overlapping scan/chat writes stay safe.
  Future<bool> ensureOpen({
    required String kind,
    required int severity,
    required DateTime at,
  }) async {
    return db.transaction(() async {
      final existing =
          await (select(wellbeingFlags)
                ..where((flag) => flag.kind.equals(kind) & flag.resolved.not())
                ..limit(1))
              .getSingleOrNull();
      await customInsert(
        'INSERT INTO wellbeing_flags (kind, severity, created_at, resolved) '
        'VALUES (?1, ?2, ?3, 0) '
        'ON CONFLICT(kind) WHERE resolved = 0 '
        'DO UPDATE SET severity = MAX(wellbeing_flags.severity, excluded.severity)',
        variables: [
          Variable.withString(kind),
          Variable.withInt(severity),
          Variable.withDateTime(at.toUtc()),
        ],
        updates: {wellbeingFlags},
      );
      return existing == null;
    });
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
