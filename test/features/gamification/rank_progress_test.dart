import 'dart:async';

import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/gamification/application/gamification_service.dart';
import 'package:aurenmax/features/gamification/application/habit_journey_provider.dart';
import 'package:aurenmax/features/gamification/domain/habit_journey.dart';
import 'package:aurenmax/features/today/application/today_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RankProgress progress(int xp, int days) =>
      RankProgress.fromCredits(xp: xp, days: days);

  test('seven named ranks with inclusive XP and distinct-day requirements', () {
    const thresholds = [
      (HabitRank.bronze, 0, 0),
      (HabitRank.silver, 50, 3),
      (HabitRank.gold, 150, 5),
      (HabitRank.platinum, 300, 8),
      (HabitRank.diamond, 500, 12),
      (HabitRank.master, 750, 18),
      (HabitRank.legend, 1050, 24),
    ];
    expect(HabitRank.values, thresholds.map((t) => t.$1));
    for (final (rank, xp, days) in thresholds) {
      final at = progress(xp, days);
      expect(at.rank, rank);
      expect(at.fraction, rank == HabitRank.legend ? 1 : 0);
      if (rank == HabitRank.bronze) continue;
      final previous = HabitRank.values[rank.index - 1];
      final shortXp = progress(xp - 1, 100);
      final shortDays = progress(10000, days - 1);
      for (final below in [shortXp, shortDays]) {
        expect(below.rank, previous);
        expect(below.next, rank);
        expect(below.fraction, inExclusiveRange(0, 1));
      }
      expect((shortXp.xpRemaining, shortXp.daysRemaining), (1, 0));
      expect((shortDays.xpRemaining, shortDays.daysRemaining), (0, 1));
    }
  });

  test('progress uses the limiting requirement and saturates at Legend', () {
    final empty = progress(-5, -2);
    expect((empty.xp, empty.creditedDays, empty.fraction), (0, 0, 0.0));
    expect(
      (empty.next, empty.xpRemaining, empty.daysRemaining),
      (HabitRank.silver, 50, 3),
    );
    expect(progress(90, 4).fraction, closeTo(0.4, 0.001));
    expect(progress(140, 4).fraction, 0.5);
    final max = progress(99999, 400);
    expect(max.rank.name, 'legend');
    expect(max.next, isNull);
    expect((max.xpRemaining, max.daysRemaining, max.fraction), (0, 0, 1.0));
  });

  test('rank never falls as either input grows', () {
    for (var xp = 0; xp <= 1100; xp += 10) {
      for (var days = 0; days <= 25; days++) {
        final current = progress(xp, days);
        expect(current.fraction, inInclusiveRange(0, 1));
        expect(
          progress(xp + 10, days).rank.index,
          greaterThanOrEqualTo(current.rank.index),
        );
        expect(
          progress(xp, days + 1).rank.index,
          greaterThanOrEqualTo(current.rank.index),
        );
      }
    }
  });

  test(
    'journey reacts to lifetime rank outside the rolling window and after undo',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final service = GamificationService(db);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          todayKeyProvider.overrideWithValue('2026-12-18'),
        ],
      );
      addTearDown(container.dispose);
      final promoted = Completer<HabitJourney>();
      final subscription = container.listen(habitJourneyProvider, (_, value) {
        final journey = value.valueOrNull;
        if (journey?.rank == HabitRank.silver && !promoted.isCompleted) {
          promoted.complete(journey);
        }
      });
      addTearDown(subscription.close);
      expect(
        (await container.read(habitJourneyProvider.future)).rank,
        HabitRank.bronze,
      );
      for (final day in ['2026-10-01', '2026-10-02', '2026-10-03']) {
        await db.dailyTasksDao.createPlanIfMissing(day, [
          'water',
          'skin_morning',
        ]);
        await service.completeTask(day, 'water');
        if (day != '2026-10-03') {
          await service.completeTask(day, 'skin_morning');
        }
      }
      final journey = await promoted.future.timeout(const Duration(seconds: 5));
      expect((journey.score, journey.weekDays, journey.seasonDays), (0, 0, 0));
      await service.uncompleteTask('2026-10-03', 'water');
      container.invalidate(rankProgressProvider);
      final rank = await container.read(rankProgressProvider.future);
      expect(
        (rank.rank, rank.xp, rank.creditedDays),
        (HabitRank.silver, 50, 3),
      );
    },
  );
}
