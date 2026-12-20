import 'dart:io';
import 'dart:ui' as ui;

import 'package:aurenmax/app/router.dart';
import 'package:aurenmax/app/theme/app_theme.dart';
import 'package:aurenmax/app/ui/rank_badge.dart';
import 'package:aurenmax/core/database/app_database.dart';
import 'package:aurenmax/core/database/database_providers.dart';
import 'package:aurenmax/core/date_key.dart';
import 'package:aurenmax/features/gamification/application/gamification_service.dart';
import 'package:aurenmax/features/gamification/application/habit_journey_provider.dart';
import 'package:aurenmax/features/gamification/domain/habit_journey.dart';
import 'package:aurenmax/features/localization/application/language_providers.dart';
import 'package:aurenmax/features/localization/application/locale_resolution.dart';
import 'package:aurenmax/features/localization/domain/language_choice.dart';
import 'package:aurenmax/features/me/presentation/rank_progression_card.dart';
import 'package:aurenmax/features/onboarding/application/onboarding_done_provider.dart';
import 'package:aurenmax/features/today/domain/plan_generator.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _outDir = 'docs/screenshots/sprint-12';
final _clock = DateTime(2026, 12, 18, 10);

Future<void> _loadFonts() async {
  Future<ByteData> bytes(String path) async {
    final data = await File(path).readAsBytes();
    return data.buffer.asByteData(data.offsetInBytes, data.lengthInBytes);
  }

  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      if (File(path).existsSync()) loader.addFont(bytes(path));
    }
    await loader.load();
  }

  await load('PlusJakartaSans', [
    'assets/fonts/PlusJakartaSans-Regular.ttf',
    'assets/fonts/PlusJakartaSans-Medium.ttf',
    'assets/fonts/PlusJakartaSans-SemiBold.ttf',
    'assets/fonts/PlusJakartaSans-Bold.ttf',
  ]);
  await load('SpaceGrotesk', [
    'assets/fonts/SpaceGrotesk-Medium.ttf',
    'assets/fonts/SpaceGrotesk-SemiBold.ttf',
    'assets/fonts/SpaceGrotesk-Bold.ttf',
  ]);
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
  await load('NotoArabic', [
    '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
  ]);
}

const _arabicFallback = ['NotoArabic'];

/// Standalone screenshot root mirroring the production app theme and router
/// while providing an Arabic system-font fallback for host-rendered captures.
class _ScreenshotApp extends ConsumerWidget {
  const _ScreenshotApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(onboardingDoneProvider);
    final language = ref.watch(languageChoiceProvider);
    final locale = ref.watch(appLocaleProvider);
    final baseTheme = AppTheme.darkTheme;
    final theme = baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(fontFamilyFallback: _arabicFallback),
      primaryTextTheme: baseTheme.primaryTextTheme.apply(
        fontFamilyFallback: _arabicFallback,
      ),
      appBarTheme: baseTheme.appBarTheme.copyWith(
        titleTextStyle: baseTheme.appBarTheme.titleTextStyle?.copyWith(
          fontFamilyFallback: _arabicFallback,
        ),
      ),
      navigationBarTheme: baseTheme.navigationBarTheme.copyWith(
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final style = baseTheme.navigationBarTheme.labelTextStyle?.resolve(
            states,
          );
          return style?.copyWith(fontFamilyFallback: _arabicFallback);
        }),
      ),
      textButtonTheme: TextButtonThemeData(
        style: baseTheme.textButtonTheme.style?.copyWith(
          textStyle: WidgetStateProperty.resolveWith((states) {
            return baseTheme.textButtonTheme.style?.textStyle
                ?.resolve(states)
                ?.copyWith(fontFamilyFallback: _arabicFallback);
          }),
        ),
      ),
      chipTheme: baseTheme.chipTheme.copyWith(
        labelStyle: baseTheme.chipTheme.labelStyle?.copyWith(
          fontFamilyFallback: _arabicFallback,
        ),
        secondaryLabelStyle: baseTheme.chipTheme.secondaryLabelStyle?.copyWith(
          fontFamilyFallback: _arabicFallback,
        ),
      ),
    );

    if (!done.hasValue || language.isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveAppLocale,
        home: const Scaffold(body: SizedBox.shrink()),
      );
    }

    return MaterialApp.router(
      title: 'AurenMax',
      debugShowCheckedModeBanner: false,
      theme: theme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
      routerConfig: ref.read(routerProvider),
      builder: (context, child) => DefaultTextStyle.merge(
        style: const TextStyle(fontFamilyFallback: _arabicFallback),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$_outDir/$name');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

Future<AppDatabase> _seed({
  required bool onboarded,
  String? language,
  String name = 'Nour',
  bool legend = false,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  if (!onboarded) return db;
  await db.profileDao.saveProfile(
    UserProfilesCompanion(
      birthYear: const Value(1995),
      onboardingDone: const Value(true),
      displayName: Value(name),
      goalsJson: const Value('["skin","fitness","sleep"]'),
    ),
  );
  if (language != null) {
    await db.settingsDao.setValue(languageSettingKey, language);
  }
  await db.settingsDao.setValue('profile_avatar', 'crown');
  await db.settingsDao.setValue('profile_banner', 'aurora');

  final service = GamificationService(db);
  // Both fixtures use real four-task plans and the production transaction.
  // Platinum has eight full days and two tasks today. Legend has 26 full
  // days, a two-week break, then one task today. Its score drops independently.
  for (var offset = legend ? 40 : 11; offset >= 0; offset--) {
    final date = DateTime(_clock.year, _clock.month, _clock.day - offset);
    final key = dateKey(date);
    final plan = buildPlan(goals: const [], date: date);
    await db.dailyTasksDao.createPlanIfMissing(
      key,
      plan.map((task) => task.key).toList(),
    );
    if (legend ? (offset > 0 && offset <= 14) : offset > 8) continue;
    final tasks = await db.dailyTasksDao.tasksFor(key);
    final toComplete = offset == 0 ? tasks.take(legend ? 1 : 2) : tasks;
    for (final task in toComplete) {
      await service.completeTask(key, task.taskKey);
    }
  }
  return db;
}

Future<GlobalKey> _pumpSeeded(
  WidgetTester tester,
  AppDatabase db, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          clockProvider.overrideWithValue(() => _clock),
        ],
        child: const _ScreenshotApp(),
      ),
    ),
  );
  await _settle(tester);
  return key;
}

