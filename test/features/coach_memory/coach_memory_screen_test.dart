import 'package:aurenmax/features/coach_memory/presentation/coach_memory_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('Me opens an editor and memories require opt-in before use', (
    tester,
  ) async {
    final db = await pumpAurenMax(tester, onboarded: true);
    await tester.tap(find.text('Me'));
    await settle(tester);
    final entry = find.text('Coach memory');
    await tester.scrollUntilVisible(entry, 250);
    await tester.tap(entry);
    await settle(tester);
    expect(find.byType(CoachMemoryScreen), findsOneWidget);

    await tester.tap(find.text('Add memory'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Walk after lunch');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Walk after lunch'), findsOneWidget);
    expect(
      await tester.runAsync(db.coachMemoriesDao.enabledForContext),
      isEmpty,
    );

    await tester.tap(find.byType(SwitchListTile));
    await settle(tester);
    expect(
      await tester.runAsync(db.coachMemoriesDao.enabledForContext),
      hasLength(1),
    );

    await tester.tap(find.text('Delete all memories'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
    expect(find.text('No memories yet.'), findsOneWidget);
    expect(
      await tester.runAsync(db.coachMemoriesDao.enabledForContext),
      isEmpty,
    );
    await disposeApp(tester);
  });
}
