import 'package:aurenmax/features/wellbeing/presentation/wellbeing_screen.dart';
import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('resources render offline with emergency and support guidance', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WellbeingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wellbeing support'), findsOneWidget);
    expect(find.text('If it is an emergency'), findsOneWidget);
    expect(find.text('Professional support'), findsOneWidget);
    expect(find.text('Food and body image'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('does not send this information anywhere'),
      200,
    );
    expect(
      find.textContaining('does not send this information anywhere'),
      findsOneWidget,
    );
  });

  testWidgets('Arabic resources keep right-to-left direction', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WellbeingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الدعم والرفاهية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('الدعم والرفاهية'))),
      TextDirection.rtl,
    );
  });
}
