import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/wellbeing/application/wellbeing_providers.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('only one unresolved flag exists per kind', () async {
    final now = DateTime.utc(2026, 12, 6, 12);
    expect(
      await db.wellbeingDao.ensureOpen(
        kind: WellbeingFlagKind.distress.storageKey,
        severity: 2,
        at: now,
      ),
      isTrue,
    );
    expect(
      await db.wellbeingDao.ensureOpen(
        kind: WellbeingFlagKind.distress.storageKey,
        severity: 3,
        at: now.add(const Duration(minutes: 1)),
      ),
      isFalse,
    );
    expect(await db.wellbeingDao.open(), hasLength(1));
  });

  test('SQLite rejects a second open flag for the same kind', () async {
    final kind = WellbeingFlagKind.distress.storageKey;
    final now = DateTime.utc(2026, 12, 6, 12);
    await db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: now);

    await expectLater(
      db
          .into(db.wellbeingFlags)
          .insert(
            WellbeingFlagsCompanion.insert(
              kind: kind,
              severity: 2,
              createdAt: Value(now.add(const Duration(minutes: 1))),
            ),
          ),
      throwsA(anything),
    );
    expect(await db.wellbeingDao.open(), hasLength(1));
  });

  test('a more urgent signal escalates severity and never lowers it', () async {
    final kind = WellbeingFlagKind.distress.storageKey;
    final now = DateTime.utc(2026, 12, 6, 12);
    await db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: now);
    await db.wellbeingDao.ensureOpen(
      kind: kind,
      severity: 3,
      at: now.add(const Duration(minutes: 1)),
    );
    await db.wellbeingDao.ensureOpen(
      kind: kind,
      severity: 2,
      at: now.add(const Duration(minutes: 2)),
    );

    final open = await db.wellbeingDao.open();
    expect(open, hasLength(1));
    expect(open.single.severity, 3);
    expect(open.single.createdAt.isAtSameMomentAs(now), isTrue);
  });

  test('concurrent signals keep one row at the highest severity', () async {
    final kind = WellbeingFlagKind.distress.storageKey;
    final now = DateTime.utc(2026, 12, 6, 12);
    await Future.wait([
      db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: now),
      db.wellbeingDao.ensureOpen(
        kind: kind,
        severity: 3,
        at: now.add(const Duration(seconds: 1)),
      ),
      db.wellbeingDao.ensureOpen(
        kind: kind,
        severity: 2,
        at: now.add(const Duration(seconds: 2)),
      ),
    ]);

    final open = await db.wellbeingDao.open();
    expect(open, hasLength(1));
    expect(open.single.severity, 3);
  });

  test('resolving one kind keeps other flags open', () async {
    await db.wellbeingDao.ensureOpen(
      kind: WellbeingFlagKind.scanFrequency.storageKey,
      severity: 1,
      at: DateTime.utc(2026, 12, 6, 12),
    );
    await db.wellbeingDao.ensureOpen(
      kind: WellbeingFlagKind.restrictiveLanguage.storageKey,
      severity: 2,
      at: DateTime.utc(2026, 12, 6, 12),
    );

    expect(
      await db.wellbeingDao.resolve(WellbeingFlagKind.scanFrequency.storageKey),
      1,
    );
    final open = await db.wellbeingDao.open();
    expect(open.single.kind, WellbeingFlagKind.restrictiveLanguage.storageKey);
  });

  test('a resolved kind can be raised again later', () async {
    final kind = WellbeingFlagKind.scanFrequency.storageKey;
    final now = DateTime.utc(2026, 12, 6, 12);
    await db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: now);
    await db.wellbeingDao.resolve(kind);
    expect(
      await db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: now),
      isTrue,
    );
  });

  test('retention deletes old derived signals and keeps recent ones', () async {
    final now = DateTime.utc(2026, 12, 6, 12);
    Future<void> seed(String kind, int severity, DateTime at, bool resolved) =>
        db
            .into(db.wellbeingFlags)
            .insert(
              WellbeingFlagsCompanion.insert(
                kind: kind,
                severity: severity,
                createdAt: Value(at),
                resolved: Value(resolved),
              ),
            );

    await seed(
      WellbeingFlagKind.scanFrequency.storageKey,
      1,
      now.subtract(scanAttemptWindow + const Duration(hours: 1)),
      true,
    );
    await seed(
      WellbeingFlagKind.distress.storageKey,
      2,
      now.subtract(coachSignalRetention + const Duration(days: 1)),
      true,
    );
    await seed(
      WellbeingFlagKind.restrictiveLanguage.storageKey,
      2,
      now.subtract(coachSignalRetention - const Duration(days: 1)),
      true,
    );
    await seed(
      WellbeingFlagKind.distress.storageKey,
      3,
      now.subtract(scanAttemptWindow - const Duration(hours: 1)),
      false,
    );

    expect(await db.wellbeingDao.purgeExpired(now), 2);
    final remaining = await db.select(db.wellbeingFlags).get();
    expect(remaining, hasLength(2));
    expect(remaining.map((flag) => flag.severity).toSet(), {2, 3});
  });

  test('retention prunes both kinds at their exact cutoff', () async {
    final now = DateTime.utc(2026, 12, 8, 12);
    final scan = WellbeingFlagKind.scanFrequency.storageKey;
    final coach = WellbeingFlagKind.distress.storageKey;
    await db.wellbeingDao.ensureOpen(
      kind: scan,
      severity: 1,
      at: now.subtract(scanAttemptWindow),
    );
    await db.wellbeingDao.ensureOpen(
      kind: coach,
      severity: 3,
      at: now.subtract(coachSignalRetention),
    );
    final justBeforeCutoff = now.subtract(const Duration(seconds: 1));
    expect(await db.wellbeingDao.purgeExpired(justBeforeCutoff), 0);
    expect(await db.wellbeingDao.purgeExpired(now), 2);
    expect(await db.wellbeingDao.open(), isEmpty);
  });

  test('concurrent writes after expiry escalate one fresh signal', () async {
    final now = DateTime.utc(2026, 12, 8, 12);
    final kind = WellbeingFlagKind.distress.storageKey;
    await db.wellbeingDao.ensureOpen(
      kind: kind,
      severity: 3,
      at: now.subtract(coachSignalRetention),
    );

    final results = await Future.wait([
      db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: now),
      db.wellbeingDao.ensureOpen(kind: kind, severity: 2, at: now),
      db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: now),
    ]);

    expect(results.where((created) => created), hasLength(1));
    final flags = await db.select(db.wellbeingFlags).get();
    expect(flags.single.severity, 2);
    expect(flags.single.createdAt.isAtSameMomentAs(now), isTrue);
  });

  test('deleting coach signals keeps the scan check-in', () async {
    final now = DateTime.utc(2026, 12, 6, 12);
    await db.wellbeingDao.ensureOpen(
      kind: WellbeingFlagKind.distress.storageKey,
      severity: 3,
      at: now,
    );
    await db.wellbeingDao.ensureOpen(
      kind: WellbeingFlagKind.scanFrequency.storageKey,
      severity: 1,
      at: now,
    );

    await db.wellbeingDao.deleteCoachSignals();

    final open = await db.wellbeingDao.open();
    expect(open.single.kind, WellbeingFlagKind.scanFrequency.storageKey);
  });

  test('retention prunes stale scan attempts and keeps recent ones', () async {
    final now = DateTime.utc(2026, 12, 6, 12);
    final old = now.subtract(scanAttemptWindow + const Duration(hours: 1));
    final recent = now.subtract(const Duration(hours: 2));
    await db.settingsDao.setValue(
      scanAttemptsSettingKey,
      encodeScanAttempts([old, recent]),
    );
    await db.settingsDao.setValue('last_saved_face_scan', '$old');

    await WellbeingActions(db).pruneExpired(now);

    expect(
      decodeScanAttempts(await db.settingsDao.getValue(scanAttemptsSettingKey)),
      [recent],
    );
    expect(await db.settingsDao.getValue('last_saved_face_scan'), '$old');
  });

  test('user deletion clears every signal but not the scan cooldown', () async {
    final now = DateTime.utc(2026, 12, 6, 12);
    await db.wellbeingDao.ensureOpen(
      kind: WellbeingFlagKind.distress.storageKey,
      severity: 3,
      at: now,
    );
    await db.settingsDao.setValue(
      scanAttemptsSettingKey,
      encodeScanAttempts([now]),
    );
    await db.settingsDao.setValue('last_saved_face_scan', '$now');

    await WellbeingActions(db).deleteAll();

    expect(await db.select(db.wellbeingFlags).get(), isEmpty);
    expect(await db.settingsDao.getValue(scanAttemptsSettingKey), isNull);
    expect(await db.settingsDao.getValue('last_saved_face_scan'), '$now');
  });

  test('v7 upgrades without changing settings and adds flag storage', () async {
    final writer = NativeDatabase.memory(
      setup: (raw) {
        raw.execute(
          'CREATE TABLE app_settings (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',
        );
        raw.execute("INSERT INTO app_settings VALUES ('language', 'fr')");
        raw.execute('PRAGMA user_version = 7');
      },
    );
    final upgraded = AppDatabase(writer);
    addTearDown(upgraded.close);

    expect(await upgraded.settingsDao.getValue('language'), 'fr');
    expect(await upgraded.wellbeingDao.open(), isEmpty);
    expect(
      await upgraded.wellbeingDao.ensureOpen(
        kind: WellbeingFlagKind.distress.storageKey,
        severity: 3,
        at: DateTime.utc(2026, 12, 6, 12),
      ),
      isTrue,
    );
  });
}
