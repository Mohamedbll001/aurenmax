import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aurenmax/features/theme_preview/presentation/theme_preview_screen.dart';

void main() {
  testWidgets('Theme Preview screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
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
    expect(find.text('Components'), findsOneWidget);
  });
}
