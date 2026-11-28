import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/gamification/application/gamification_service.dart';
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
