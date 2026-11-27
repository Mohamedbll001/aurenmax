import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('new user is sent to onboarding', (tester) async {
    await pumpAurenMax(tester);

    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Today Screen Placeholder'), findsNothing);
  });

  testWidgets('onboarded user goes straight to Today', (tester) async {
    await pumpAurenMax(tester, onboarded: true);

    expect(find.text('Today Screen Placeholder'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);
  });
}