Future<void> _showLegendMedal(WidgetTester tester) async {
  final row = find.descendant(
    of: find.byType(RankProgressionCard),
    matching: find.byType(Scrollable),
  );
  final position = tester.state<ScrollableState>(row).position;
  position.jumpTo(position.maxScrollExtent);
  await _settle(tester);
  expect(
    find.byKey(const ValueKey('rank-tier-legend')).hitTestable(),
    findsOneWidget,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('capture onboarding welcome', (tester) async {
    final db = await _seed(onboarded: false);
    addTearDown(() => tester.runAsync(db.close));
    final key = await _pumpSeeded(tester, db);
    await _capture(tester, key, '01-onboarding-welcome.png');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('capture English profile, community and premium screens', (
    tester,
  ) async {
    final db = await _seed(onboarded: true);
    addTearDown(() => tester.runAsync(db.close));
    final key = await _pumpSeeded(tester, db);

    await _capture(tester, key, '02-home-today.png');

    await tester.tap(find.text('Profile'));
    await _settle(tester);
    await _capture(tester, key, '03-profile-overview.png');

    await tester.tap(find.byKey(const ValueKey('profile-edit')));
    await tester.pumpAndSettle();
    await _capture(tester, key, '04-profile-edit-sheet.png');
    await tester.tapAt(const Offset(12, 12));
    await _settle(tester);

    final scrollable = find.byType(Scrollable).first;
    final rank = find.byType(RankProgressionCard);
    await tester.scrollUntilVisible(rank, 220, scrollable: scrollable);
    await _settle(tester);
    expect(find.text('Task XP 340 · Credited days 9'), findsOneWidget);
    expect(find.text('XP left 160 · Days left 3'), findsOneWidget);
    await _capture(tester, key, '05-profile-rank-progression.png');
    await _showLegendMedal(tester);
    await _capture(tester, key, '05b-profile-rank-legend.png');

    final allBadges = find.byKey(const ValueKey('achievements-see-all'));
    await tester.scrollUntilVisible(allBadges, 220, scrollable: scrollable);
    await _settle(tester);
    await _capture(tester, key, '06-profile-achievements.png');

    final membership = find.text('AurenMax Premium');
    await tester.scrollUntilVisible(membership, 220, scrollable: scrollable);
    await _settle(tester);
    await _capture(tester, key, '07-profile-membership.png');

    final privacy = find.byKey(const ValueKey('profile-privacy-card'));
    await tester.scrollUntilVisible(privacy, 220, scrollable: scrollable);
    await _settle(tester);
    await _capture(tester, key, '08-profile-settings-privacy.png');

    final premiumCard = find.text('AurenMax Premium');
    await tester.scrollUntilVisible(premiumCard, -220, scrollable: scrollable);
    await tester.pumpAndSettle();
    await tester.tap(premiumCard);
    await _settle(tester);
    await _capture(tester, key, '09-premium-preview.png');
    await tester.tap(find.byType(BackButton));
    await _settle(tester);

    final entry = find.text('Community & challenges');
    await tester.scrollUntilVisible(entry, -220, scrollable: scrollable);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await _settle(tester);
    await _capture(tester, key, '10-community-challenges.png');

    final communityScroll = find.byType(Scrollable).first;
    final global = find.byKey(const ValueKey('leaderboard-global'));
    await tester.scrollUntilVisible(global, 220, scrollable: communityScroll);
    await _settle(tester);
    final weekly = find.byKey(const ValueKey('leaderboard-weekly'));
    expect(
      find.descendant(of: weekly, matching: find.text('180')),
      findsOneWidget,
    );
    await _capture(tester, key, '11-community-leaderboards.png');
    await tester.scrollUntilVisible(weekly, 180, scrollable: communityScroll);
    await _settle(tester);
    await _capture(tester, key, '11b-community-weekly.png');

    final preview = find.byKey(const ValueKey('public-profile-preview'));
    await tester.scrollUntilVisible(preview, 220, scrollable: communityScroll);
    await _settle(tester);
    await _capture(tester, key, '12-community-public-preview.png');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('capture Arabic RTL profile and community screens', (
    tester,
  ) async {
    final db = await _seed(onboarded: true, language: 'ar', name: 'نور');
    addTearDown(() => tester.runAsync(db.close));
    final key = await _pumpSeeded(tester, db);
    final l10n = lookupAppLocalizations(const Locale('ar'));

    await tester.tap(find.text(l10n.tabProfile));
    await _settle(tester);
    await _capture(tester, key, '13-profile-ar-rtl.png');

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byType(RankProgressionCard),
      220,
      scrollable: scrollable,
    );
    await _settle(tester);
    await _capture(tester, key, '13b-profile-rank-ar-rtl.png');
    final entry = find.text(l10n.communityEntry);
    await tester.scrollUntilVisible(entry, -220, scrollable: scrollable);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await _settle(tester);
    await _capture(tester, key, '14-community-ar-rtl.png');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'capture earned Legend across Profile, Community, Progress and sharing',
    (tester) async {
      final db = await _seed(onboarded: true, legend: true);
      addTearDown(() => tester.runAsync(db.close));
      final key = await _pumpSeeded(tester, db);
      await tester.tap(find.text('Profile'));
      await _settle(tester);
      final scroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.byType(RankProgressionCard),
        220,
        scrollable: scroll,
      );
      await _showLegendMedal(tester);
      expect(find.text('Top rank reached.'), findsOneWidget);
      expect(find.text('Task XP 1050 · Credited days 27'), findsOneWidget);
      await _capture(tester, key, '15-legend-profile.png');

      final entry = find.text('Community & challenges');
      await tester.scrollUntilVisible(entry, -220, scrollable: scroll);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await _settle(tester);
      final preview = find.byKey(const ValueKey('public-profile-preview'));
      await tester.scrollUntilVisible(preview, 220, scrollable: scroll);
      await _settle(tester);
      expect(
        find.descendant(of: preview, matching: find.text('Legend')),
        findsOneWidget,
      );
      await _capture(tester, key, '16-legend-community.png');
      await tester.tap(find.byType(BackButton));
      await _settle(tester);

      await tester.tap(find.text('Progress'));
      await _settle(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.text('Auren Score')),
      );
      final journey = container.read(habitJourneyProvider).requireValue;
      expect((journey.rank, journey.score), (HabitRank.legend, 47));
      expect(
        tester.widget<RankBadge>(find.byType(RankBadge)).tier,
        RankBadgeTier.legend,
      );
      await _capture(tester, key, '17-legend-progress.png');

      final share = find.text('Share progress card');
      await tester.scrollUntilVisible(share, 220, scrollable: scroll);
      await tester.pumpAndSettle();
      await tester.tap(share);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text('Legend')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('Nour')),
        findsNothing,
      );
      await _capture(tester, key, '18-legend-share-preview.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
