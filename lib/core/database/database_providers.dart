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
