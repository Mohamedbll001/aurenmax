import 'package:aurenmax/app/navigation_bar.dart';
import 'package:aurenmax/features/today/application/today_providers.dart';
import 'package:aurenmax/features/today/domain/plan_generator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  final total = buildPlan(
    goals: defaultGoals,
    date: DateTime(2026, 11, 27),
  ).length;

  test('parseGoals is safe', () {
    expect(parseGoals(null), isEmpty);
    expect(parseGoals('not json'), isEmpty);
    expect(parseGoals('{"a":1}'), isEmpty);
    expect(parseGoals('["skin","sleep"]'), ['skin', 'sleep']);
  });

  testWidgets('today plan is created and shown', (tester) async {
    final db = await pumpAurenMax(tester, onboarded: true);

    expect(find.text('0 of $total done'), findsOneWidget);
    expect(find.text('Drink water through the day'), findsOneWidget);

    final rows = await tester.runAsync(
      () => db.dailyTasksDao.tasksFor('2026-11-27'),
    );
    expect(rows, hasLength(total));

    await disposeApp(tester);
  });

  testWidgets('Today keeps the greeting and navigation inside system insets', (
    tester,
  ) async {
    await pumpAurenMax(tester, onboarded: true);
    tester.view.physicalSize = const Size(360, 740);
    const insets = FakeViewPadding(top: 30, bottom: 26);
    tester.view.padding = insets;
    tester.view.viewPadding = insets;
    await settle(tester);

    final greeting = find.text('Good morning');
    final toolbar = tester.getRect(find.byType(AppBar));
    expect(
      tester.getTopLeft(greeting).dy - toolbar.bottom,
      greaterThanOrEqualTo(20),
    );

    final nav = find.byType(AppNavigationBar);
    final tabs = find.descendant(of: nav, matching: find.byType(InkWell));
    expect(tabs, findsNWidgets(5));
    final targets = tabs.evaluate().map(
      (element) => tester.getRect(find.byWidget(element.widget)),
    );
    for (final target in targets) {
      expect(target.height, greaterThanOrEqualTo(48));
      expect(target.bottom, lessThanOrEqualTo(740 - 26));
    }

    Finder selected(String name) => find.descendant(
      of: nav,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.selected == true &&
            widget.properties.label == name,
      ),
    );

    expect(selected('Today'), findsOneWidget);
    await tester.tap(find.descendant(of: nav, matching: find.text('Coach')));
    await settle(tester);
    expect(selected('Coach'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    await settle(tester);
    expect(nav, findsNothing);
    expect(
      tester.getBottomLeft(find.byKey(const ValueKey('coach-input'))).dy,
      lessThanOrEqualTo(740 - 270),
    );
    tester.view.resetViewInsets();
    await settle(tester);
    expect(selected('Coach'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  testWidgets('tapping a task and Mark done updates the ring and the DB', (
    tester,
  ) async {
    final db = await pumpAurenMax(tester, onboarded: true);

    await tester.tap(find.text('Drink water through the day'));
    await tester.pumpAndSettle();
    expect(find.text('Mark done'), findsOneWidget);

    await tester.tap(find.text('Mark done'));
    await settle(tester);

    expect(find.text('1 of $total done'), findsOneWidget);
    final rows = await tester.runAsync(
      () => db.dailyTasksDao.tasksFor('2026-11-27'),
    );
    expect(rows!.firstWhere((t) => t.taskKey == 'water').done, isTrue);

    await disposeApp(tester);
  });
}
