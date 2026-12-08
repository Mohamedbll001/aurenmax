import 'package:aurenmax/features/scan/domain/face_geometry.dart';
import 'package:aurenmax/features/scan/presentation/appearance_cards.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'geometry is optional to view and the report adapts suggestions',
    (tester) async {
      await tester.pumpWidget(_report(FaceShape.oblong));
      expect(find.text('Oblong'), findsOneWidget);
      expect(find.textContaining('Pose, expression'), findsOneWidget);
      expect(find.text('Face height ÷ width'), findsNothing);
      await tester.tap(find.text('Proportions and symmetry'));
      await tester.pumpAndSettle();
      expect(find.text('Face height ÷ width'), findsOneWidget);
      expect(find.text('Width difference across the midline'), findsOneWidget);
      expect(find.textContaining('volume at the sides'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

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
    await tester.scrollUntilVisible(find.text('خطوتك القادمة'), 250);
    expect(find.text('خطوتك القادمة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the report holds at 320 RTL with 160% text', (tester) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final l10n = lookupAppLocalizations(const Locale('ar'));

    await tester.pumpWidget(
      _report(FaceShape.oblong, locale: const Locale('ar')),
    );
    await tester.ensureVisible(find.text(l10n.appearanceGeometry));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.appearanceGeometry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.appearanceHeightRatio), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.appearancePlan), 250);
    expect(find.text(l10n.appearancePlan), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _report(FaceShape shape, {Locale locale = const Locale('en')}) {
  final geometry = FaceGeometry(
    lengthToWidth: 1.54,
    eyeSpacing: .4,
    sideDifference: .04,
    shape: shape,
  );
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: ListView(children: [AppearanceCards(geometry)])),
  );
}
