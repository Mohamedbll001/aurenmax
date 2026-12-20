import 'dart:io';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/open_database.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
import 'package:drift/drift.dart' show MigrationStrategy, QueryExecutor, Value;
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

const _seed = {
  'consent_log': "INSERT INTO consent_log (consent_type, granted, policy_version) VALUES ('privacy_local', 1, '1.1')",
  'daily_tasks': "INSERT INTO daily_tasks (date, task_key, done) VALUES ('2026-12-06', 'water', 1)",
  'xp_events': "INSERT INTO xp_events (source_type, source_id, xp) VALUES ('task', '2026-12-06:water', 10)",
  'streaks': "INSERT INTO streaks (kind, current_count, best_count) VALUES ('daily', 3, 9)",
  'user_achievements':
      "INSERT INTO user_achievements (achievement_key) VALUES ('first_step')",
  'water_logs':
      'INSERT INTO water_logs (logged_at, amount_ml) VALUES (1796544000, 250)',
  'sleep_logs': "INSERT INTO sleep_logs (date, bedtime, wake_time, quality) VALUES ('2026-12-06', 1796518800, 1796544000, 3)",
  'chat_messages': "INSERT INTO chat_messages (role, content, created_at) VALUES ('user', 'Private fixture', 1796544000)",
  'coach_memories': "INSERT INTO coach_memories (category, text, enabled) VALUES ('routine', 'Fixture memory', 1)",
  'face_scans': "INSERT INTO face_scans (id, taken_at, geometry, ready) VALUES ('fixture-scan', 1796544000, '{}', 1)",
};

Future<List<Map<String, Object?>>> _snapshot(
  AppDatabase db,
  String table,
) async => (await db.customSelect('SELECT * FROM "$table" ORDER BY 1').get())
    .map((row) => row.data)
    .toList();

void main() {
  test('encrypted v8 data survives the v9 migration', () async {
    final dir = await Directory.systemTemp.createTemp('aurenmax_v8_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/aurenmax.sqlite');
    final key = '5a' * 32;
    QueryExecutor open() =>
        openEncryptedExecutor(key, file, tempPath: dir.path);

    final now = DateTime.utc(2026, 12, 6, 12);
    final old = _V8Database(open());
    await old.profileDao.saveProfile(
      const UserProfilesCompanion(
        displayName: Value('Sam'),
        birthYear: Value(1990),
      ),
    );
    await old.settingsDao.setValue('language', 'fr');
    await old.settingsDao.setValue('profile_avatar', 'leaf');
    await old.settingsDao.setValue(
      scanAttemptsSettingKey,
      encodeScanAttempts([now]),
    );
    for (final insert in _seed.values) {
      await old.customStatement(insert);
    }
    final before = {
      for (final table in ['user_profile', 'app_settings', ..._seed.keys])
        table: await _snapshot(old, table),
    };
    final kind = WellbeingFlagKind.distress.storageKey;
    final tiedAt = now.subtract(const Duration(minutes: 1));
    int? firstTie;
    for (final (severity, at) in [
      (1, now),
      (3, now.add(const Duration(hours: 1))),
      (2, now.add(const Duration(hours: 2))),
      (3, tiedAt),
      (3, tiedAt),
    ]) {
      final id = await old
          .into(old.wellbeingFlags)
          .insert(
            WellbeingFlagsCompanion.insert(
              kind: kind,
              severity: severity,
              createdAt: Value(at),
            ),
          );
      if (at == tiedAt) firstTie ??= id;
    }
    await old.close();

    final header = String.fromCharCodes(await file.openRead(0, 15).first);
    expect(header, isNot(startsWith('SQLite format 3')));

    final upgraded = AppDatabase(open());
    addTearDown(upgraded.close);
    expect(
      (await upgraded.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .single,
      9,
    );
    for (final entry in before.entries) {
      expect(
        await _snapshot(upgraded, entry.key),
        entry.value,
        reason: entry.key,
      );
    }
    expect((await upgraded.profileDao.getProfile())?.displayName, 'Sam');
    expect(await upgraded.settingsDao.getValue('language'), 'fr');
    expect(await upgraded.settingsDao.getValue('profile_avatar'), 'leaf');
    expect(await upgraded.gamificationDao.watchTaskCredits().first, (
      xp: 10,
      days: 1,
    ));

    final flags = await upgraded.select(upgraded.wellbeingFlags).get();
    expect(flags, hasLength(5));
    final openFlag = flags.singleWhere((flag) => !flag.resolved);
    expect(openFlag.severity, 3);
    expect(openFlag.id, firstTie);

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
