import 'dart:io';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final at = DateTime(2026, 11, 28);

  test('keeps order, limits history and clears', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    for (final text in ['1', '2', '3']) {
      await db.chatDao.add(role: 'user', content: text, at: at);
    }
    expect((await db.chatDao.latest(2)).map((m) => m.content), ['2', '3']);
    expect(await db.chatDao.watchAll().first, hasLength(3));
    await db.chatDao.clear();
    expect(await db.chatDao.latest(10), isEmpty);
  });

  test('upgrade from v4 adds chat_messages and keeps data', () async {
    final dir = await Directory.systemTemp.createTemp('aurenmax_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old.settingsDao.setValue('kept', 'yes');
    await old.customStatement('DROP TABLE chat_messages');
    await old.customStatement('PRAGMA user_version = 4');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.settingsDao.getValue('kept'), 'yes');
    await db.chatDao.add(role: 'user', content: 'hi', at: at);
    expect(await db.chatDao.latest(1), hasLength(1));
  });
}
