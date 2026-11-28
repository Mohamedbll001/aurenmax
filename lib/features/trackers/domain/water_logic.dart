import '../../../core/date_key.dart';

const int glassMl = 250;
const int defaultWaterGoalMl = 2000;
const int minWaterGoalMl = 500;
const int maxWaterGoalMl = 5000;
const String waterGoalSettingKey = 'water_goal_ml';

int clampWaterGoal(int ml) => ml.clamp(minWaterGoalMl, maxWaterGoalMl);

/// Parses the stored goal; falls back to the default on null/garbage.
int parseWaterGoal(String? stored) {
  final v = int.tryParse(stored ?? '');
  return v == null ? defaultWaterGoalMl : clampWaterGoal(v);
}

/// Local midnight of [d].
DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

/// The last [n] local days ending at [today], oldest first, as yyyy-MM-dd.
/// Built from calendar dates (DateTime(y, m, d - i)), so DST never skips or
/// repeats a day.
List<String> lastNDays(DateTime today, int n) => [
  for (var i = n - 1; i >= 0; i--)
    dateKey(DateTime(today.year, today.month, today.day - i)),
];

/// Total ml per day for [days] (yyyy-MM-dd). Days without logs are 0.
Map<String, int> waterTotalsByDay(
  Iterable<({DateTime at, int ml})> logs,
  List<String> days,
) {
  final totals = {for (final d in days) d: 0};
  for (final l in logs) {
    final k = dateKey(l.at);
    if (totals.containsKey(k)) totals[k] = totals[k]! + l.ml;
  }
  return totals;
}

/// 0.0 to 1.0 (capped) progress toward the goal.
double waterProgress(int ml, int goalMl) =>
    goalMl <= 0 ? 0 : (ml / goalMl).clamp(0.0, 1.0);
