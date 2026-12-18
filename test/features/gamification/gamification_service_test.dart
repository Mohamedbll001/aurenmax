import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/gamification/application/gamification_service.dart';
import 'package:aurenmax/features/progress/data/routine_store.dart';
import 'package:aurenmax/features/progress/domain/skincare_routine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late GamificationService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service = GamificationService(db);
  });
  tearDown(() => db.close());

  Future<void> plan(String date) =>
      db.dailyTasksDao.createPlanIfMissing(date, ['water', 'a', 'b']);

  test(
    'missing, unplanned and invalid actions have no reward side effects',
    () async {
      await plan('2026-11-27');
      await plan('2026-02-30');
      for (final (date, key) in [
        ('2026-11-28', 'water'),
        ('2026-11-27', 'unknown'),
        ('2026-11-27', 'Water'),
        ('2026-11-27', 'water '),
        ('2026-02-30', 'water'),
        ('bad-date', 'water'),
      ]) {
        final result = await service.completeTask(date, key);
        expect(result.xpGained, 0);
        expect(result.leveledUp, isFalse);
        expect(result.unlocked, isEmpty);
      }
      expect(
        await db.gamificationDao.creditTaskOnce('2026-11-27', 'water'),
        isFalse,
      );
      expect(await db.gamificationDao.totalXp(), 0);
      expect(await db.gamificationDao.getStreak('daily'), isNull);
      expect(await db.gamificationDao.unlockedKeys(), isEmpty);
      expect(
        (await db.select(db.dailyTasks).get()).any((t) => t.done),
        isFalse,
      );
    },
  );

  test('concurrent completions award one event and one level-up', () async {
    const day = '2026-11-27';
    await db.dailyTasksDao.createPlanIfMissing(day, [
      'a',
      'b',
      'c',
      'd',
      'water',
    ]);
    for (final key in ['a', 'b', 'c', 'd']) {
      await service.completeTask(day, key);
    }
    final results = await Future.wait([
      for (var i = 0; i < 12; i++)
        GamificationService(db).completeTask(day, 'water'),
    ]);
    expect(results.where((r) => r.xpGained == 10), hasLength(1));
    expect(results.where((r) => r.leveledUp), hasLength(1));
    expect(results.expand((r) => r.unlocked), ['perfect_day']);
    expect(
      results.every((r) => r.totalXp == 50 && r.streak.current == 1),
      isTrue,
    );
    expect(await db.gamificationDao.watchTaskCredits().first, (
      xp: 50,
      days: 1,
    ));
  });

  test('Today and Routine share one action even if they race', () async {
    const day = '2026-11-27';
    const key = 'skin_morning';
    await db.dailyTasksDao.createPlanIfMissing(day, [key]);
    await Future.wait<void>([
      RoutineStore(db).complete(RoutineTime.morning, day),
      service.completeTask(day, key),
    ]);
    await service.uncompleteTask(day, key);
    expect((await service.completeTask(day, key)).xpGained, 0);
    expect(await db.gamificationDao.totalXp(), 10);
    expect((await db.select(db.xpEvents).get()).single.sourceId, '$day:$key');
  });

  test('a failed award rolls back the task and a retry can earn it', () async {
    const day = '2026-11-27';
    await plan(day);
    await db.customStatement('''
      CREATE TRIGGER fail_streak BEFORE INSERT ON streaks
      BEGIN SELECT RAISE(ABORT, 'synthetic failure'); END
    ''');
    await expectLater(service.completeTask(day, 'water'), throwsA(anything));
    expect((await db.dailyTasksDao.tasksFor(day)).first.done, isFalse);
    expect(await db.gamificationDao.totalXp(), 0);
    expect(await db.gamificationDao.unlockedKeys(), isEmpty);
    await db.customStatement('DROP TRIGGER fail_streak');
    expect((await service.completeTask(day, 'water')).xpGained, 10);
  });

  test('a replay preserves the saved completion timestamp', () async {
    const day = '2026-11-27';
    await plan(day);
    await service.completeTask(day, 'water');
    await db.customStatement(
      'UPDATE daily_tasks SET done_at = 42 WHERE done = 1',
    );
    final original = (await db.dailyTasksDao.tasksFor(day)).first.doneAt;
    final replay = await service.completeTask(day, 'water');
    expect((await db.dailyTasksDao.tasksFor(day)).first.doneAt, original);
    expect(replay.xpGained, 0);
    expect(replay.unlocked, isEmpty);
  });

  test('first task: +10 XP, streak 1, first_step unlocked', () async {
    await plan('2026-11-27');
    final r = await service.completeTask('2026-11-27', 'water');

    expect(r.xpGained, 10);
    expect(r.totalXp, 10);
    expect(r.streak.current, 1);
    expect(r.unlocked, contains('first_step'));
    expect(await db.gamificationDao.totalXp(), 10);
  });

  test('done -> undone -> done gives XP only once', () async {
    await plan('2026-11-27');
    await service.completeTask('2026-11-27', 'water');
    await service.uncompleteTask('2026-11-27', 'water');
    final r = await service.completeTask('2026-11-27', 'water');

    expect(r.xpGained, 0);
    expect(r.totalXp, 10);
    expect(r.unlocked, isEmpty);
    final tasks = await db.dailyTasksDao.tasksFor('2026-11-27');
    expect(tasks.firstWhere((t) => t.taskKey == 'water').done, isTrue);
  });

  test('completing every task of a day unlocks perfect_day', () async {
    await plan('2026-11-27');
    await service.completeTask('2026-11-27', 'water');
    await service.completeTask('2026-11-27', 'a');
    final r = await service.completeTask('2026-11-27', 'b');

    expect(r.unlocked, contains('perfect_day'));
    expect(r.totalXp, 30);
  });

  test('streak grows on consecutive days and resets after a gap', () async {
    for (final d in ['2026-11-27', '2026-11-28', '2026-11-30']) {
      await plan(d);
    }
    await service.completeTask('2026-11-27', 'water');
    var r = await service.completeTask('2026-11-28', 'water');
    expect(r.streak.current, 2);

    r = await service.completeTask('2026-11-30', 'water');
    expect(r.streak.current, 1);
    expect(r.streak.best, 2);

    final row = await db.gamificationDao.getStreak('daily');
    expect(row!.currentCount, 1);
    expect(row.bestCount, 2);
    expect(row.lastActiveDate, '2026-11-30');
  });

  test('reaching 50 XP levels up to level 2', () async {
    GamificationResult? last;
    for (var day = 1; day <= 5; day++) {
      final date = '2026-12-0$day';
      await plan(date);
      last = await service.completeTask(date, 'water');
      expect(last.leveledUp, day == 5);
    }
    expect(last!.totalXp, 50);
    expect(last.level, 2);
  });
}
