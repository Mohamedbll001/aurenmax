import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/wellbeing_dao.dart';
import '../../../core/database/database_providers.dart';
import '../domain/wellbeing_rules.dart';

final wellbeingDaoProvider = FutureProvider<WellbeingDao>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return db.wellbeingDao;
});

/// True when the user has tried to scan repeatedly during the cooldown.
final scanCheckInProvider = StreamProvider<bool>((ref) async* {
  final dao = await ref.watch(wellbeingDaoProvider.future);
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
}
