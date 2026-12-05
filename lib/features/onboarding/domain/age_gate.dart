/// Minimum age to use AurenMax.
const int minimumAge = 18;

/// Oldest birth year we accept (protects against typos).
const int oldestBirthYear = 1900;

DateTime? parseBirthDate(int? year, int? month, int? day) {
  if (year == null || month == null || day == null) return null;
  if (year < oldestBirthYear ||
      year > 9999 ||
      month < 1 ||
      month > 12 ||
      day < 1 ||
      day > 31) {
    return null;
  }
  final date = DateTime.utc(year, month, day);
  return date.month == month && date.day == day ? date : null;
}

bool isValidBirthDate(DateTime date, DateTime now) =>
    date.year >= oldestBirthYear &&
    !_calendarDay(date).isAfter(_calendarDay(now));

bool isAdult(DateTime date, DateTime now) {
  if (!isValidBirthDate(date, now)) return false;
  // A leap-day anniversary falls on March 1 in a non-leap year.
  final anniversary = DateTime.utc(
    date.year + minimumAge,
    date.month,
    date.day,
  );
  return !_calendarDay(now).isBefore(anniversary);
}

/// An entire birth year must precede the cutoff to grant legacy access.
bool legacyYearIsAdult(int? year, DateTime now) =>
    year != null && year >= oldestBirthYear && year < now.year - minimumAge;

DateTime _calendarDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);
