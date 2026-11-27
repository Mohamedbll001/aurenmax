import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'consent_dao.g.dart';

@DriftAccessor(tables: [ConsentLogs])
class ConsentDao extends DatabaseAccessor<AppDatabase> with _$ConsentDaoMixin {
  ConsentDao(super.db);

  /// Appends a consent decision. Returns the new row id.
  Future<int> record({
    required String consentType,
    required bool granted,
    required String policyVersion,
  }) => into(consentLogs).insert(
    ConsentLogsCompanion.insert(
      consentType: consentType,
      granted: granted,
      policyVersion: policyVersion,
    ),
  );

  Future<ConsentLogEntry?> latestFor(String consentType) =>
      (select(consentLogs)
            ..where((t) => t.consentType.equals(consentType))
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<ConsentLogEntry>> all() =>
      (select(consentLogs)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
}
