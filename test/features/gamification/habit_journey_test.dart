import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/date_key.dart';
import 'package:aurenmax/features/gamification/domain/habit_journey.dart';
import 'package:aurenmax/features/me/application/profile_customization.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 6);

  test('a single day cannot earn a high rank and missed days lower score', () {
    final single = buildHabitJourney(
      [(day: '2026-12-06', done: true)],
      today: now,
      firstPlan: '2026-12-06',
      rank: RankProgress.fromCredits(xp: 10, days: 1).rank,
    );
    expect(single.score, 100);
    expect(single.rank, HabitRank.bronze);
    final missed = buildHabitJourney(
      [(day: '2026-12-06', done: true), (day: '2026-12-07', done: true)],
      today: now,
      firstPlan: '2026-12-03',
      rank: RankProgress.fromCredits(xp: 10, days: 1).rank,
    );
    expect(missed.score, 25);
    expect(missed.weekDays, 1);
    expect(missed.seasonDays, 1);
  });

  test('journey keeps lifetime rank and counts local challenge dates once', () {
    final entries = [
      for (var day = 0; day < 28; day++)
        for (var habit = 0; habit < 3; habit++)
          (
            day: dateKey(DateTime(now.year, now.month, now.day - day)),
            done: true,
          ),
    ];
    final journey = buildHabitJourney(
      entries,
      today: now,
      firstPlan: entries.last.day,
      rank: RankProgress.fromCredits(xp: 1050, days: 35).rank,
    );
    expect(journey.rank, HabitRank.legend);
    expect(journey.weekDays, 7);
    expect(journey.seasonDays, 6);
    expect(journey.season.targetDays, 12);
    expect(journey.season.startsOn, DateTime(2026, 12));
    expect(journey.season.endsOn, DateTime(2026, 12, 31));
    expect(journey.todayCompleted, isTrue);
  });

  test(
    'profile edits preserve onboarding data and store preset avatar locally',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.profileDao.saveProfile(
        const UserProfilesCompanion(
          birthYear: Value(1990),
          onboardingDone: Value(true),
        ),
      );
      await ProfileEditor(db).save('  Vera  ', ProfileAvatar.moon);
      final profile = (await db.profileDao.getProfile())!;
      expect(profile.displayName, 'Vera');
      expect(profile.onboardingDone, isTrue);
      expect(profile.birthYear, 1990);
      expect(await db.settingsDao.getValue('profile_avatar'), 'moon');
    },
  );
}
