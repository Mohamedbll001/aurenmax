import 'package:aurenmax/core/date_key.dart';
import 'package:aurenmax/features/onboarding/domain/onboarding_constants.dart';
import 'package:aurenmax/features/today/domain/plan_generator.dart';
import 'package:aurenmax/features/today/domain/plan_templates.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> keys(List<String> goals, DateTime date) =>
    buildPlan(goals: goals, date: date).map((t) => t.key).toList();

void main() {
  final day = DateTime(2026, 11, 27);

  test('template goals match the onboarding goals', () {
    expect(planTemplatesByGoal.keys.toSet(), OnboardingGoals.all.toSet());
    for (final list in planTemplatesByGoal.values) {
      expect(list.length, greaterThanOrEqualTo(2));
    }
  });

  test('every goal combination gives 3-5 unique tasks with water', () {
    final all = OnboardingGoals.all;
    for (var mask = 0; mask < (1 << all.length); mask++) {
      final goals = [
        for (var i = 0; i < all.length; i++)
          if (mask & (1 << i) != 0) all[i],
      ];
      for (var d = 0; d < 30; d++) {
        final k = keys(goals, day.add(Duration(days: d)));
        expect(k.length, inInclusiveRange(minPlanSize, maxPlanSize));
        expect(k.toSet().length, k.length);
        expect(k, contains('water'));
      }
    }
  });

  test('same input gives the same plan', () {
    expect(keys(['skin', 'sleep'], day), keys(['skin', 'sleep'], day));
  });

  test('plan changes from one day to the next', () {
    final goals = ['skin', 'fitness', 'sleep'];
    expect(
      keys(goals, day),
      isNot(keys(goals, day.add(const Duration(days: 1)))),
    );
  });

  test('no goals uses the default goals', () {
    expect(keys([], day), keys(defaultGoals, day));
  });

  test('unknown goals are ignored', () {
    expect(keys(['nonsense'], day), keys([], day));
  });

  test('plan only contains tasks of the chosen goals (plus water)', () {
    final plan = buildPlan(goals: ['hair'], date: day);
    expect(plan.every((t) => t.goal == 'hair' || t.key == 'water'), isTrue);
  });

  test('dateKey is zero padded', () {
    expect(dateKey(DateTime(2026, 3, 5)), '2026-03-05');
    expect(dateKey(DateTime(2026, 11, 27)), '2026-11-27');
  });
}
