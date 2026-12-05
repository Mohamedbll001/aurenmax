import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'database_key_store.dart';
import 'encrypted_database_store.dart';

final databaseKeyStoreProvider = Provider<DatabaseKeyStore>(
  (ref) => DatabaseKeyStore(),
);

final encryptedDatabaseStoreProvider = Provider<EncryptedDatabaseStore>(
  (ref) => EncryptedDatabaseStore(ref.watch(databaseKeyStoreProvider)),
);

/// The single encrypted database for the whole app.
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final store = ref.watch(encryptedDatabaseStoreProvider);
  final opening = store.open();
  ref.onDispose(
    () => unawaited(
      opening.then(store.close, onError: (Object _, StackTrace _) {}),
    ),
  );
  return opening;
});

/// Counts app launches in the encrypted settings table. It proves that data
/// survives restarts, and the app waits for it before showing any screen.
final launchCountProvider = FutureProvider<int>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final previous =
      int.tryParse(await db.settingsDao.getValue('launch_count') ?? '') ?? 0;
  final next = previous + 1;
  await db.settingsDao.setValue('launch_count', '$next');
  return next;
});
