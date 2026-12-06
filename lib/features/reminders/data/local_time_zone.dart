import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder_models.dart';

/// Loads the bundled timezone database once per process.
void initializeReminderTimeZones() => tzdata.initializeTimeZones();

/// Resolves the device zone, falling back to a fixed-offset zone.
///
/// `FlutterTimezone` normally provides an IANA identifier. If the lookup
/// fails, the bundled database would keep its UTC default and daily reminders
/// would repeat at the wrong wall-clock time. A whole-hour fallback from the
/// device offset keeps them close; unusual fractional offsets fall back to
/// UTC rather than inventing a zone.
tz.Location resolveLocalTimeZone({
  required String? identifier,
  required Duration offset,
}) {
  if (identifier != null && identifier.isNotEmpty) {
    try {
      return tz.getLocation(identifier);
    } catch (_) {
      // Unknown identifier: try the device offset below.
    }
  }
  if (offset.inMinutes % 60 != 0) return tz.UTC;
  final hours = offset.inHours;
  final name = switch (hours) {
    0 => 'Etc/UTC',
    > 0 => 'Etc/GMT-$hours',
    _ => 'Etc/GMT+${-hours}',
  };
  try {
    return tz.getLocation(name);
  } catch (_) {
    return tz.UTC;
  }
}

/// The next reminder instant as an absolute moment in [location].
///
/// The calendar fields come from the phone's local clock. Conversion with
/// `TZDateTime.from` preserves the instant even when the bundled timezone
/// database disagrees with the device.
tz.TZDateTime nextZonedInstant(
  DateTime now,
  ClockTime time,
  tz.Location location,
) => tz.TZDateTime.from(nextDailyInstant(now, time), location);
