import 'dart:io';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/coach_memory/domain/memory_rules.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('creates, edits, disables and hard-deletes manual memories', () async {
    final dao = db.coachMemoriesDao;
    expect(
      await dao.save(
        category: MemoryCategory.goal,
        text: '  Walk\n daily  ',
        enabled: false,
      ),
      MemoryWriteResult.saved,
    );
    final memory = (await dao.watchAll().first).single;
    expect(memory.content, 'Walk daily');
    expect(memory.category, 'goal');
    expect(await dao.enabledForContext(), isEmpty);
    expect(await dao.setEnabled(memory.id, true), 1);
    expect((await dao.enabledForContext()).single.id, memory.id);
    expect(
      await dao.save(
        id: memory.id,
        category: MemoryCategory.preference,
        text: 'Prefer evening walks',
        enabled: true,
      ),
      MemoryWriteResult.saved,
    );
    expect((await dao.watchAll().first).single.content, 'Prefer evening walks');
    expect(await dao.setEnabled(memory.id, false), 1);
    expect(await dao.enabledForContext(), isEmpty);
    expect(await dao.deleteMemory(memory.id), 1);
    expect(await dao.watchAll().first, isEmpty);
  });

  test('enforces text and row limits across concurrent creates', () async {
    final dao = db.coachMemoriesDao;
    Future<MemoryWriteResult> save(String text) =>
        dao.save(category: MemoryCategory.goal, text: text, enabled: true);
    expect(await save('   '), MemoryWriteResult.blank);
    expect(await save('é' * 201), MemoryWriteResult.tooLong);
    expect(await save('Tengo diabetes'), MemoryWriteResult.sensitive);
    final writes = await Future.wait([
      for (var i = 0; i < 31; i++) save('A walk at time $i'),
    ]);
    expect(
      writes.where((value) => value == MemoryWriteResult.saved),
      hasLength(30),
    );
    expect(
      writes.where((value) => value == MemoryWriteResult.atLimit),
      hasLength(1),
    );
    expect(await dao.enabledForContext(), hasLength(10));
    expect(await dao.deleteAll(), 30);
    expect(await dao.watchAll().first, isEmpty);
  });

  test('migrates a version 5 database and keeps the original data', () async {
    final dir = await Directory.systemTemp.createTemp('aurenmax-v5-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/v5.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await old.settingsDao.setValue('legacy', 'preserved');
    await old.chatDao.add(
      role: 'user',
      content: 'Earlier chat',
      at: DateTime(2026, 11),
    );
    await old.customStatement('DROP TABLE coach_memories');
    await old.customStatement('PRAGMA user_version = 5');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect(await upgraded.settingsDao.getValue('legacy'), 'preserved');
    expect((await upgraded.chatDao.latest(1)).single.content, 'Earlier chat');
    expect(await upgraded.coachMemoriesDao.watchAll().first, isEmpty);
    expect(
      await upgraded.coachMemoriesDao.save(
        category: MemoryCategory.routine,
        text: 'Read daily',
        enabled: false,
      ),
      MemoryWriteResult.saved,
    );
  });
}
