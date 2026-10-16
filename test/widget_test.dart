import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aurenmax/app/app.dart';

void main() {
  testWidgets('Home screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AurenMaxApp()));
    await tester.pumpAndSettle();

    // The word "Today" appears in both the AppBar and the BottomNavigationBar.
    // We expect at least one.
    expect(find.text('Today'), findsWidgets);

    // Specifically check for the placeholder text to ensure the screen body rendered.
    expect(find.text('Today Screen Placeholder'), findsOneWidget);
  });
}
