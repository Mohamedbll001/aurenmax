import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [AppSettings])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<String?> getValue(String key) async {
    final row = await (select(
      appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Stream<String?> watchValue(String key) =>
      (select(appSettings)..where((t) => t.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  Stream<List<AppSetting>> watchRange(String from, String until) =>
      (select(appSettings)
            ..where((t) => t.key.isBetweenValues(from, until))
            ..orderBy([(t) => OrderingTerm.desc(t.key)]))
          .watch();

  Future<void> setValue(String key, String value) => into(
    appSettings,
  ).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));

  Future<int> deleteValue(String key) =>
      (delete(appSettings)..where((t) => t.key.equals(key))).go();
}
