import 'package:aurenmax/app/theme/app_theme.dart';
import 'package:aurenmax/app/ui/profile_art.dart';
import 'package:aurenmax/app/ui/rank_badge.dart';
import 'package:aurenmax/features/gamification/application/habit_journey_provider.dart';
import 'package:aurenmax/features/gamification/domain/habit_journey.dart';
import 'package:aurenmax/features/me/presentation/rank_progression_card.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/shared/profile/profile_identity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('profile shows ranks, badges, membership and persists edits', (
    tester,
  ) async {
    final db = await pumpAurenMax(tester, onboarded: true);

    await tester.tap(find.text('Profile'));
    await settle(tester);

    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Current rank'), findsOneWidget);
    expect(find.text('Rank progression'), findsOneWidget);
    expect(find.text('Elite'), findsNothing);
    for (final label in [
      'Bronze',
      'Silver',
      'Gold',
      'Platinum',
      'Diamond',
      'Master',
      'Legend',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    for (final tier in RankBadgeTier.values) {
      expect(
        find.byKey(ValueKey('rank-tier-${tier.name}')),
        findsOneWidget,
        reason: tier.name,
      );
    }
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('AurenMax Premium'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('profile-name')), 'Nova');
    await tester.tap(find.byKey(const ValueKey('banner-ember')));
    await tester.tap(find.byKey(const ValueKey('avatar-flame')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-save')));
    await settle(tester);

    expect(find.text('Nova'), findsOneWidget);
    expect(
      await tester.runAsync(() => db.settingsDao.getValue('profile_banner')),
      'ember',
    );
    expect(
      await tester.runAsync(() => db.settingsDao.getValue('profile_avatar')),
      'flame',
    );
    expect(
      (await tester.runAsync(db.profileDao.getProfile))?.displayName,
      'Nova',
    );
    final banner = tester.widget<ProfileBannerSurface>(
      find.byType(ProfileBannerSurface),
    );
    expect(banner.banner, ProfileBanner.ember);
    final avatar = tester.widget<ProfileAvatarArt>(
      find.byType(ProfileAvatarArt).first,
    );
    expect(avatar.avatar, ProfileAvatar.flame);

    await disposeApp(tester);
  });

  testWidgets('profile links to Community, Premium and privacy settings', (
    tester,
  ) async {
    await pumpAurenMax(tester, onboarded: true);
    await tester.tap(find.text('Profile'));
    await settle(tester);

    await tester.tap(find.text('Community & challenges'));
    await settle(tester);
    expect(find.text('Community'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await settle(tester);

    await tester.tap(find.text('AurenMax Premium'));
    await settle(tester);
    expect(find.text('Your current plan'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    final privacy = find.byKey(const ValueKey('profile-privacy-card'));
    await tester.scrollUntilVisible(
      privacy,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(privacy, findsOneWidget);
    expect(find.text('Privacy and data'), findsWidgets);
    expect(find.textContaining('encrypted on this phone'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeApp(tester);
  });

  test('domain elite rank is presented as Legend only', () {
    expect(HabitRank.values.map(rankTierFor).toList(), RankBadgeTier.values);
    expect(rankTierFor(HabitRank.elite), RankBadgeTier.legend);
    final en = lookupAppLocalizations(const Locale('en'));
    final fr = lookupAppLocalizations(const Locale('fr'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(rankTierLabel(en, RankBadgeTier.legend), 'Legend');
    expect(rankTierLabel(fr, RankBadgeTier.legend), 'Légende');
    expect(rankTierLabel(ar, RankBadgeTier.legend), 'الأسطورة');
  });

  testWidgets('all seven original rank badges paint without errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              for (final tier in RankBadgeTier.values)
                RankBadge(tier: tier, size: 64, glow: true, label: tier.name),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RankBadge), findsNWidgets(7));
    expect(
      find.descendant(
        of: find.byType(RankBadge),
        matching: find.byType(CustomPaint),
      ),
      findsNWidgets(7),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('rank tier animations stop when motion is reduced', (
    tester,
  ) async {
    final journey = HabitJourney(
      score: 72,
      rank: HabitRank.gold,
      todayCompleted: true,
      weekDays: 2,
      seasonDays: 5,
      season: LocalSeason(DateTime(2026, 12), DateTime(2026, 12, 31)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitJourneyProvider.overrideWith((ref) => Stream.value(journey)),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: SingleChildScrollView(child: RankProgressionCard()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final animated = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect(animated, isNotEmpty);
    for (final container in animated) {
      expect(container.duration, Duration.zero);
    }
    expect(tester.takeException(), isNull);
  });
}
