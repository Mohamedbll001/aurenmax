import 'dart:io';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

AppDatabase _memoryDb() => AppDatabase(NativeDatabase.memory());

void main() {
  late AppDatabase db;

  setUp(() => db = _memoryDb());
  tearDown(() => db.close());

  group('ProfileDao', () {
    test('starts empty, saves, and keeps a single row', () async {
      expect(await db.profileDao.getProfile(), isNull);

      await db.profileDao.saveProfile(
        const UserProfilesCompanion(
          displayName: Value('Alex'),
          birthYear: Value(1999),
        ),
      );
      await db.profileDao.saveProfile(
        const UserProfilesCompanion(skinType: Value('oily')),
      );

      final profile = await db.profileDao.getProfile();
      expect(profile!.displayName, 'Alex');
      expect(profile.birthYear, 1999);
      expect(profile.skinType, 'oily');
      expect(profile.onboardingDone, isFalse);
      expect((await db.select(db.userProfiles).get()).length, 1);
    });

    test('markOnboardingDone sets the flag', () async {
      await db.profileDao.markOnboardingDone();
      expect((await db.profileDao.getProfile())!.onboardingDone, isTrue);
    });
  });

  group('SettingsDao', () {
    test('set, overwrite, read and delete', () async {
      expect(await db.settingsDao.getValue('theme'), isNull);
      await db.settingsDao.setValue('theme', 'dark');
      await db.settingsDao.setValue('theme', 'light');
      expect(await db.settingsDao.getValue('theme'), 'light');
      await db.settingsDao.deleteValue('theme');
      expect(await db.settingsDao.getValue('theme'), isNull);
    });
  });

  group('ConsentDao', () {
    test('is append-only and returns the latest decision', () async {
      await db.consentDao.record(
        consentType: 'biometric',
        granted: true,
        policyVersion: '1',
      );
      await db.consentDao.record(
        consentType: 'biometric',
        granted: false,
        policyVersion: '1',
      );
      final latest = await db.consentDao.latestFor('biometric');
      expect(latest!.granted, isFalse);
      expect((await db.consentDao.all()).length, 2);
      expect(await db.consentDao.latestFor('analytics'), isNull);
    });
  });

  test('database file is encrypted and needs the right key', () async {
    final dir = await Directory.systemTemp.createTemp('aurenmax_db_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/enc.db');

    QueryExecutor open(String key) => NativeDatabase(
      file,
      setup: (raw) => raw.execute("PRAGMA key = '$key';"),
    );

    var enc = AppDatabase(open('correct-key'));
    await enc.settingsDao.setValue('hello', 'world');
    await enc.close();

    // A normal SQLite file starts with this text; an encrypted one does not.
    final header = String.fromCharCodes(await file.openRead(0, 15).first);
    expect(header, isNot(startsWith('SQLite format 3')));

    enc = AppDatabase(open('correct-key'));
    expect(await enc.settingsDao.getValue('hello'), 'world');
    await enc.close();

    final wrong = AppDatabase(open('wrong-key'));
    await expectLater(wrong.settingsDao.getValue('hello'), throwsA(anything));
    try {
      await wrong.close();
    } catch (_) {}
  });
}
