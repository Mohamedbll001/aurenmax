import 'package:aurenmax/features/gamification/domain/competition_week.dart';
import 'package:aurenmax/features/gamification/domain/leaderboard_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final monday = DateTime.utc(2026, 12, 28);
  final next = DateTime.utc(2027, 1, 4);
  final week = CompetitionWeek.containing(DateTime.utc(2027, 1, 1));

  test('the UTC week spans the year boundary and excludes the next Monday', () {
    expect(week.id, '2026-12-28');
    expect(week.startUtc, monday);
    expect(week.endExclusiveUtc, next);
    expect(
      week.contains(monday.subtract(const Duration(microseconds: 1))),
      isFalse,
    );
    expect(week.contains(monday), isTrue);
    expect(
      week.contains(next.subtract(const Duration(microseconds: 1))),
      isTrue,
    );
    expect(week.contains(next), isFalse);
    expect(CompetitionWeek.containing(next).id, '2027-01-04');
  });

  test('weekly board uses the server instant, global has no reset', () {
    LeaderboardPage page(BoardScope scope) => LeaderboardPage(
      scope: scope,
      asOf: DateTime.parse('2027-01-04T00:10:00+01:00'),
      entries: [],
    );
    expect(page(BoardScope.weekly).week!.id, '2026-12-28');
    expect(page(BoardScope.global).week, isNull);
  });

  test('only distinct accepted UTC days count, regardless of order', () {
    final events = [
      next,
      monday,
      DateTime.parse('2026-12-29T00:30:00+01:00'),
      monday,
      DateTime.utc(2026, 12, 30),
      monday.subtract(const Duration(seconds: 1)),
    ];
    final initial = WeeklyChallengeProgress.fromAcceptedEvents(week, events);
    expect(initial.activeDays, 2);
    expect(initial.complete, isFalse);
    events.add(DateTime.utc(2027, 1, 3));
    final complete = WeeklyChallengeProgress.fromAcceptedEvents(
      week,
      events.reversed,
    );
    expect(complete.activeDays, 3);
    expect(complete.complete, isTrue);
    expect(
      () => WeeklyChallengeProgress(week: week, activeDays: 8),
      throwsRangeError,
    );
  });
}
