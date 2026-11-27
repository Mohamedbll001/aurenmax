import 'package:aurenmax/features/onboarding/domain/age_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 27);

  test('18 years difference is adult', () {
    expect(isAdult(2008, now), isTrue);
  });

  test('17 years difference is blocked', () {
    expect(isAdult(2009, now), isFalse);
  });

  test('older users are adults', () {
    expect(isAdult(1990, now), isTrue);
  });

  test('future year is invalid and not adult', () {
    expect(isValidBirthYear(2027, now), isFalse);
    expect(isAdult(2027, now), isFalse);
  });

  test('too old year is invalid', () {
    expect(isValidBirthYear(1899, now), isFalse);
    expect(isAdult(1899, now), isFalse);
  });

  test('current year is valid but not adult', () {
    expect(isValidBirthYear(2026, now), isTrue);
    expect(isAdult(2026, now), isFalse);
  });
}
