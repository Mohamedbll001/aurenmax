import 'package:aurenmax/features/gamification/domain/achievement_rules.dart';
import 'package:flutter_test/flutter_test.dart';

AchievementContext ctx({
  int tasks = 0,
  int streak = 0,
  bool perfect = false,
  int level = 1,
}) => AchievementContext(
  totalTasksDone: tasks,
  bestStreak: streak,
  perfectDay: perfect,
  level: level,
);

void main() {
  test('nothing is unlocked at the start', () {
    expect(newlyUnlocked(ctx(), {}), isEmpty);
  });

  test('first task unlocks first_step', () {
    expect(newlyUnlocked(ctx(tasks: 1), {}), ['first_step']);
  });

  test('already unlocked achievements are not returned again', () {
    expect(newlyUnlocked(ctx(tasks: 1), {'first_step'}), isEmpty);
  });

  test('streak, tasks, perfect day and level rules', () {
    final keys = newlyUnlocked(
      ctx(tasks: 50, streak: 7, perfect: true, level: 5),
      {},
    );
    expect(
      keys,
      containsAll([
        'first_step',
        'streak_3',
        'streak_7',
        'tasks_10',
        'tasks_50',
        'perfect_day',
        'level_5',
      ]),
    );
    expect(keys, isNot(contains('streak_30')));
  });

  test('catalog keys are unique', () {
    final keys = achievementCatalog.map((a) => a.key).toList();
    expect(keys.toSet().length, keys.length);
  });
}
