import 'package:aurenmax/app/app.dart';
import 'package:aurenmax/app/navigation_bar.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/features/community/application/community_providers.dart';
import 'package:aurenmax/features/localization/domain/language_choice.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_done_provider.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('weekly xp only counts task xp from the current local week', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.gamificationDao.addEvent('task', '2026-11-23:water', 10);
    await db.gamificationDao.addEvent('task', '2026-11-27:plan', 10);
    await db.gamificationDao.addEvent('task', '2026-11-22:sun', 10);
    await db.gamificationDao.addEvent('task', '2026-11-30:next', 10);
    await db.gamificationDao.addEvent('bonus', '2026-11-24:extra', 50);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 27, 23)),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(weeklyXpProvider, (_, _) {});
    addTearDown(subscription.close);

    expect(await container.read(weeklyXpProvider.future), 20);
  });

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
      await db.gamificationDao.addEvent('task', '2026-11-23:water', 10);
      await db.gamificationDao.addEvent('task', '2026-11-27:plan', 10);
      await db.gamificationDao.addEvent('task', '2026-11-22:old', 10);
      await db.gamificationDao.addEvent('bonus', '2026-11-24:extra', 50);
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
    expect(find.text('80'), findsOneWidget);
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
    expect(find.text('20'), findsOneWidget);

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
