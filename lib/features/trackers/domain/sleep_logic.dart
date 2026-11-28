import '../../../core/date_key.dart';

const int minSleepMinutes = 60;
const int maxSleepMinutes = 16 * 60;

/// Minutes between going to bed and waking up (can be negative if wrong).
int sleepMinutes(DateTime bedtime, DateTime wakeTime) =>
    wakeTime.difference(bedtime).inMinutes;

bool isValidSleep(DateTime bedtime, DateTime wakeTime) {
  final m = sleepMinutes(bedtime, wakeTime);
  return m >= minSleepMinutes && m <= maxSleepMinutes;
}

/// Builds bedtime/wake from two clock times picked by the user.
/// Wake is on [wakeDate]. If bedtime clock is later than the wake clock, the
/// user went to bed the evening before (e.g. 23:30 -> 07:00).
({DateTime bedtime, DateTime wake}) sleepFromClockTimes({
  required DateTime wakeDate,
  required int bedHour,
  required int bedMinute,
  required int wakeHour,
  required int wakeMinute,
}) {
  final wake = DateTime(
    wakeDate.year,
    wakeDate.month,
    wakeDate.day,
    wakeHour,
    wakeMinute,
  );
  var bed = DateTime(
    wakeDate.year,
    wakeDate.month,
    wakeDate.day,
    bedHour,
    bedMinute,
  );
  if (!bed.isBefore(wake)) {
    bed = DateTime(
      wakeDate.year,
      wakeDate.month,
      wakeDate.day - 1,
      bedHour,
      bedMinute,
    );
  }
  return (bedtime: bed, wake: wake);
}

/// Sleep minutes per day for [days]; days without a log are 0.
Map<String, int> sleepMinutesByDay(
  Iterable<({String date, int minutes})> logs,
  List<String> days,
) {
  final result = {for (final d in days) d: 0};
  for (final l in logs) {
    if (result.containsKey(l.date)) result[l.date] = l.minutes;
  }
  return result;
}

/// "7h 30m" style label.
String formatDuration(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

/// Convenience for the UI: the wake date key of [wake].
String wakeDateKey(DateTime wake) => dateKey(wake);
