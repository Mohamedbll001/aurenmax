import 'dart:async';

import 'plan_templates.dart';

const int minPlanSize = 3;
const int maxPlanSize = 5;

/// Used when the user picked no goals.
const List<String> defaultGoals = ['skin', 'fitness', 'sleep'];

abstract interface class PlanGenerator {
  Future<List<String>> generate({
    required List<String> goals,
    required DateTime date,
    required PlanCancellation cancellation,
    String? memoryContext,
  });
}

class PlanCancellation {
  final _signal = Completer<void>();

  bool get isCancelled => _signal.isCompleted;
  Future<void> get whenCancelled => _signal.future;

  void cancel() {
    if (!_signal.isCompleted) _signal.complete();
  }
}

List<String> effectivePlanGoals(List<String> goals) {
  final selected = planTemplatesByGoal.keys.where(goals.contains).toList();
  return selected.isEmpty ? defaultGoals : selected;
}

/// Day number inside the year (Jan 1 = 0). Uses UTC to ignore DST.
int dayOfYear(DateTime d) => DateTime.utc(
  d.year,
  d.month,
  d.day,
).difference(DateTime.utc(d.year, 1, 1)).inDays;

/// Rule-based daily plan (no AI). Deterministic: same goals + same date
/// always give the same plan, and the plan changes from day to day.
List<PlanTemplate> buildPlan({
  required List<String> goals,
  required DateTime date,
}) {
  final chosen = effectivePlanGoals(goals);

  final day = dayOfYear(date);
  final start = day % chosen.length;
  final order = [...chosen.sublist(start), ...chosen.sublist(0, start)];

  final plan = <PlanTemplate>[waterTemplate];

  // One task per goal (rotating which goals come first and which template).
  for (final g in order) {
    if (plan.length >= maxPlanSize) break;
    final list = planTemplatesByGoal[g]!;
    plan.add(list[day % list.length]);
  }

  // Few goals: add more tasks from the same goals so the plan has >= 3.
  for (var round = 1; plan.length < minPlanSize && round <= 3; round++) {
    for (final g in order) {
      if (plan.length >= minPlanSize) break;
      final list = planTemplatesByGoal[g]!;
      final candidate = list[(day + round) % list.length];
      if (plan.every((t) => t.key != candidate.key)) plan.add(candidate);
    }
  }
  return plan;
}
