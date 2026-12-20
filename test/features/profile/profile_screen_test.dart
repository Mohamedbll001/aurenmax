import 'package:aurenmax/app/theme/app_theme.dart';
import 'package:aurenmax/app/ui/app_components.dart';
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

  test('rank artwork follows domain order and localizes Legend', () {
    expect(HabitRank.values.map(rankTierFor).toList(), RankBadgeTier.values);
    expect(rankTierFor(HabitRank.legend), RankBadgeTier.legend);
    final en = lookupAppLocalizations(const Locale('en'));
    final fr = lookupAppLocalizations(const Locale('fr'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    final es = lookupAppLocalizations(const Locale('es'));
    expect(rankTierLabel(en, RankBadgeTier.legend), 'Legend');
    expect(rankTierLabel(fr, RankBadgeTier.legend), 'Légende');
    expect(rankTierLabel(ar, RankBadgeTier.legend), 'الأسطورة');
    expect(rankTierLabel(es, RankBadgeTier.legend), 'Leyenda');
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

  Future<void> pumpRank(
    WidgetTester tester,
    Stream<RankProgress> Function() read,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [rankProgressProvider.overrideWith((ref) => read())],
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
  }

  testWidgets('rank shows the two lifetime gates and honors reduced motion', (
    tester,
  ) async {
    await pumpRank(
      tester,
      () => Stream.value(RankProgress.fromCredits(xp: 140, days: 4)),
    );
    expect(find.text('Auren Score'), findsNothing);
    expect(find.text('Task XP 140 · Credited days 4'), findsOneWidget);
    expect(find.text('Next: Gold'), findsOneWidget);
    expect(find.text('Requires 150 XP and 5 credited days'), findsOneWidget);
    expect(find.text('XP left 10 · Days left 1'), findsOneWidget);
    expect(
      tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value,
      .5,
    );

    final animated = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect(animated, isNotEmpty);
    for (final container in animated) {
      expect(container.duration, Duration.zero);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a met day requirement shows zero days left', (tester) async {
    await pumpRank(
      tester,
      () => Stream.value(RankProgress.fromCredits(xp: 40, days: 4)),
    );
    expect(find.text('XP left 10 · Days left 0'), findsOneWidget);
    expect(
      tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value,
      .8,
    );
  });

  testWidgets('a met XP requirement cannot bypass the day gate', (
    tester,
  ) async {
    await pumpRank(
      tester,
      () => Stream.value(RankProgress.fromCredits(xp: 50, days: 1)),
    );
    expect(find.text('Next: Silver'), findsOneWidget);
    expect(find.text('XP left 0 · Days left 2'), findsOneWidget);
    expect(
      tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value,
      closeTo(1 / 3, .001),
    );
  });

  testWidgets('failed rank read retries without displaying a reset', (
    tester,
  ) async {
    var reads = 0;
    await pumpRank(
      tester,
      () => ++reads == 1
          ? Stream.error(StateError('unavailable'))
          : Stream.value(RankProgress.fromCredits(xp: 1050, days: 24)),
    );
    expect(find.text('Bronze'), findsNothing);
    expect(find.text('Your rank could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Top rank reached.'), findsOneWidget);
    expect(find.textContaining('Next:'), findsNothing);
    expect(find.textContaining('XP left'), findsNothing);
    expect(tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value, 1);
    expect(
      tester.widget<RankBadge>(find.byType(RankBadge).first).tier,
      RankBadgeTier.legend,
    );
  });
}
