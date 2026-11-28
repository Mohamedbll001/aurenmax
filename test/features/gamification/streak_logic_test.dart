import 'package:aurenmax/features/gamification/domain/streak_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const empty = StreakState();

  test('first activity starts the streak at 1', () {
    final s = applyActivity(empty, '2026-11-27');
    expect(s.current, 1);
    expect(s.best, 1);
    expect(s.lastActiveDate, '2026-11-27');
  });

  test('same day twice changes nothing', () {
    final a = applyActivity(empty, '2026-11-27');
    final b = applyActivity(a, '2026-11-27');
    expect(b.current, 1);
    expect(b.lastActiveDate, '2026-11-27');
  });

  test('consecutive days increase the streak', () {
    var s = applyActivity(empty, '2026-11-27');
    s = applyActivity(s, '2026-11-28');
    s = applyActivity(s, '2026-11-29');
    expect(s.current, 3);
    expect(s.best, 3);
  });

  test('a missed day resets current but keeps best', () {
    var s = applyActivity(empty, '2026-11-27');
    s = applyActivity(s, '2026-11-28');
    s = applyActivity(s, '2026-11-30');
    expect(s.current, 1);
    expect(s.best, 2);
  });

  test('month and year boundaries', () {
    var s = applyActivity(empty, '2026-11-30');
    s = applyActivity(s, '2026-12-01');
    expect(s.current, 2);
    s = applyActivity(
      const StreakState(current: 5, best: 5, lastActiveDate: '2026-12-31'),
      '2027-01-01',
    );
    expect(s.current, 6);
  });

  test('daylight saving change does not break the streak', () {
    var s = applyActivity(empty, '2026-03-28');
    s = applyActivity(s, '2026-03-29');
    s = applyActivity(s, '2026-03-30');
    expect(s.current, 3);
    expect(daysBetween('2026-10-24', '2026-10-25'), 1);
  });

  test('clock going back changes nothing', () {
    const s = StreakState(current: 4, best: 4, lastActiveDate: '2026-11-27');
    expect(applyActivity(s, '2026-11-20'), same(s));
  });

  test('displayStreak shows 0 once the streak is broken', () {
    const s = StreakState(current: 4, best: 6, lastActiveDate: '2026-11-27');
    expect(displayStreak(s, '2026-11-27'), 4);
    expect(displayStreak(s, '2026-11-28'), 4); // still can be saved today
    expect(displayStreak(s, '2026-11-29'), 0);
    expect(displayStreak(empty, '2026-11-27'), 0);
  });
}
