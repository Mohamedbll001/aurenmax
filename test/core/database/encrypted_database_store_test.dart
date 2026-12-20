import 'package:aurenmax/features/coach_memory/domain/memory_rules.dart';
import 'package:aurenmax/features/gamification/application/gamification_service.dart';
import 'package:aurenmax/features/me/application/profile_customization.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';

import 'dart:convert';
import 'dart:io';

import 'package:aurenmax/core/database/database_key_store.dart';
import 'package:aurenmax/core/database/encrypted_database_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

const _keyName = 'aurenmax_db_key_v1';
const _marker = 'synthetic-private-database-content-7f84';

void main() {
  late Directory dir;
  late File file;
  late EncryptedDatabaseStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('aurenmax-encrypted-');
    file = File('${dir.path}/aurenmax.sqlite');
    FlutterSecureStorage.setMockInitialValues({});
    store = EncryptedDatabaseStore(
      DatabaseKeyStore(),
      locate: () async => file,
      tempPath: dir.path,
    );
  });
  tearDown(() => dir.delete(recursive: true));

  test(
    'legacy task awards survive encrypted reopen and cannot pay twice',
    () async {
      const day = '2026-12-06';
      final original = await store.open();
      await original.dailyTasksDao.createPlanIfMissing(day, ['water']);
      await ProfileEditor(original)
          .save('Nour', ProfileAvatar.peak, ProfileBanner.tide);
      // Existing v9 undo, orphan and unrelated records. No automatic rewrites.
      await original.customStatement("""
      INSERT INTO xp_events (source_type, source_id, xp) VALUES
        ('task', '2026-12-06:water', 10),
        ('task', '2026-12-07:missing', 10),
        ('other', '2026-12-06:water', 20)
    """);
      await store.close(original);
      final db = await store.open();
      addTearDown(() => store.close(db));
      expect((await db.profileDao.getProfile())?.displayName, 'Nour');
      expect(await db.settingsDao.getValue(profileAvatarSettingKey), 'peak');
      expect(await db.settingsDao.getValue(profileBannerSettingKey), 'tide');
      expect(await db.gamificationDao.watchTaskCredits().first, (
        xp: 10,
        days: 1,
      ));
      final result = await GamificationService(db).completeTask(day, 'water');
      expect(result.xpGained, 0);
      expect(result.totalXp, 40);
      expect((await db.select(db.xpEvents).get()).length, 3);
      expect((await db.dailyTasksDao.tasksFor(day)).single.done, isTrue);
    },
  );

  test(
    'missing and incorrect keys preserve the original encrypted database',
    () async {
      final original = await store.open();
      await original.settingsDao.setValue('probe', _marker);
      await store.close(original);
      final key = (await const FlutterSecureStorage().read(key: _keyName))!;
      final bytes = await file.readAsBytes();

      FlutterSecureStorage.setMockInitialValues({});
      await expectLater(store.open(), throwsA(isA<DatabaseKeyUnavailable>()));
      expect(await const FlutterSecureStorage().read(key: _keyName), isNull);
      expect(await file.readAsBytes(), bytes);

      FlutterSecureStorage.setMockInitialValues({_keyName: 'a' * 64});
      await expectLater(store.open(), throwsException);
      expect(await file.readAsBytes(), bytes);

      FlutterSecureStorage.setMockInitialValues({_keyName: key});
      final reopened = await store.open();
      addTearDown(() => store.close(reopened));
      expect(await reopened.settingsDao.getValue('probe'), _marker);
    },
  );

  test('file, rollback journal and WAL omit plaintext data', () async {
    final db = await store.open();
    addTearDown(() => store.close(db));
    await db.customSelect('PRAGMA journal_mode=DELETE').get();
    await db.settingsDao.setValue('probe', _marker);
    Future<void> expectOpaque(File data) async {
      expect(await data.exists(), isTrue);
      final bytes = await data.readAsBytes();
      expect(bytes.length, greaterThan(32));
      expect(latin1.decode(bytes), isNot(contains(_marker)));
    }

    await expectOpaque(file);
    expect(
      latin1.decode(await file.readAsBytes()),
      isNot(startsWith('SQLite format 3')),
    );

    await db.transaction(() async {
      await db.settingsDao.setValue('probe', 'replacement');
      await expectOpaque(File('${file.path}-journal'));
    });

    await db.customSelect('PRAGMA journal_mode=WAL').get();
    await db.settingsDao.setValue('probe', _marker);
    await expectOpaque(File('${file.path}-wal'));
    expect(await db.settingsDao.getValue('probe'), _marker);
  });

  test(
    'confirmed recovery removes the unusable vault and creates a fresh key',
    () async {
      final db = await store.open();
      await db.settingsDao.setValue('probe', _marker);
      await db.coachMemoriesDao.save(
        category: MemoryCategory.goal,
        text: 'Go for a walk',
        enabled: true,
      );
      await db.wellbeingDao.ensureOpen(
        kind: WellbeingFlagKind.distress.storageKey,
        severity: 3,
        at: DateTime.utc(2026, 12, 6),
      );
      await db.settingsDao.setValue(scanAttemptsSettingKey, 'test-attempts');
      await store.close(db);
      final oldKey = await const FlutterSecureStorage().read(key: _keyName);
      FlutterSecureStorage.setMockInitialValues({});
      await store.reset();
      expect(await file.exists(), isFalse);
      final fresh = await store.open();
      addTearDown(() => store.close(fresh));
      expect(await fresh.settingsDao.getValue('probe'), isNull);
      expect(await fresh.coachMemoriesDao.watchAll().first, isEmpty);
      expect(await fresh.wellbeingDao.open(), isEmpty);
      expect(await fresh.settingsDao.getValue(scanAttemptsSettingKey), isNull);
      expect(
        await const FlutterSecureStorage().read(key: _keyName),
        isNot(oldKey),
      );
    },
  );
}
