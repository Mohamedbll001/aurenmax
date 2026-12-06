import 'dart:io';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
import 'package:drift/drift.dart' show MigrationStrategy, QueryExecutor, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds the schema as it existed before the wellbeing uniqueness index.
/// The table layout is unchanged; only the partial index is removed.
class _V8Database extends AppDatabase {
  _V8Database(super.e);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('DROP INDEX IF EXISTS wellbeing_flags_open_kind');
    },
  );
}

void main() {
  test('encrypted v8 data survives the v9 migration', () async {
    final dir = await Directory.systemTemp.createTemp('aurenmax_v8_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/aurenmax.sqlite');
    const key = 'correct-key';

    QueryExecutor open() => NativeDatabase(
      file,
      setup: (raw) => raw.execute("PRAGMA key = '$key';"),
    );

    final now = DateTime.utc(2026, 12, 6, 12);
    final old = _V8Database(open());
    await old.profileDao.saveProfile(
      const UserProfilesCompanion(
        displayName: Value('Sam'),
        birthYear: Value(1990),
      ),
    );
    await old.settingsDao.setValue('language', 'fr');
    final kind = WellbeingFlagKind.distress.storageKey;
    for (final (severity, at) in [
      (1, now),
      (3, now.add(const Duration(hours: 1))),
      (2, now.add(const Duration(hours: 2))),
    ]) {
      await old
          .into(old.wellbeingFlags)
          .insert(
            WellbeingFlagsCompanion.insert(
              kind: kind,
              severity: severity,
              createdAt: Value(at),
            ),
          );
    }
    await old.close();

    final header = String.fromCharCodes(await file.openRead(0, 15).first);
    expect(header, isNot(startsWith('SQLite format 3')));

    final upgraded = AppDatabase(open());
    addTearDown(upgraded.close);
    expect((await upgraded.profileDao.getProfile())?.displayName, 'Sam');
    expect(await upgraded.settingsDao.getValue('language'), 'fr');

    final flags = await upgraded.select(upgraded.wellbeingFlags).get();
    expect(flags, hasLength(3));
    expect(flags.where((flag) => !flag.resolved), hasLength(1));
    expect(flags.singleWhere((flag) => !flag.resolved).severity, 3);

    await expectLater(
      upgraded
          .into(upgraded.wellbeingFlags)
          .insert(
            WellbeingFlagsCompanion.insert(
              kind: kind,
              severity: 1,
              createdAt: Value(now.add(const Duration(hours: 3))),
            ),
          ),
      throwsA(anything),
    );
  });
}
