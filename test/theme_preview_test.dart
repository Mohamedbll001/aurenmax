import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aurenmax/features/theme_preview/presentation/theme_preview_screen.dart';

void main() {
  testWidgets('Theme Preview screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: ThemePreviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify the title is present
    expect(find.text('Theme Preview'), findsOneWidget);

    // Verify some key sections are present to ensure the body rendered
    expect(find.text('Typography'), findsOneWidget);
    expect(find.text('Colors'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Components'), 300);
    expect(find.text('Components'), findsOneWidget);
  });
}
