import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('Home screen smoke test', (WidgetTester tester) async {
    await pumpAurenMax(tester, onboarded: true);

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Drink water through the day'), findsOneWidget);

    await disposeApp(tester);
  });
}
