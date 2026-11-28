import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const _water = 'Drink water through the day';

/// The task row (not the title inside the bottom sheet).
Finder _row() =>
    find.descendant(of: find.byType(ListView), matching: find.text(_water));

Future<void> _markDone(WidgetTester tester) async {
  await tester.tap(_row());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Mark done'));
  await settle(tester);
}

Future<void> _markNotDone(WidgetTester tester) async {
  await tester.tap(_row());
  await tester.pumpAndSettle();
  // Pointer taps do not reach this button in the test environment, so call
  // its handler directly (the app logic is what we test here).
  final button = tester.widget<ElevatedButton>(
    find.widgetWithText(ElevatedButton, 'Mark as not done'),
  );
  button.onPressed!();
  await settle(tester);
  await settle(tester);
}

void main() {
  testWidgets('starts with 0 XP and no streak', (tester) async {
    await pumpAurenMax(tester, onboarded: true);

    expect(find.text('0 day streak'), findsOneWidget);
    expect(find.text('XP 0 / 50 · Level 1'), findsOneWidget);

    await disposeApp(tester);
  });

  testWidgets('Mark done gives 10 XP and a streak of 1', (tester) async {
    final db = await pumpAurenMax(tester, onboarded: true);
    await _markDone(tester);

    expect(find.text('1 day streak'), findsOneWidget);
    expect(find.text('XP 10 / 50 · Level 1'), findsOneWidget);
    expect(await tester.runAsync(db.gamificationDao.totalXp), 10);

    await disposeApp(tester);
  });

  testWidgets('undo and redo does not give XP twice', (tester) async {
    final db = await pumpAurenMax(tester, onboarded: true);
    await _markDone(tester);
    await _markNotDone(tester);
    await _markDone(tester);

    expect(await tester.runAsync(db.gamificationDao.totalXp), 10);

    await disposeApp(tester);
  });

  testWidgets('achievements sheet lists unlocked ones', (tester) async {
    await pumpAurenMax(tester, onboarded: true);
    await _markDone(tester);

    await tester.tap(find.text('1 day streak'));
    await tester.pumpAndSettle();

    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('First step'), findsOneWidget);

    await disposeApp(tester);
  });
}
