/// Minimum age to use AurenMax.
const int minimumAge = 18;

/// Oldest birth year we accept (protects against typos).
const int oldestBirthYear = 1900;

/// We only store the birth YEAR (privacy), so this check is year-based:
/// age = current year - birth year.
bool isValidBirthYear(int birthYear, DateTime now) =>
    birthYear >= oldestBirthYear && birthYear <= now.year;

bool isAdult(int birthYear, DateTime now) =>
    isValidBirthYear(birthYear, now) && now.year - birthYear >= minimumAge;
