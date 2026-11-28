import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('Today water card adds a glass', (tester) async {
    final db = await pumpAurenMax(tester, onboarded: true);
    expect(find.text('0 / 2000 ml'), findsOneWidget);

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, '+ 250 ml'),
    );
    button.onPressed!();
    await settle(tester);

    expect(find.text('250 / 2000 ml'), findsOneWidget);
    final logs = await tester.runAsync(
      () => db.trackersDao.waterBetween(
        DateTime(2026, 11, 27),
        DateTime(2026, 11, 28),
      ),
    );
    expect(logs, hasLength(1));

    await disposeApp(tester);
  });
}
