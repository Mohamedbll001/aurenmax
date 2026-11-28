import 'package:aurenmax/features/today/application/today_providers.dart';
import 'package:aurenmax/features/today/domain/plan_generator.dart';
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
