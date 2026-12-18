import '../../../core/date_key.dart';
import 'rank_progress.dart';

export 'rank_progress.dart';

class LocalSeason {
  const LocalSeason(this.startsOn, this.endsOn, {this.targetDays = 12});

  factory LocalSeason.forDate(DateTime day) => LocalSeason(
    DateTime(day.year, day.month),
    DateTime(day.year, day.month + 1, 0),
  );

  final DateTime startsOn;
  final DateTime endsOn;
  final int targetDays;
}

class HabitJourney {
  const HabitJourney({
    required this.score,
    required this.rank,
    required this.todayCompleted,
    required this.weekDays,
    required this.seasonDays,
    required this.season,
  });

  final int score;
  final HabitRank rank;
  final bool todayCompleted;
  final int weekDays;
  final int seasonDays;
  final LocalSeason season;

  static const weekTarget = 3;
}

HabitJourney buildHabitJourney(
  Iterable<({String day, bool done})> entries, {
  required DateTime today,
  required String? firstPlan,
  required HabitRank rank,
}) {
  final todayKey = dateKey(today);
  final season = LocalSeason.forDate(today);
  final days = <String, ({int planned, int done})>{};
  for (final entry in entries) {
    if (entry.day.compareTo(todayKey) > 0) continue;
    final tally = days[entry.day] ?? (planned: 0, done: 0);
    days[entry.day] = (
      planned: tally.planned + 1,
      done: tally.done + (entry.done ? 1 : 0),
    );
  }
  var elapsed = 0;
  var fraction = 0.0;
  var week = 0;
  var month = 0;
  for (var offset = 0; offset < 31; offset++) {
    final day = DateTime(today.year, today.month, today.day - offset);
    final key = dateKey(day);
    final tally = days[key];
    final done = tally?.done ?? 0;
    if (done > 0 && offset < today.weekday) week++;
    if (done > 0 && day.month == today.month) month++;
    if (offset >= 28 || firstPlan == null || key.compareTo(firstPlan) < 0) {
      continue;
    }
    elapsed++;
    if (tally != null) fraction += done / tally.planned;
  }
  final score = elapsed == 0 ? 0 : (100 * fraction / elapsed).round();
  return HabitJourney(
    score: score,
    rank: rank,
    todayCompleted: (days[todayKey]?.done ?? 0) > 0,
    weekDays: week,
    seasonDays: month,
    season: season,
  );
}
