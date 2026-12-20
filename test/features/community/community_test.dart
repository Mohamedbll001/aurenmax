import 'package:aurenmax/app/app.dart';
import 'package:aurenmax/app/navigation_bar.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/community/application/community_providers.dart';
import 'package:aurenmax/features/gamification/application/gamification_service.dart';
import 'package:aurenmax/features/gamification/application/habit_journey_provider.dart';
import 'package:aurenmax/features/localization/domain/language_choice.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_done_provider.dart';
import 'package:aurenmax/features/today/application/today_providers.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

Future<void> _creditDay(AppDatabase db, String date) async {
  await db.dailyTasksDao.createPlanIfMissing(date, ['water', 'skin_morning']);
  await GamificationService(db).completeTask(date, 'water');
}

void main() {
  test(
    'local weeks follow credited plan dates across Monday and New Year',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      for (final day in [
        '2026-12-27',
        '2026-12-28',
        '2027-01-03',
        '2027-01-04',
      ]) {
        await _creditDay(db, day);
      }
      final service = GamificationService(db);
      await service.uncompleteTask('2026-12-28', 'water');
      // Historical non-task, orphan, malformed and wrong-amount events only
      // affect total XP. All four identifiers fall inside the week by prefix.
      await db.customStatement("""
      INSERT INTO xp_events (source_type, source_id, xp) VALUES
        ('bonus', '2026-12-28:water', 10),
        ('task', '2026-12-28:missing', 10),
        ('task', '2026-12-29:', 10),
        ('task', '2026-12-28:skin_morning', 50)
    """);
      var today = DateTime(2027, 1, 3, 23, 59);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          clockProvider.overrideWithValue(() => today),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(weeklyXpProvider, (_, _) {});
      addTearDown(subscription.close);

      expect(await db.gamificationDao.totalXp(), 120);
      expect(await container.read(weeklyXpProvider.future), 20);
      final rank = await container.read(rankProgressProvider.future);
      expect((rank.xp, rank.creditedDays), (40, 4));
      final journey = await container.read(habitJourneyProvider.future);
      expect(journey.weekDays, 1);

      today = DateTime(2027, 1, 4);
      container.invalidate(todayKeyProvider);
      expect(await container.read(weeklyXpProvider.future), 10);
    },
  );

  testWidgets('community shows real local XP and honest previews only', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    await tester.runAsync(() async {
      await db.profileDao.saveProfile(
        const UserProfilesCompanion(
          birthYear: Value(1995),
          onboardingDone: Value(true),
        ),
      );
      for (final day in ['2026-11-22', '2026-11-23', '2026-11-27']) {
        await _creditDay(db, day);
      }
      await db.customStatement("""
        INSERT INTO xp_events (source_type, source_id, xp)
        VALUES ('bonus', '2026-11-24:extra', 50)
      """);
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 27)),
        ],
        child: const AurenMaxApp(),
      ),
    );
    await settle(tester);

    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.tap(find.text('Community & challenges'));
    await settle(tester);

    final l10n = AppLocalizations.of(
      tester.element(find.text('Community').first),
    );
    expect(find.text(l10n.communityTitle), findsOneWidget);
    expect(find.text(l10n.communityIntro), findsOneWidget);
    expect(find.text(l10n.weeklyChallengesTitle), findsOneWidget);
    expect(find.text(l10n.dailyHabitChallenge), findsOneWidget);
    expect(find.text(l10n.weeklyHabitChallenge), findsOneWidget);
    expect(find.text(l10n.seasonHabitChallenge), findsOneWidget);

    final global = find.byKey(const ValueKey('leaderboard-global'));
    await tester.scrollUntilVisible(
      global,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text(l10n.leaderboardGlobalTitle), findsOneWidget);
    expect(find.text(l10n.leaderboardYourTotalXp), findsOneWidget);
    expect(
      find.descendant(of: global, matching: find.text('80')),
      findsOneWidget,
    );
    expect(find.text(l10n.leaderboardUnavailable), findsWidgets);
    expect(find.text(l10n.communityNotConnected), findsWidgets);

    final weekly = find.byKey(const ValueKey('leaderboard-weekly'));
    await tester.scrollUntilVisible(
      weekly,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text(l10n.leaderboardWeeklyTitle), findsOneWidget);
    expect(find.text(l10n.leaderboardYourWeekXp), findsOneWidget);
    expect(
      find.descendant(of: weekly, matching: find.text('20')),
      findsOneWidget,
    );
    expect(find.text(l10n.leaderboardWeeklyHint), findsOneWidget);

    final preview = find.byKey(const ValueKey('public-profile-preview'));
    await tester.scrollUntilVisible(
      preview,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text(l10n.publicProfilePreviewTitle), findsOneWidget);
    expect(find.text(l10n.publicProfilePreviewNote), findsOneWidget);
    expect(find.text(l10n.publicProfileNameFallback), findsOneWidget);

    final appearance = find.byKey(const ValueKey('appearance-rank-concept'));
    await tester.scrollUntilVisible(
      appearance,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text(l10n.appearanceRankTitle), findsOneWidget);
    expect(find.text(l10n.appearanceRankConcept), findsOneWidget);
    expect(find.text(l10n.communityUnavailable), findsWidgets);
    expect(find.text(l10n.appearanceRankNote), findsOneWidget);
    expect(find.textContaining('attractiveness'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeApp(tester);
  });

  testWidgets('Profile and Community hold 320px RTL at 160% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    await tester.runAsync(() async {
      await db.profileDao.saveProfile(
        const UserProfilesCompanion(
          birthYear: Value(1995),
          onboardingDone: Value(true),
          displayName: Value('Nour'),
        ),
      );
      await db.settingsDao.setValue(languageSettingKey, 'ar');
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 27)),
        ],
        child: const AurenMaxApp(),
      ),
    );
    await settle(tester);

    final l10n = lookupAppLocalizations(const Locale('ar'));
    await tester.tap(find.text(l10n.tabProfile));
    await settle(tester);
    expect(
      Directionality.of(tester.element(find.text(l10n.tabProfile).first)),
      TextDirection.rtl,
    );

    final privacy = find.byKey(const ValueKey('profile-privacy-card'));
    await tester.scrollUntilVisible(
      privacy,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(privacy, findsOneWidget);
    expect(tester.takeException(), isNull);

    final communityEntry = find.text(l10n.communityEntry);
    await tester.scrollUntilVisible(
      communityEntry,
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(communityEntry);
    await settle(tester);

    expect(find.text(l10n.communityTitle), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(l10n.appearanceRankTitle),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text(l10n.appearanceRankTitle), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeApp(tester);
  });

  testWidgets('coach is reachable from Home without a fifth tab', (
    tester,
  ) async {
    await pumpAurenMax(tester, onboarded: true);
    final nav = find.byType(AppNavigationBar);
    expect(
      find.descendant(of: nav, matching: find.byType(InkWell)),
      findsNWidgets(4),
    );
    expect(
      find.descendant(of: nav, matching: find.text('Coach')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('open-coach')));
    await settle(tester);
    expect(find.byKey(const ValueKey('coach-input')), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await disposeApp(tester);
  });
}
