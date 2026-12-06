import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/features/progress/data/routine_store.dart';
import 'package:aurenmax/features/progress/domain/habit_report.dart';
import 'package:aurenmax/features/progress/domain/skincare_routine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'habit reports exclude future dates and separate the last week and month',
    () {
      final days = [
        (day: '2026-11-06', done: true),
        (day: '2026-11-08', done: true),
        (day: '2026-11-29', done: true),
        (day: '2026-12-01', done: true),
        (day: '2026-12-01', done: true),
        (day: '2026-12-06', done: false),
        (day: '2026-12-07', done: true),
      ];
      final today = DateTime(2026, 12, 6);
      final week = summarizeHabits(days, today, ReportPeriod.week);
      expect((week.planned, week.completed, week.activeDays), (3, 2, 1));
      final month = summarizeHabits(days, today, ReportPeriod.month);
      expect((month.planned, month.completed, month.activeDays), (5, 4, 3));
    },
  );

  test(
    'chosen routine steps persist and award only the existing task once',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = RoutineStore(db);
      const day = '2026-12-06';
      await db.dailyTasksDao.createPlanIfMissing(day, ['skin_morning']);
      await store.select(RoutineTime.morning, RoutineStep.sunscreen, false);
      final steps = await RoutineStore(db)
          .watchSteps(RoutineTime.morning)
          .first;
      expect(steps, [RoutineStep.cleanse, RoutineStep.moisturize]);

      await Future.wait([
        store.complete(RoutineTime.morning, day),
        store.complete(RoutineTime.morning, day),
      ]);
      expect(await db.gamificationDao.totalXp(), 10);
      expect(
        await store.watchCompletion(RoutineTime.morning, day).first,
        isTrue,
      );
      expect((await db.dailyTasksDao.tasksFor(day)).single.done, isTrue);
      await store.complete(RoutineTime.evening, day);
      expect(await db.gamificationDao.totalXp(), 10);
      expect(
        await store.watchCompletion(RoutineTime.evening, day).first,
        isTrue,
      );
    },
  );

  test('observations are local, date-bounded, and removable', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = RoutineStore(db);
    await store.recordObservation('2026-10-01', SkinObservation.uneven);
    await store.recordObservation('2026-12-01', SkinObservation.dry);
    await store.recordObservation('2026-12-06', SkinObservation.unsure);
    final recent = await store.watchRecent('2026-12-06').first;
    expect(recent.map((entry) => entry.note), [
      SkinObservation.unsure,
      SkinObservation.dry,
    ]);
    await store.recordObservation('2026-12-06', null);
    expect(await store.watchObservation('2026-12-06').first, isNull);
  });
}
