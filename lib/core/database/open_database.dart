import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_key_store.dart';

Future<File> appDatabaseFile() async => File(
  p.join((await getApplicationDocumentsDirectory()).path, 'aurenmax.sqlite'),
);

/// Opens the app database file, encrypted with SQLite3MultipleCiphers.
/// [key] is the hex key from DatabaseKeyStore (hex characters are safe in SQL).
QueryExecutor openEncryptedExecutor(String key, File file, {String? tempPath}) {
  if (!isDatabaseKey(key)) throw const DatabaseKeyUnavailable();
  return driftDatabase(
    name: 'aurenmax',
    native: DriftNativeOptions(
      databasePath: () async => file.path,
      tempDirectoryPath: tempPath == null ? null : () async => tempPath,
      setup: (rawDb) {
        rawDb.execute("PRAGMA key = '$key';");
        // Plain SQLite ignores this pragma and returns no rows. In that case
        // the data would NOT be encrypted, so we refuse to continue.
        final cipher = rawDb.select('PRAGMA cipher;');
        if (cipher.isEmpty) {
          throw StateError(
            'SQLite3MultipleCiphers is not active: refusing to open an '
            'unencrypted database. Check the hooks section in pubspec.yaml.',
          );
        }
        // Authenticate the file before Drift attempts to access or migrate it.
        rawDb.select('SELECT name FROM sqlite_master LIMIT 1');
      },
    ),
  );
}
