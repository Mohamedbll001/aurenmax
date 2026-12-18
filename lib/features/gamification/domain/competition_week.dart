import '../../../core/date_key.dart';

/// Calendar contract for future server responses. Local challenges continue
/// to use device calendar dates in HabitJourney.
class CompetitionWeek {
  CompetitionWeek._(this.startUtc);

  factory CompetitionWeek.containing(DateTime serverInstant) {
    final utc = serverInstant.toUtc();
    return CompetitionWeek._(
      DateTime.utc(
        utc.year,
        utc.month,
        utc.day - utc.weekday + DateTime.monday,
      ),
    );
  }

  final DateTime startUtc;
  DateTime get endExclusiveUtc => startUtc.add(const Duration(days: 7));
  String get id => dateKey(startUtc);

  bool contains(DateTime instant) =>
      !instant.isBefore(startUtc) && instant.isBefore(endExclusiveUtc);
}

/// Only the aggregate is returned to the participant. The reference
/// calculation is for server contract tests with synthetic accepted events.
class WeeklyChallengeProgress {
  WeeklyChallengeProgress({required this.week, required this.activeDays}) {
    RangeError.checkValueInInterval(activeDays, 0, 7, 'activeDays');
  }

  factory WeeklyChallengeProgress.fromAcceptedEvents(
    CompetitionWeek week,
    Iterable<DateTime> acceptedAt,
  ) {
    final days = {
      for (final instant in acceptedAt)
        if (week.contains(instant)) dateKey(instant.toUtc()),
    };
    return WeeklyChallengeProgress(week: week, activeDays: days.length);
  }

  final CompetitionWeek week;
  final int activeDays;
  static const targetDays = 3;
  bool get complete => activeDays >= targetDays;
}
