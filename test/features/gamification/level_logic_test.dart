import 'package:aurenmax/features/gamification/domain/level_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('level thresholds', () {
    expect(xpToReachLevel(1), 0);
    expect(xpToReachLevel(2), 50);
    expect(xpToReachLevel(3), 150);
    expect(xpToReachLevel(4), 300);
    expect(xpToReachLevel(5), 500);
  });

  test('levelForXp at the edges', () {
    expect(levelForXp(0), 1);
    expect(levelForXp(49), 1);
    expect(levelForXp(50), 2);
    expect(levelForXp(340), 4);
    expect(levelForXp(499), 4);
    expect(levelForXp(500), 5);
    expect(levelForXp(-10), 1);
  });

  test('progress matches the blueprint example (XP 340 / 500, Level 4)', () {
    final p = levelProgress(340);
    expect(p.level, 4);
    expect(p.totalXp, 340);
    expect(p.nextLevelXp, 500);
    expect(p.fraction, closeTo(0.2, 0.0001));
  });
}
