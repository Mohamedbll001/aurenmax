import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('onboarding welcome shows benefits and step progress', (
    tester,
  ) async {
    await pumpAurenMax(tester);
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Private by design'), findsOneWidget);
    expect(find.text('Simple daily habits'), findsOneWidget);
    expect(find.text('See your progress'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeApp(tester);
  });
}
