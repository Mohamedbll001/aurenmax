import 'package:aurenmax/features/reminders/data/local_time_zone.dart';
import 'package:aurenmax/features/reminders/domain/reminder_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(initializeReminderTimeZones);

  group('local timezone resolution', () {
    test('a known identifier is used as-is', () {
      final location = resolveLocalTimeZone(
        identifier: 'Africa/Casablanca',
        offset: const Duration(hours: 2),
      );
      expect(location.name, 'Africa/Casablanca');
    });

    test('an unknown identifier falls back to the device offset', () {
      final location = resolveLocalTimeZone(
        identifier: 'Not/AZone',
        offset: const Duration(hours: 2),
      );
      expect(
        tz.TZDateTime.now(location).timeZoneOffset,
        const Duration(hours: 2),
      );
    });

    test('negative whole-hour offsets use the inverse Etc name', () {
      final location = resolveLocalTimeZone(
        identifier: null,
        offset: const Duration(hours: -5),
      );
      expect(
        tz.TZDateTime.now(location).timeZoneOffset,
        const Duration(hours: -5),
      );
    });

    test('a zero offset resolves to a UTC zone', () {
      final location = resolveLocalTimeZone(
        identifier: null,
        offset: Duration.zero,
      );
      expect(tz.TZDateTime.now(location).timeZoneOffset, Duration.zero);
    });

    test('fractional offsets do not invent a whole-hour zone', () {
      final location = resolveLocalTimeZone(
        identifier: null,
        offset: const Duration(hours: 5, minutes: 30),
      );
      expect(location, tz.UTC);
    });
  });

  group('zoned reminder instant', () {
    test('keeps the absolute instant when the zone is wrong', () {
      final now = DateTime(2026, 11, 28, 8, 0);
      final zoned = nextZonedInstant(now, const ClockTime(9, 30), tz.UTC);
      // tz.local being UTC must not move the reminder by the device offset.
      expect(
        zoned.millisecondsSinceEpoch,
        DateTime(2026, 11, 28, 9, 30).millisecondsSinceEpoch,
      );
    });

    test('already passed means tomorrow in the same zone', () {
      final now = DateTime(2026, 11, 28, 10, 0);
      final zoned = nextZonedInstant(now, const ClockTime(9, 30), tz.UTC);
      expect(
        zoned.millisecondsSinceEpoch,
        DateTime(2026, 11, 29, 9, 30).millisecondsSinceEpoch,
      );
    });
  });
}
