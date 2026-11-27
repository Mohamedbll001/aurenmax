import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'database_key_store.dart';
import 'open_database.dart';

final databaseKeyStoreProvider = Provider<DatabaseKeyStore>(
  (ref) => DatabaseKeyStore(),
);

/// The single encrypted database for the whole app.
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final key = await ref.watch(databaseKeyStoreProvider).getOrCreateKey();
  final db = AppDatabase(openEncryptedExecutor(key));
  ref.onDispose(db.close);
  return db;
});

/// Counts app launches in the encrypted settings table. It proves that data
/// survives restarts, and the app waits for it before showing any screen.
final launchCountProvider = FutureProvider<int>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final previous =
      int.tryParse(await db.settingsDao.getValue('launch_count') ?? '') ?? 0;
  final next = previous + 1;
  await db.settingsDao.setValue('launch_count', '$next');
  debugPrint('AurenMax DB ready (encrypted). launch_count=$next');
  return next;
});
