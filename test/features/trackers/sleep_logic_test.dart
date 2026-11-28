import 'package:aurenmax/features/trackers/domain/sleep_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bedtime after midnight and wake in the morning', () {
    final r = sleepFromClockTimes(
      wakeDate: DateTime(2026, 11, 28),
      bedHour: 23,
      bedMinute: 30,
      wakeHour: 7,
      wakeMinute: 0,
    );
    expect(r.bedtime, DateTime(2026, 11, 27, 23, 30));
    expect(r.wake, DateTime(2026, 11, 28, 7, 0));
    expect(sleepMinutes(r.bedtime, r.wake), 7 * 60 + 30);
  });

  test('bedtime after midnight stays on the wake day', () {
    final r = sleepFromClockTimes(
      wakeDate: DateTime(2026, 11, 28),
      bedHour: 1,
      bedMinute: 0,
      wakeHour: 8,
      wakeMinute: 30,
    );
    expect(r.bedtime, DateTime(2026, 11, 28, 1, 0));
    expect(sleepMinutes(r.bedtime, r.wake), 7 * 60 + 30);
  });

  test('crossing the new year', () {
    final r = sleepFromClockTimes(
      wakeDate: DateTime(2027, 1, 1),
      bedHour: 23,
      bedMinute: 0,
      wakeHour: 6,
      wakeMinute: 0,
    );
    expect(r.bedtime, DateTime(2026, 12, 31, 23, 0));
    expect(sleepMinutes(r.bedtime, r.wake), 7 * 60);
  });

  test('same clock time means a full day back and is rejected', () {
    final r = sleepFromClockTimes(
      wakeDate: DateTime(2026, 11, 28),
      bedHour: 7,
      bedMinute: 0,
      wakeHour: 7,
      wakeMinute: 0,
    );
    expect(isValidSleep(r.bedtime, r.wake), isFalse);
  });

  test('validation limits', () {
    final wake = DateTime(2026, 11, 28, 7);
    expect(
      isValidSleep(wake.subtract(const Duration(minutes: 59)), wake),
      false,
    );
    expect(isValidSleep(wake.subtract(const Duration(hours: 1)), wake), true);
    expect(isValidSleep(wake.subtract(const Duration(hours: 16)), wake), true);
    expect(
      isValidSleep(wake.subtract(const Duration(hours: 16, minutes: 1)), wake),
      false,
    );
    expect(isValidSleep(wake.add(const Duration(hours: 1)), wake), false);
  });

  test('weekly minutes keep missing days at 0', () {
    final days = ['2026-11-26', '2026-11-27', '2026-11-28'];
    final r = sleepMinutesByDay([
      (date: '2026-11-28', minutes: 450),
      (date: '2026-10-01', minutes: 300),
    ], days);
    expect(r, {'2026-11-26': 0, '2026-11-27': 0, '2026-11-28': 450});
  });

  test('formatDuration', () {
    expect(formatDuration(450), '7h 30m');
    expect(formatDuration(420), '7h');
    expect(formatDuration(45), '0h 45m');
  });
}
