import 'package:aurenmax/features/onboarding/domain/age_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 27);

  test('the exact eighteenth birthday qualifies', () {
    expect(isAdult(DateTime(2008, 11, 27), now), isTrue);
  });

  test('17 years difference is blocked', () {
    expect(isAdult(DateTime(2009, 11, 27), now), isFalse);
  });

  test('older users are adults', () {
    expect(isAdult(DateTime(1990, 11, 27), now), isTrue);
  });

  test('future year is invalid and not adult', () {
    expect(isValidBirthDate(DateTime(2027, 11, 27), now), isFalse);
    expect(isAdult(DateTime(2027, 11, 27), now), isFalse);
  });

  test('too old year is invalid', () {
    expect(isValidBirthDate(DateTime(1899, 11, 27), now), isFalse);
    expect(isAdult(DateTime(1899, 11, 27), now), isFalse);
  });

  test('current year is valid but not adult', () {
    expect(isValidBirthDate(DateTime(2026, 11, 27), now), isTrue);
    expect(isAdult(DateTime(2026, 11, 27), now), isFalse);
  });

  test('later birthday this year remains blocked until that day', () {
    expect(isAdult(DateTime(2008, 11, 28), now), isFalse);
    expect(isAdult(DateTime(2008, 11, 28), DateTime(2026, 11, 28)), isTrue);
  });

  test('leap day and invalid dates are handled without rollover', () {
    final leapDay = parseBirthDate(2008, 2, 29)!;
    expect(parseBirthDate(2009, 2, 29), isNull);
    expect(parseBirthDate(2008, 4, 31), isNull);
    expect(isAdult(leapDay, DateTime(2026, 2, 28)), isFalse);
    expect(isAdult(leapDay, DateTime(2026, 3, 1)), isTrue);
  });
}
