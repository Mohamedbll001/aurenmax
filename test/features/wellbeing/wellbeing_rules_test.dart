import 'package:aurenmax/features/wellbeing/domain/wellbeing_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('wellbeing flag kinds', () {
    test('storage keys are stable and parse back', () {
      for (final kind in WellbeingFlagKind.values) {
        expect(WellbeingFlagKind.fromStorageKey(kind.storageKey), kind);
      }
      expect(WellbeingFlagKind.fromStorageKey('unknown'), isNull);
    });
  });

  group('blocked scan attempts', () {
    final start = DateTime.utc(2026, 12, 6, 12);

    test('the third distinct attempt in a day triggers a check-in', () {
      final first = recordScanAttempt(const [], start);
      expect(first.exceeded, isFalse);
      final second = recordScanAttempt(
        first.attempts,
        start.add(const Duration(hours: 1)),
      );
      expect(second.exceeded, isFalse);
      final third = recordScanAttempt(
        second.attempts,
        start.add(const Duration(hours: 2)),
      );
      expect(third.exceeded, isTrue);
      expect(third.attempts, hasLength(3));
    });

    test('attempts within the dedupe window count once', () {
      final first = recordScanAttempt(const [], start);
      final repeat = recordScanAttempt(
        first.attempts,
        start.add(const Duration(minutes: 10)),
      );
      expect(repeat.attempts, hasLength(1));
      expect(repeat.exceeded, isFalse);
    });

    test('a deduped repeat never raises the check-in by itself', () {
      var attempts = <DateTime>[];
      for (var hour = 0; hour < 3; hour++) {
        attempts = recordScanAttempt(
          attempts,
          start.add(Duration(hours: hour)),
        ).attempts;
      }
      final repeat = recordScanAttempt(
        attempts,
        start.add(const Duration(hours: 2, minutes: 10)),
      );
      expect(repeat.attempts, hasLength(3));
      expect(repeat.exceeded, isFalse);
    });

    test(
      'attempts exactly at the window edge or in the future are dropped',
      () {
        final pruned = pruneScanAttempts([
          start.subtract(scanAttemptWindow),
          start.add(const Duration(minutes: 1)),
          start,
        ], start);
        expect(pruned, [start]);
      },
    );

    test('old attempts fall outside the rolling window', () {
      final first = recordScanAttempt(const [], start);
      final second = recordScanAttempt(
        first.attempts,
        start.add(const Duration(hours: 1)),
      );
      final nextDay = recordScanAttempt(
        second.attempts,
        start.add(const Duration(hours: 26)),
      );
      expect(nextDay.attempts, hasLength(1));
      expect(nextDay.exceeded, isFalse);
    });

    test('the stored log stays bounded', () {
      var attempts = <DateTime>[];
      var now = start;
      for (var i = 0; i < maxStoredScanAttempts + 4; i++) {
        now = now.add(const Duration(hours: 1));
        attempts = recordScanAttempt(attempts, now).attempts;
      }
      expect(attempts, hasLength(maxStoredScanAttempts));
    });

    test('encode and decode keep the instants, invalid data is ignored', () {
      final encoded = encodeScanAttempts([start]);
      expect(decodeScanAttempts(encoded), [start]);
      expect(decodeScanAttempts(null), isEmpty);
      expect(decodeScanAttempts('not json'), isEmpty);
      expect(decodeScanAttempts('{"a":1}'), isEmpty);
      expect(decodeScanAttempts('["oops", null, 3]'), isEmpty);
    });
  });
}
