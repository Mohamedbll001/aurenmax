import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/wellbeing/application/wellbeing_providers.dart';
import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'prunes expired signals and attempt times at the retention boundaries',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final now = DateTime.utc(2026, 12, 8, 12);
      final scan = WellbeingFlagKind.scanFrequency.storageKey;
      final distress = WellbeingFlagKind.distress.storageKey;
      final restriction = WellbeingFlagKind.restrictiveLanguage.storageKey;
      await db.wellbeingDao.ensureOpen(
        kind: scan,
        severity: 1,
        at: now.subtract(scanAttemptWindow),
      );
      await db.wellbeingDao.ensureOpen(
        kind: distress,
        severity: 3,
        at: now.subtract(coachSignalRetention),
      );
      await db.wellbeingDao.resolve(distress);
      await db.wellbeingDao.ensureOpen(
        kind: restriction,
        severity: 2,
        at: now.subtract(const Duration(days: 6)),
      );
      final recent = now.subtract(const Duration(minutes: 40));
      await db.settingsDao.setValue(
        scanAttemptsSettingKey,
        encodeScanAttempts([now.subtract(scanAttemptWindow), recent]),
      );
      await db.settingsDao.setValue(
        'last_saved_face_scan',
        now.toIso8601String(),
      );

      await WellbeingActions(db).pruneExpired(now);
      expect(
        (await db.select(db.wellbeingFlags).get()).map((flag) => flag.kind),
        [restriction],
      );
      expect(
        decodeScanAttempts(
          await db.settingsDao.getValue(scanAttemptsSettingKey),
        ),
        [recent],
      );
      expect(
        await db.settingsDao.getValue('last_saved_face_scan'),
        now.toIso8601String(),
      );
    },
  );

  test(
    'a new signal does not revive the severity or timestamp of an expired flag',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final newer = DateTime.utc(2026, 12, 8, 12);
      final older = newer.subtract(coachSignalRetention);
      final kind = WellbeingFlagKind.distress.storageKey;
      await db.wellbeingDao.ensureOpen(kind: kind, severity: 3, at: older);
      expect(
        await db.wellbeingDao.ensureOpen(kind: kind, severity: 1, at: newer),
        isTrue,
      );
      final flag = (await db.wellbeingDao.open()).single;
      expect(flag.severity, 1);
      expect(flag.createdAt.isAtSameMomentAs(newer), isTrue);
    },
  );
}
