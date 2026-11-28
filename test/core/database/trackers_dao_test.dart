import 'package:aurenmax/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  final dayStart = DateTime(2026, 11, 28);
  final dayEnd = DateTime(2026, 11, 29);

  test('water logs are returned per range, oldest first', () async {
    final dao = db.trackersDao;
    await dao.addWater(DateTime(2026, 11, 28, 20), 250);
    await dao.addWater(DateTime(2026, 11, 28, 8), 500);
    await dao.addWater(DateTime(2026, 11, 29, 0, 0), 250); // next day

    final logs = await dao.waterBetween(dayStart, dayEnd);
    expect(logs.map((l) => l.amountMl), [500, 250]);
  });

  test('removeLastWater removes only the latest log of the day', () async {
    final dao = db.trackersDao;
    await dao.addWater(DateTime(2026, 11, 28, 8), 500);
    await dao.addWater(DateTime(2026, 11, 28, 20), 250);

    expect(await dao.removeLastWater(dayStart, dayEnd), isTrue);
    final logs = await dao.waterBetween(dayStart, dayEnd);
    expect(logs.single.amountMl, 500);

    await dao.removeLastWater(dayStart, dayEnd);
    expect(await dao.removeLastWater(dayStart, dayEnd), isFalse);
  });

  test('sleep is one row per date (upsert)', () async {
    final dao = db.trackersDao;
    await dao.saveSleep(
      date: '2026-11-28',
      bedtime: DateTime(2026, 11, 27, 23),
      wakeTime: DateTime(2026, 11, 28, 7),
      quality: 3,
    );
    await dao.saveSleep(
      date: '2026-11-28',
      bedtime: DateTime(2026, 11, 28, 0, 30),
      wakeTime: DateTime(2026, 11, 28, 8),
    );

    final row = await dao.sleepFor('2026-11-28');
    expect(row!.bedtime, DateTime(2026, 11, 28, 0, 30));
    expect(row.quality, isNull);
  });

  test('upgrade from schema v3 keeps data and adds the M7 tables', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) {
        raw.execute('''
          CREATE TABLE daily_tasks (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            task_key TEXT NOT NULL,
            done INTEGER NOT NULL DEFAULT 0,
            done_at INTEGER NULL,
            UNIQUE (date, task_key)
          );
        ''');
        raw.execute(
          "INSERT INTO daily_tasks (date, task_key, done) "
          "VALUES ('2026-11-27', 'water', 1);",
        );
        raw.execute('''
          CREATE TABLE xp_events (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            source_type TEXT NOT NULL,
            source_id TEXT NOT NULL,
            xp INTEGER NOT NULL,
            created_at INTEGER NOT NULL DEFAULT 0,
            UNIQUE (source_type, source_id)
          );
        ''');
        raw.execute(
          "INSERT INTO xp_events (source_type, source_id, xp) "
          "VALUES ('task', '2026-11-27:water', 10);",
        );
        raw.execute('PRAGMA user_version = 3;');
      },
    );
    final old = AppDatabase(executor);
    addTearDown(old.close);

    expect(await old.gamificationDao.totalXp(), 10);
    expect(
      (await old.dailyTasksDao.tasksFor('2026-11-27')).single.done,
      isTrue,
    );

    await old.trackersDao.addWater(DateTime(2026, 11, 28, 8), 250);
    expect(await old.trackersDao.waterBetween(dayStart, dayEnd), hasLength(1));
  });
}
