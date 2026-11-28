import 'dart:math' as math;

const String dailyStreakKind = 'daily';

class StreakState {
  final int current;
  final int best;

  /// Local date as yyyy-MM-dd, or null if there was never any activity.
  final String? lastActiveDate;

  const StreakState({this.current = 0, this.best = 0, this.lastActiveDate});
}

DateTime _parse(String key) {
  final p = key.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// Whole days from [from] to [to] (both yyyy-MM-dd). Uses UTC dates, so
/// daylight saving time never changes the result.
int daysBetween(String from, String to) =>
    _parse(to).difference(_parse(from)).inDays;

/// Registers activity on [today]:
/// - same day (or the clock went back): nothing changes
/// - the next day: current + 1
/// - a missed day or more: current restarts at 1 (best is kept)
StreakState applyActivity(StreakState state, String today) {
  final last = state.lastActiveDate;
  if (last == null) {
    return StreakState(
      current: 1,
      best: math.max(state.best, 1),
      lastActiveDate: today,
    );
  }
  final gap = daysBetween(last, today);
  if (gap <= 0) return state;
  final current = gap == 1 ? state.current + 1 : 1;
  return StreakState(
    current: current,
    best: math.max(state.best, current),
    lastActiveDate: today,
  );
}

/// Streak to SHOW today. If the last active day is older than yesterday the
/// streak is already broken, even if nothing was written yet.
int displayStreak(StreakState state, String today) {
  final last = state.lastActiveDate;
  if (last == null) return 0;
  return daysBetween(last, today) <= 1 ? state.current : 0;
}
