import 'package:aurenmax/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('plan is created once per day', () async {
    final dao = db.dailyTasksDao;
    expect(await dao.createPlanIfMissing('2026-11-27', ['water', 'a']), isTrue);
    expect(await dao.createPlanIfMissing('2026-11-27', ['b', 'c']), isFalse);

    final tasks = await dao.tasksFor('2026-11-27');
    expect(tasks.map((t) => t.taskKey), ['water', 'a']);
    expect(tasks.every((t) => !t.done), isTrue);
  });

  test('days are independent', () async {
    final dao = db.dailyTasksDao;
    await dao.createPlanIfMissing('2026-11-27', ['water']);
    await dao.createPlanIfMissing('2026-11-28', ['water', 'a']);

    expect(await dao.tasksFor('2026-11-27'), hasLength(1));
    expect(await dao.tasksFor('2026-11-28'), hasLength(2));
  });

  test('setDone toggles done and doneAt', () async {
    final dao = db.dailyTasksDao;
    await dao.createPlanIfMissing('2026-11-27', ['water', 'a']);

    await dao.setDone('2026-11-27', 'a', true);
    var tasks = await dao.tasksFor('2026-11-27');
    expect(tasks.firstWhere((t) => t.taskKey == 'a').done, isTrue);
    expect(tasks.firstWhere((t) => t.taskKey == 'a').doneAt, isNotNull);
    expect(tasks.firstWhere((t) => t.taskKey == 'water').done, isFalse);

    await dao.setDone('2026-11-27', 'a', false);
    tasks = await dao.tasksFor('2026-11-27');
    expect(tasks.firstWhere((t) => t.taskKey == 'a').done, isFalse);
    expect(tasks.firstWhere((t) => t.taskKey == 'a').doneAt, isNull);
  });

  test('upgrade from schema v2 keeps tasks and adds the M6 tables', () async {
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
        raw.execute('PRAGMA user_version = 2;');
      },
    );
    final old = AppDatabase(executor);
    addTearDown(old.close);

    final tasks = await old.dailyTasksDao.tasksFor('2026-11-27');
    expect(tasks.single.done, isTrue);

    expect(await old.gamificationDao.totalXp(), 0);
    expect(
      await old.gamificationDao.creditTaskOnce('2026-11-27', 'water'),
      isTrue,
    );
    expect(
      await old.gamificationDao.creditTaskOnce('2026-11-27', 'water'),
      isFalse,
    );
    expect(await old.gamificationDao.totalXp(), 10);
    await old.gamificationDao.unlock('first_step');
    expect(await old.gamificationDao.unlockedKeys(), {'first_step'});
  });

  test('upgrade from schema v1 keeps data and adds daily_tasks', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) {
        raw.execute('''
          CREATE TABLE user_profile (
            id INTEGER NOT NULL DEFAULT 1,
            display_name TEXT NULL,
            birth_year INTEGER NULL,
            skin_type TEXT NULL,
            hair_type TEXT NULL,
            goals_json TEXT NOT NULL DEFAULT '[]',
            units TEXT NOT NULL DEFAULT 'metric',
            onboarding_done INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL DEFAULT 0,
            updated_at INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (id)
          );
        ''');
        raw.execute(
          "INSERT INTO user_profile (id, display_name, birth_year, "
          "onboarding_done) VALUES (1, 'Goblin', 1995, 1);",
        );
        raw.execute('PRAGMA user_version = 1;');
      },
    );
    final old = AppDatabase(executor);
    addTearDown(old.close);

    final profile = await old.profileDao.getProfile();
    expect(profile!.displayName, 'Goblin');
    expect(profile.onboardingDone, isTrue);

    expect(await old.dailyTasksDao.tasksFor('2026-11-27'), isEmpty);
    expect(
      await old.dailyTasksDao.createPlanIfMissing('2026-11-27', ['water']),
      isTrue,
    );
  });
}
