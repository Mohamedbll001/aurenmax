import '../../../core/date_key.dart';

enum ReportPeriod { week, month }

class HabitReport {
  const HabitReport({
    required this.completed,
    required this.planned,
    required this.activeDays,
  });

  final int completed;
  final int planned;
  final int activeDays;
}

HabitReport summarizeHabits(
  Iterable<({String day, bool done})> entries,
  DateTime today,
  ReportPeriod period,
) {
  final days = period == ReportPeriod.week ? 7 : 30;
  final start = dateKey(
    DateTime(today.year, today.month, today.day - days + 1),
  );
  final end = dateKey(today);
  var planned = 0;
  var completed = 0;
  final activeDays = <String>{};
  for (final entry in entries) {
    if (entry.day.compareTo(start) < 0 || entry.day.compareTo(end) > 0) {
      continue;
    }
    planned++;
    if (entry.done) {
      completed++;
      activeDays.add(entry.day);
    }
  }
  return HabitReport(
    completed: completed,
    planned: planned,
    activeDays: activeDays.length,
  );
}
