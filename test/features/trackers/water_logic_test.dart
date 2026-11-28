import 'package:aurenmax/features/trackers/domain/water_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('goal is clamped and parsed safely', () {
    expect(clampWaterGoal(100), minWaterGoalMl);
    expect(clampWaterGoal(99999), maxWaterGoalMl);
    expect(clampWaterGoal(2500), 2500);
    expect(parseWaterGoal(null), defaultWaterGoalMl);
    expect(parseWaterGoal('abc'), defaultWaterGoalMl);
    expect(parseWaterGoal('3000'), 3000);
    expect(parseWaterGoal('50'), minWaterGoalMl);
  });

  test('lastNDays returns 7 days, oldest first', () {
    expect(lastNDays(DateTime(2026, 11, 28), 7), [
      '2026-11-22',
      '2026-11-23',
      '2026-11-24',
      '2026-11-25',
      '2026-11-26',
      '2026-11-27',
      '2026-11-28',
    ]);
  });

  test('lastNDays crosses month and year boundaries', () {
    final days = lastNDays(DateTime(2027, 1, 2), 4);
    expect(days, ['2026-12-30', '2026-12-31', '2027-01-01', '2027-01-02']);
  });

  test('lastNDays is correct around a daylight saving change', () {
    final days = lastNDays(DateTime(2026, 3, 30), 3);
    expect(days, ['2026-03-28', '2026-03-29', '2026-03-30']);
  });

  test('totals sum per day and missing days are 0', () {
    final days = lastNDays(DateTime(2026, 11, 28), 3);
    final totals = waterTotalsByDay([
      (at: DateTime(2026, 11, 28, 8), ml: 250),
      (at: DateTime(2026, 11, 28, 20), ml: 500),
      (at: DateTime(2026, 11, 26, 12), ml: 250),
      (at: DateTime(2026, 11, 1, 12), ml: 999), // outside the window
    ], days);
    expect(totals, {'2026-11-26': 250, '2026-11-27': 0, '2026-11-28': 750});
  });

  test('progress is capped between 0 and 1', () {
    expect(waterProgress(0, 2000), 0);
    expect(waterProgress(1000, 2000), 0.5);
    expect(waterProgress(5000, 2000), 1);
    expect(waterProgress(100, 0), 0);
  });
}
