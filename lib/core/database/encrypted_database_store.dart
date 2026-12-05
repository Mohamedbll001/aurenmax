import 'dart:io';

import 'app_database.dart';
import 'database_key_store.dart';
import 'open_database.dart';

class EncryptedDatabaseStore {
  EncryptedDatabaseStore(
    this._keys, {
    this.locate = appDatabaseFile,
    this.tempPath,
  });

  final DatabaseKeyStore _keys;
  final Future<File> Function() locate;
  final String? tempPath;
  AppDatabase? _opened;
  Future<void>? _closing;

  Future<AppDatabase> open() async {
    await _closing;
    final file = await locate();
    final databaseExists =
        await file.exists() ||
        await File('${file.path}-wal').exists() ||
        await File('${file.path}-journal').exists();
    final key = await _keys.getOrCreateKey(databaseExists: databaseExists);
    final db = AppDatabase(
      openEncryptedExecutor(key, file, tempPath: tempPath),
    );
    _opened = db;
    try {
      await db.customSelect('SELECT name FROM sqlite_master LIMIT 1').get();
      return db;
    } catch (_) {
      await close(db);
      rethrow;
    }
  }

  Future<void> close(AppDatabase db) async {
    if (!identical(_opened, db)) return;
    _opened = null;
    final closing = _closing = db.close();
    try {
      await closing;
    } finally {
      if (identical(_closing, closing)) _closing = null;
    }
  }

  /// Called from the recovery screen after explicit user confirmation.
  Future<void> reset() async {
    if (_opened case final db?) await close(db);
    await _closing;
    final file = await locate();
    for (final suffix in ['-wal', '-shm', '-journal', '']) {
      final target = File('${file.path}$suffix');
      if (await target.exists()) await target.delete();
    }
    await _keys.deleteKey();
  }
}
