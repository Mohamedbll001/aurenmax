import 'package:aurenmax/app/theme/app_theme.dart';
import 'package:aurenmax/features/progress/application/progress_routes.dart';
import 'package:aurenmax/features/scan/domain/face_geometry.dart';
import 'package:aurenmax/features/scan/presentation/appearance_cards.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets(
    'legacy measurements are visible and missing width stays unknown',
    (tester) async {
      await tester.pumpWidget(_report(FaceShape.oblong));
      expect(find.text('Oblong'), findsOneWidget);
      expect(find.textContaining('Pose, expression'), findsOneWidget);
      expect(find.text('Face height ÷ width'), findsNothing);
      for (final label in [
        '3 of 4 measures',
        '1.54×',
        '40%',
        '4%',
        'Not saved',
        'Fuller sides',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      await _tap(tester, 'View details');
      expect(find.text('Face height ÷ width'), findsOneWidget);
      expect(find.text('Width difference across the midline'), findsOneWidget);
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.appearanceLegacyGeometry), findsOneWidget);
      expect(find.text(l10n.appearanceEyeSpacing), findsOneWidget);
      expect(find.text(l10n.appearanceEyeCenters), findsNothing);
      expect(find.text('Brow line to nose base'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('available vertical landmarks show two descriptive spans', (
    tester,
  ) async {
    await tester.pumpWidget(
      _report(FaceShape.oval, lowerWidth: .75, vertical: .4),
    );
    for (final label in [
      '4 of 4 measures',
      'Face ratio',
      'Eye spacing',
      'Side difference',
      'Lower width',
      '75%',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Brow line to nose base'), findsNothing);
    await _tap(tester, 'View details');
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('Brow line to nose base'), findsOneWidget);
    expect(find.text('Nose base to chin'), findsOneWidget);
    expect(find.textContaining('The hairline is outside'), findsOneWidget);
    expect(find.textContaining('Landmarks available'), findsOneWidget);
  });

  testWidgets('vertical labels remain complementary at a rounding boundary', (
    tester,
  ) async {
    await tester.pumpWidget(
      _report(FaceShape.square, lowerWidth: .9, vertical: .375),
    );
    await _tap(tester, 'View details');
    expect(find.text('38%'), findsOneWidget);
    expect(find.text('62%'), findsOneWidget);
  });

  testWidgets(
    'missing vertical landmarks are explained without placeholder values',
    (tester) async {
      await tester.pumpWidget(_report(FaceShape.uncertain, lowerWidth: .75));
      await _tap(tester, 'View details');
      expect(
        find.text('Lower contour width as a share of midface width'),
        findsOneWidget,
      );
      expect(find.text('Brow line to nose base'), findsNothing);
      expect(
        find.textContaining('vertical spans could not be measured'),
        findsOneWidget,
      );
    },
  );

  testWidgets('style and grooming preferences update exactly three actions', (
    tester,
  ) async {
    final l = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(_report(FaceShape.oblong, lowerWidth: .79));
    expect(find.text(l.appearanceHairWidth), findsOneWidget);
    expect(find.text(l.appearanceBeardWidth), findsOneWidget);
    expect(find.text(l.appearanceGlassesWidth), findsOneWidget);
    await _tap(tester, l.appearanceHair);
    await _tap(tester, l.appearanceTaper);
    await _tap(tester, l.appearanceBeard);
    await _tap(tester, l.appearanceRounded);
    await _tap(tester, l.appearanceGlasses);
    await _tap(tester, l.appearanceNoFrames);
    await _tap(tester, l.appearanceSalon);
    expect(find.text(l.appearanceSalonTaper), findsOneWidget);
    expect(find.text(l.appearanceBeardSoft), findsOneWidget);
    expect(find.text(l.appearancePlanAdvice), findsOneWidget);
    expect(find.text(l.appearanceGlassesWidth), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('style-step-'),
      ),
      findsNWidgets(3),
    );
    expect(find.text('79%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skipping beard care offers the existing skincare route', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => _body(_geometry(FaceShape.uncertain)),
        ),
        GoRoute(
          path: skinRoutinePath,
          builder: (_, _) => const Scaffold(body: Text('Routine destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.darkTheme,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await _tap(tester, 'Beard');
    await _tap(tester, 'No beard');
    expect(find.textContaining('you already tolerate'), findsOneWidget);
    final openRoutine = find.text('Open skincare routine');
    await tester.ensureVisible(openRoutine);
    await tester.pumpAndSettle();
    await tester.tap(openRoutine);
    await tester.pumpAndSettle();
    expect(find.text('Routine destination'), findsOneWidget);
  });

  testWidgets('an uncertain report remains useful at narrow RTL widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _report(FaceShape.uncertain, locale: const Locale('ar')),
    );
    expect(find.text('لا يوجد تطابق واضح'), findsOneWidget);
    final shape = find.text('لا يوجد تطابق واضح');
    expect(Directionality.of(tester.element(shape)), TextDirection.rtl);
    await tester.scrollUntilVisible(find.text('خطواتك الثلاث التالية'), 250);
    expect(find.text('خطواتك الثلاث التالية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'v2 report and style picker fit at 320 in $locale with 200% text',
      (tester) async {
        tester.view.physicalSize = const Size(320, 680);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final l10n = lookupAppLocalizations(locale);

        await tester.pumpWidget(
          _report(
            FaceShape.oblong,
            locale: locale,
            lowerWidth: .75,
            vertical: .4,
          ),
        );
        await tester.ensureVisible(find.text(l10n.appearanceGeometry));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.appearanceGeometry));
        await tester.pumpAndSettle();
        expect(find.text(l10n.appearanceHeightRatio), findsOneWidget);
        expect(find.text(l10n.appearanceEyeCenters), findsOneWidget);
        expect(find.text(l10n.appearanceCoverageFull), findsOneWidget);
        expect(find.text(l10n.appearanceBrowNoseSpan), findsOneWidget);
        await _tap(tester, l10n.appearanceGlasses);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await _tap(tester, l10n.appearanceRoundFrames);
        await _tap(tester, l10n.appearanceSalon);
        expect(find.text(l10n.appearanceGlassesSoft), findsOneWidget);
        await tester.ensureVisible(find.text(l10n.appearancePlan));
        expect(find.text(l10n.appearancePlan), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

FaceGeometry _geometry(
  FaceShape shape, {
  double? lowerWidth,
  double? vertical,
}) => FaceGeometry(
  lengthToWidth: 1.54,
  eyeSpacing: .4,
  sideDifference: .04,
  shape: shape,
  lowerContourWidth: lowerWidth,
  browToNoseShare: vertical,
);

Widget _report(
  FaceShape shape, {
  Locale locale = const Locale('en'),
  double? lowerWidth,
  double? vertical,
}) {
  return MaterialApp(
    theme: AppTheme.darkTheme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: _body(_geometry(shape, lowerWidth: lowerWidth, vertical: vertical)),
  );
}

Widget _body(FaceGeometry geometry) => Scaffold(
  body: ListView(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    children: [AppearanceCards(geometry)],
  ),
);
