import 'package:aurenmax/app/navigation_bar.dart';
import 'package:aurenmax/app/theme/app_colors.dart';
import 'package:aurenmax/app/theme/app_theme.dart';
import 'package:aurenmax/app/ui/app_components.dart';
import 'package:aurenmax/app/ui/rank_badge.dart';
import 'package:aurenmax/features/commercial/presentation/premium_preview_screen.dart';
import 'package:aurenmax/features/gamification/application/gamification_providers.dart';
import 'package:aurenmax/features/gamification/application/habit_journey_provider.dart';
import 'package:aurenmax/features/gamification/domain/habit_journey.dart';
import 'package:aurenmax/features/gamification/presentation/habit_journey_card.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';
import 'package:aurenmax/features/scan/domain/face_geometry.dart';
import 'package:aurenmax/features/scan/presentation/appearance_cards.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('navigation keeps 48dp targets at 320px and 160% text', (
    tester,
  ) async {
    await pumpAurenMax(tester, onboarded: true);
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);

    final nav = find.byType(AppNavigationBar);
    final tabs = find.descendant(of: nav, matching: find.byType(InkWell));
    expect(tabs, findsNWidgets(4));
    for (final element in tabs.evaluate()) {
      final rect = tester.getRect(find.byWidget(element.widget));
      expect(rect.height, greaterThanOrEqualTo(48));
    }
    expect(tester.takeException(), isNull);

    await disposeApp(tester);
  });

  testWidgets('Auren score card is readable in Arabic RTL at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = lookupAppLocalizations(const Locale('ar'));
    final journey = HabitJourney(
      score: 72,
      rank: HabitRank.legend,
      todayCompleted: true,
      weekDays: 2,
      seasonDays: 5,
      season: LocalSeason(DateTime(2026, 12), DateTime(2026, 12, 31)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitJourneyProvider.overrideWith((ref) => Stream.value(journey)),
          unlockedAchievementsProvider.overrideWith(
            (ref) => Stream.value({'first_step'}),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(child: HabitJourneyCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.aurenScore), findsOneWidget);
    expect(find.text(l10n.aurenScoreHabitOnly), findsOneWidget);
    expect(find.text(l10n.dailyHabitChallenge), findsOneWidget);
    expect(find.text(l10n.challengeComplete), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(l10n.aurenScore))),
      TextDirection.rtl,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == l10n.aurenScore &&
            widget.properties.value == localizedNumber(l10n, 72),
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(find.text(l10n.shareHabitCard), 250);
    expect(find.text(l10n.achievements), findsOneWidget);
    expect(find.text(l10n.rankLegend), findsOneWidget);
    expect(
      tester.widget<RankBadge>(find.byType(RankBadge)).tier,
      RankBadgeTier.legend,
    );
    await tester.tap(find.text(l10n.shareHabitCard));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    for (final label in [
      l10n.rankLegend,
      l10n.lifetimeRank,
      l10n.aurenScoreHint,
    ]) {
      expect(
        find.descendant(of: sheet, matching: find.text(label)),
        findsOneWidget,
      );
    }
    final medal = find.descendant(of: sheet, matching: find.byType(RankBadge));
    expect(tester.widget<RankBadge>(medal).tier, RankBadgeTier.legend);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appearance report explains its limits in Arabic RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = lookupAppLocalizations(const Locale('ar'));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: AppearanceCards(
              FaceGeometry(
                lengthToWidth: 1.5,
                eyeSpacing: .44,
                sideDifference: .02,
                shape: FaceShape.oval,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.appearanceReportBasis), findsOneWidget);
    expect(find.text(l10n.appearanceSuggestionNote), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(l10n.appearanceReportBasis))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('premium preview offers one back action and no purchase', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PremiumPreviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.premiumCurrent), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(l10n.premiumPlannedUnavailable),
      250,
    );
    expect(find.text(l10n.premiumPlannedUnavailable), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.premiumBack), 250);
    expect(find.byType(FilledButton), findsOneWidget);

    final back = find.widgetWithText(FilledButton, l10n.premiumBack);
    expect(tester.getRect(back).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('progress bars stop animating when motion is reduced', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: AppProgressBar(value: .4, semanticsLabel: 'Progress'),
          ),
        ),
      ),
    );
    final builder = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(builder.duration, Duration.zero);
  });

  test('semantic tones keep at least 4.5 contrast on surfaces', () {
    for (final tone in [
      AppColors.textPrimary,
      AppColors.textSecondary,
      AppColors.textTertiary,
      AppColors.accentSoft,
      AppColors.accent,
      AppColors.premium,
      AppColors.success,
      AppColors.warning,
      AppColors.water,
      AppColors.error,
    ]) {
      expect(
        _contrast(tone, AppColors.surface),
        greaterThanOrEqualTo(4.5),
        reason: 'contrast on ${tone.toARGB32().toRadixString(16)}',
      );
    }
  });
}

double _contrast(Color foreground, Color background) {
  final luminances = [
    foreground.computeLuminance(),
    background.computeLuminance(),
  ]..sort();
  return (luminances.last + .05) / (luminances.first + .05);
}
