import 'dart:convert';

/// Local wellbeing signals. They never leave the device and never trigger a
/// score or a diagnosis. They only switch the app to a gentler path.
enum WellbeingFlagKind {
  scanFrequency('scan_frequency'),
  restrictiveLanguage('restrictive_language'),
  distress('distress');

  const WellbeingFlagKind(this.storageKey);

  /// Stable value stored in the database. Never rename it.
  final String storageKey;

  static WellbeingFlagKind? fromStorageKey(String value) {
    for (final kind in values) {
      if (kind.storageKey == value) return kind;
    }
    return null;
  }
}

/// Key in `app_settings` that keeps the recent blocked scan attempts.
const scanAttemptsSettingKey = 'wellbeing.scan_attempts';

/// Three blocked attempts in one day is a gentle check-in, not a new result.
const scanAttemptThreshold = 3;
const scanAttemptWindow = Duration(hours: 24);
const scanAttemptDedupe = Duration(minutes: 30);
const maxStoredScanAttempts = 10;

/// Local derived signals are intentionally short-lived.
const coachSignalRetention = Duration(days: 7);

class ScanAttemptDecision {
  const ScanAttemptDecision({required this.attempts, required this.exceeded});

  final List<DateTime> attempts;
  final bool exceeded;
}

/// Returns the attempts that are still inside the rolling 24-hour window.
List<DateTime> pruneScanAttempts(Iterable<DateTime> previous, DateTime now) {
  final cutoff = now.subtract(scanAttemptWindow);
  return [
    for (final attempt in previous)
      if (attempt.isAfter(cutoff) && !attempt.isAfter(now)) attempt,
  ]..sort();
}

/// Records one blocked scan attempt and decides whether the threshold is met.
///
/// Attempts closer than [scanAttemptDedupe] are ignored so opening the capture
/// screen and immediately pressing save does not count twice. Attempts older
/// than [scanAttemptWindow] are dropped, and the log stays bounded.
ScanAttemptDecision recordScanAttempt(
  Iterable<DateTime> previous,
  DateTime now,
) {
  final recent = pruneScanAttempts(previous, now);

  if (recent.isNotEmpty && now.difference(recent.last) < scanAttemptDedupe) {
    return ScanAttemptDecision(attempts: recent, exceeded: false);
  }

  recent.add(now);
  final trimmed = recent.length <= maxStoredScanAttempts
      ? recent
      : recent.sublist(recent.length - maxStoredScanAttempts);
  return ScanAttemptDecision(
    attempts: trimmed,
    exceeded: trimmed.length >= scanAttemptThreshold,
  );
}

String encodeScanAttempts(Iterable<DateTime> attempts) => jsonEncode([
  for (final attempt in attempts) attempt.toUtc().toIso8601String(),
]);

/// Broken or partial values are ignored instead of blocking the scan flow.
List<DateTime> decodeScanAttempts(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final data = jsonDecode(raw);
    if (data is! List) return const [];
    final dates = <DateTime>[];
    for (final item in data) {
      if (item is! String) continue;
      final date = DateTime.tryParse(item);
      if (date != null) dates.add(date);
    }
    return dates;
  } on FormatException {
    return const [];
  }
}
