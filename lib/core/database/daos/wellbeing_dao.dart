import 'package:drift/drift.dart';

import '../../../features/wellbeing/domain/wellbeing_rules.dart';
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
      final retention = kind == WellbeingFlagKind.scanFrequency.storageKey
          ? scanAttemptWindow
          : coachSignalRetention;
      await (delete(wellbeingFlags)..where(
            (flag) =>
                flag.kind.equals(kind) &
                flag.createdAt.isSmallerOrEqualValue(
                  at.toUtc().subtract(retention),
                ),
          ))
          .go();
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

  /// Deletes derived signals after their local retention window.
  Future<int> purgeExpired(DateTime now) {
    final scanKind = WellbeingFlagKind.scanFrequency.storageKey;
    final utc = now.toUtc();
    return (delete(wellbeingFlags)..where(
          (flag) =>
              (flag.kind.equals(scanKind) &
                  flag.createdAt.isSmallerOrEqualValue(
                    utc.subtract(scanAttemptWindow),
                  )) |
              (flag.kind.equals(scanKind).not() &
                  flag.createdAt.isSmallerOrEqualValue(
                    utc.subtract(coachSignalRetention),
                  )),
        ))
        .go();
  }

  Future<int> deleteCoachSignals() =>
      (delete(wellbeingFlags)..where(
            (flag) => flag.kind.isIn([
              WellbeingFlagKind.distress.storageKey,
              WellbeingFlagKind.restrictiveLanguage.storageKey,
            ]),
          ))
          .go();

  /// User-initiated deletion of every wellbeing signal.
  Future<int> deleteAll() => delete(wellbeingFlags).go();
}
