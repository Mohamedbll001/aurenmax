import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/wellbeing_dao.dart';
import '../../../core/database/database_providers.dart';
import '../../onboarding/application/onboarding_controller.dart'
    show clockProvider;
import '../domain/wellbeing_rules.dart';

final wellbeingDaoProvider = FutureProvider<WellbeingDao>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return db.wellbeingDao;
});

/// True when the user has tried to scan repeatedly during the cooldown.
final scanCheckInProvider = StreamProvider<bool>((ref) async* {
  final pruning = ref.watch(wellbeingRetentionProvider.future);
  final daoReady = ref.watch(wellbeingDaoProvider.future);
  await pruning;
  final dao = await daoReady;
  yield* dao.watchOpen().map(
    (flags) => flags.any(
      (flag) => flag.kind == WellbeingFlagKind.scanFrequency.storageKey,
    ),
  );
});

final wellbeingActionsProvider = FutureProvider<WellbeingActions>((ref) async {
  return WellbeingActions(await ref.watch(appDatabaseProvider.future));
});

class WellbeingActions {
  const WellbeingActions(this._db);

  final AppDatabase _db;

  /// Dismissing the pause consumes the current attempt history. The scan
  /// cooldown stays active, but three new blocked attempts are required before
  /// the pause can return.
  Future<void> dismissScanCheckIn() => _db.transaction(() async {
    await _db.wellbeingDao.resolve(WellbeingFlagKind.scanFrequency.storageKey);
    await _db.settingsDao.deleteValue(scanAttemptsSettingKey);
  });

  /// Applies the local retention policy without touching chats, scans, photos
  /// or the scan cooldown.
  Future<void> pruneExpired(DateTime now) => _db.transaction(() async {
    await _db.wellbeingDao.purgeExpired(now);
    final stored = await _db.settingsDao.getValue(scanAttemptsSettingKey);
    if (stored == null) return;
    final recent = pruneScanAttempts(decodeScanAttempts(stored), now);
    if (recent.isEmpty) {
      await _db.settingsDao.deleteValue(scanAttemptsSettingKey);
    } else {
      final encoded = encodeScanAttempts(recent);
      if (encoded != stored) {
        await _db.settingsDao.setValue(scanAttemptsSettingKey, encoded);
      }
    }
  });

  /// Explicit user deletion of all derived wellbeing records.
  Future<void> deleteAll() => _db.transaction(() async {
    await _db.wellbeingDao.deleteAll();
    await _db.settingsDao.deleteValue(scanAttemptsSettingKey);
  });
}

/// Runs the retention policy at startup and whenever the app resumes.
final wellbeingRetentionProvider = FutureProvider<void>((ref) async {
  final actions = await ref.watch(wellbeingActionsProvider.future);
  await actions.pruneExpired(ref.read(clockProvider)());
});
