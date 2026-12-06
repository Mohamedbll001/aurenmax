import 'package:aurenmax/features/reminders/domain/reminder_models.dart';
import 'package:flutter_test/flutter_test.dart';

ReminderConfig _with(Map<ReminderKind, ClockTime> on) {
  var c = ReminderConfig.defaults();
  for (final e in on.entries) {
    c = c.withSetting(
      c.settings[e.key]!.copyWith(enabled: true, time: e.value),
    );
  }
  return c;
}

void main() {
  group('quiet hours', () {
    const night = QuietHours(ClockTime(22, 0), ClockTime(8, 0));

    test('crossing midnight', () {
      expect(night.contains(const ClockTime(22, 0)), isTrue);
      expect(night.contains(const ClockTime(23, 59)), isTrue);
      expect(night.contains(const ClockTime(3, 0)), isTrue);
      expect(night.contains(const ClockTime(7, 59)), isTrue);
      expect(night.contains(const ClockTime(8, 0)), isFalse);
      expect(night.contains(const ClockTime(12, 0)), isFalse);
      expect(night.contains(const ClockTime(21, 59)), isFalse);
    });

    test('same day window', () {
      const lunch = QuietHours(ClockTime(13, 0), ClockTime(15, 0));
      expect(lunch.contains(const ClockTime(14, 0)), isTrue);
      expect(lunch.contains(const ClockTime(15, 0)), isFalse);
    });

    test('start equal to end means no quiet hours', () {
      const none = QuietHours(ClockTime(8, 0), ClockTime(8, 0));
      expect(none.contains(const ClockTime(8, 0)), isFalse);
    });
  });

  test('keeps a delivery margin before quiet hours', () {
    const night = QuietHours.defaults;
    expect(night.blocks(const ClockTime(20, 0)), isFalse);
    expect(night.blocks(const ClockTime(20, 59)), isFalse);
    // Exactly one hour before quiet hours could arrive at the first quiet
    // minute, so the boundary itself is rejected.
    expect(night.blocks(const ClockTime(21, 0)), isTrue);
    expect(night.blocks(const ClockTime(21, 1)), isTrue);
    expect(night.blocks(const ClockTime(23, 0)), isTrue);
    expect(night.blocks(const ClockTime(8, 0)), isFalse);

    const late = QuietHours(ClockTime(0, 30), ClockTime(7, 0));
    expect(late.blocks(const ClockTime(23, 45)), isTrue);

    for (final kind in ReminderKind.values) {
      final time = ClockTime(kind.defaultHour, kind.defaultMinute);
      expect(night.blocks(time), isFalse, reason: kind.key);
    }
  });

  test('ClockTime.tryParse', () {
    expect(ClockTime.tryParse('09:30'), const ClockTime(9, 30));
    expect(ClockTime.tryParse('9:05'), const ClockTime(9, 5));
    expect(ClockTime.tryParse('24:00'), isNull);
    expect(ClockTime.tryParse('12:60'), isNull);
    expect(ClockTime.tryParse('abc'), isNull);
    expect(ClockTime.tryParse(null), isNull);
    expect(const ClockTime(7, 5).key, '07:05');
  });

  group('validation', () {
    test('defaults are all off and valid', () {
      final c = ReminderConfig.defaults();
      expect(c.enabled, isEmpty);
      expect(validateReminders(c), isEmpty);
    });

    test('two reminders are fine, three are too many', () {
      final two = _with({
        ReminderKind.plan: const ClockTime(9, 30),
        ReminderKind.water: const ClockTime(15, 0),
      });
      expect(validateReminders(two), isEmpty);

      final three = _with({
        ReminderKind.plan: const ClockTime(9, 30),
        ReminderKind.water: const ClockTime(15, 0),
        ReminderKind.sleep: const ClockTime(17, 0),
      });
      expect(validateReminders(three), [isA<TooManyReminders>()]);
    });

    test('a reminder inside quiet hours is rejected', () {
      final c = _with({ReminderKind.water: const ClockTime(23, 0)});
      final problems = validateReminders(c);
      expect(problems, hasLength(1));
      expect((problems.single as InsideQuietHours).kind, ReminderKind.water);
    });

    test('disabled reminders inside quiet hours are ignored', () {
      var c = ReminderConfig.defaults();
      c = c.withSetting(
        c.settings[ReminderKind.sleep]!.copyWith(time: const ClockTime(23, 0)),
      );
      expect(validateReminders(c), isEmpty);
    });
  });

  group('storage', () {
    test('encode and decode round trip', () {
      final original = _with({
        ReminderKind.plan: const ClockTime(8, 15),
        ReminderKind.sleep: const ClockTime(21, 0),
      }).withQuiet(const QuietHours(ClockTime(23, 0), ClockTime(7, 0)));

      final stored = encodeReminderConfig(original);
      final back = decodeReminderConfig((k) => stored[k]);

      expect(back.settings[ReminderKind.plan]!.enabled, isTrue);
      expect(back.settings[ReminderKind.plan]!.time, const ClockTime(8, 15));
      expect(back.settings[ReminderKind.water]!.enabled, isFalse);
      expect(back.settings[ReminderKind.sleep]!.time, const ClockTime(21, 0));
      expect(back.quiet.start, const ClockTime(23, 0));
      expect(back.quiet.end, const ClockTime(7, 0));
    });

    test('missing or broken values fall back to defaults', () {
      final back = decodeReminderConfig(
        (k) => k.endsWith('time') ? 'oops' : null,
      );
      expect(back.enabled, isEmpty);
      expect(back.settings[ReminderKind.plan]!.time, const ClockTime(9, 30));
      expect(back.quiet.start, QuietHours.defaults.start);
    });
  });

  group('nextDailyInstant', () {
    const t = ClockTime(9, 30);

    test('later today', () {
      expect(
        nextDailyInstant(DateTime(2026, 11, 28, 8, 0), t),
        DateTime(2026, 11, 28, 9, 30),
      );
    });

    test('exactly now means tomorrow', () {
      expect(
        nextDailyInstant(DateTime(2026, 11, 28, 9, 30), t),
        DateTime(2026, 11, 29, 9, 30),
      );
    });

    test('already passed means tomorrow', () {
      expect(
        nextDailyInstant(DateTime(2026, 11, 28, 10, 0), t),
        DateTime(2026, 11, 29, 9, 30),
      );
    });

    test('crosses the new year', () {
      expect(
        nextDailyInstant(DateTime(2026, 12, 31, 23, 0), t),
        DateTime(2027, 1, 1, 9, 30),
      );
    });
  });
}
