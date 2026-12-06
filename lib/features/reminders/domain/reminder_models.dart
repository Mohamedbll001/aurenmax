/// Pure Dart (no Flutter imports): reminder rules, easy to unit test.
library;

/// Blueprint rule: max 2 reminders per day, plus quiet hours.
const int maxRemindersPerDay = 2;

/// Buffer before quiet hours. The Android receiver skips reminders over this
/// limit, since the operating system can delay inexact alarms for longer.
const int maxDeliveryDelayMinutes = 60;

enum ReminderKind {
  plan(id: 1, key: 'plan', defaultHour: 9, defaultMinute: 30),
  water(id: 2, key: 'water', defaultHour: 15, defaultMinute: 0),
  sleep(id: 3, key: 'sleep', defaultHour: 20, defaultMinute: 30);

  const ReminderKind({
    required this.id,
    required this.key,
    required this.defaultHour,
    required this.defaultMinute,
  });

  /// Notification id used with the plugin (stable, never reuse).
  final int id;
  final String key;
  final int defaultHour;
  final int defaultMinute;
}

class ClockTime {
  final int hour;
  final int minute;

  const ClockTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  int get minutesOfDay => hour * 60 + minute;

  /// "HH:mm"
  String get key =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static ClockTime? tryParse(String? text) {
    if (text == null) return null;
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text.trim());
    if (m == null) return null;
    final h = int.parse(m.group(1)!);
    final min = int.parse(m.group(2)!);
    if (h > 23 || min > 59) return null;
    return ClockTime(h, min);
  }

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => key;
}

/// A daily window with no reminders. May cross midnight (22:00 to 08:00).
class QuietHours {
  final ClockTime start;
  final ClockTime end;

  const QuietHours(this.start, this.end);

  static const defaults = QuietHours(ClockTime(22, 0), ClockTime(8, 0));

  bool contains(ClockTime t) {
    final s = start.minutesOfDay;
    final e = end.minutesOfDay;
    final m = t.minutesOfDay;
    if (s == e) return false;
    if (s < e) return m >= s && m < e;
    return m >= s || m < e;
  }

  /// True if a reminder at [t] could be delivered during quiet hours.
  ///
  /// A reminder exactly [maxDeliveryDelayMinutes] before quiet hours is also
  /// rejected. A delayed occurrence could otherwise reach the first quiet minute.
  bool blocks(ClockTime t) {
    if (start == end) return false;
    if (contains(t)) return true;
    final untilStart = (start.minutesOfDay - t.minutesOfDay + 1440) % 1440;
    return untilStart <= maxDeliveryDelayMinutes;
  }
}

class ReminderSetting {
  final ReminderKind kind;
  final bool enabled;
  final ClockTime time;

  const ReminderSetting({
    required this.kind,
    required this.enabled,
    required this.time,
  });

  ReminderSetting copyWith({bool? enabled, ClockTime? time}) => ReminderSetting(
    kind: kind,
    enabled: enabled ?? this.enabled,
    time: time ?? this.time,
  );
}

class ReminderConfig {
  final Map<ReminderKind, ReminderSetting> settings;
  final QuietHours quiet;

  const ReminderConfig({required this.settings, required this.quiet});

  /// Everything is OFF until the user opts in.
  factory ReminderConfig.defaults() => ReminderConfig(
    settings: {
      for (final k in ReminderKind.values)
        k: ReminderSetting(
          kind: k,
          enabled: false,
          time: ClockTime(k.defaultHour, k.defaultMinute),
        ),
    },
    quiet: QuietHours.defaults,
  );

  List<ReminderSetting> get enabled => [
    for (final k in ReminderKind.values)
      if (settings[k]!.enabled) settings[k]!,
  ];

  ReminderConfig withSetting(ReminderSetting s) =>
      ReminderConfig(settings: {...settings, s.kind: s}, quiet: quiet);

  ReminderConfig withQuiet(QuietHours q) =>
      ReminderConfig(settings: settings, quiet: q);
}

sealed class ReminderProblem {
  const ReminderProblem();
}

class TooManyReminders extends ReminderProblem {
  const TooManyReminders();
}

class InsideQuietHours extends ReminderProblem {
  final ReminderKind kind;
  const InsideQuietHours(this.kind);
}

/// Empty list means the config is valid.
List<ReminderProblem> validateReminders(ReminderConfig c) {
  final problems = <ReminderProblem>[];
  final enabled = c.enabled;
  if (enabled.length > maxRemindersPerDay) {
    problems.add(const TooManyReminders());
  }
  for (final s in enabled) {
    if (c.quiet.blocks(s.time)) problems.add(InsideQuietHours(s.kind));
  }
  return problems;
}

/// An unchanged invalid legacy reminder stays paused while other settings
/// are corrected. Changing quiet hours validates the whole new window.
List<ReminderProblem> validateReminderChanges(
  ReminderConfig before,
  ReminderConfig next,
) => validateReminders(next)
    .where(
      (problem) => switch (problem) {
        InsideQuietHours(:final kind) =>
          before.quiet.start != next.quiet.start ||
              before.quiet.end != next.quiet.end ||
              !before.settings[kind]!.enabled ||
              before.settings[kind]!.time != next.settings[kind]!.time,
        TooManyReminders() => true,
      },
    )
    .toList();

// ---- Storage in app_settings (key/value strings) ----

const quietStartKey = 'quiet.start';
const quietEndKey = 'quiet.end';

String _enabledKey(ReminderKind k) => 'reminder.${k.key}.enabled';
String _timeKey(ReminderKind k) => 'reminder.${k.key}.time';

List<String> get reminderStorageKeys => [
  for (final k in ReminderKind.values) ...[_enabledKey(k), _timeKey(k)],
  quietStartKey,
  quietEndKey,
];

Map<String, String> encodeReminderConfig(ReminderConfig c) => {
  for (final k in ReminderKind.values) ...{
    _enabledKey(k): c.settings[k]!.enabled ? '1' : '0',
    _timeKey(k): c.settings[k]!.time.key,
  },
  quietStartKey: c.quiet.start.key,
  quietEndKey: c.quiet.end.key,
};

/// Reads safely: missing or broken values fall back to the defaults.
ReminderConfig decodeReminderConfig(String? Function(String key) read) {
  final base = ReminderConfig.defaults();
  return ReminderConfig(
    settings: {
      for (final k in ReminderKind.values)
        k: ReminderSetting(
          kind: k,
          enabled: read(_enabledKey(k)) == '1',
          time: ClockTime.tryParse(read(_timeKey(k))) ?? base.settings[k]!.time,
        ),
    },
    quiet: QuietHours(
      ClockTime.tryParse(read(quietStartKey)) ?? QuietHours.defaults.start,
      ClockTime.tryParse(read(quietEndKey)) ?? QuietHours.defaults.end,
    ),
  );
}
