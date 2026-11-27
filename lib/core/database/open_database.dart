import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Opens the app database file, encrypted with SQLite3MultipleCiphers.
/// [key] is the hex key from DatabaseKeyStore (hex characters are safe in SQL).
QueryExecutor openEncryptedExecutor(String key) {
  return driftDatabase(
    name: 'aurenmax',
    native: DriftNativeOptions(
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
      },
    ),
  );
}
