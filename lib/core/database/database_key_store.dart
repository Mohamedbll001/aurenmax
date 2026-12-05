import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Creates and stores the database encryption key in the Android Keystore
/// (through flutter_secure_storage). The key never leaves the device.
class DatabaseKeyStore {
  DatabaseKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _keyName = 'aurenmax_db_key_v1';
  final FlutterSecureStorage _storage;

  /// Returns a 64-character hex key (256 bits). Creates it on first call.
  Future<String> getOrCreateKey({required bool databaseExists}) async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null) {
      if (!isDatabaseKey(existing)) throw const DatabaseKeyUnavailable();
      return existing;
    }
    if (databaseExists) throw const DatabaseKeyUnavailable();

    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final key = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _keyName, value: key);
    return key;
  }

  Future<void> deleteKey() => _storage.delete(key: _keyName);
}

bool isDatabaseKey(String key) => RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(key);

class DatabaseKeyUnavailable implements Exception {
  const DatabaseKeyUnavailable();
}
