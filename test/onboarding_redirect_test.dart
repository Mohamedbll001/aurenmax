import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('new user is sent to onboarding', (tester) async {
    await pumpAurenMax(tester);

    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Drink water through the day'), findsNothing);

    await disposeApp(tester);
  });

  testWidgets('onboarded user goes straight to Today', (tester) async {
    await pumpAurenMax(tester, onboarded: true);

    expect(find.text('Drink water through the day'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);

    await disposeApp(tester);
  });
}
