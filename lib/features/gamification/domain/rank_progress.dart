import 'dart:math' as math;

import 'level_logic.dart';

/// Lifetime habit ranks. Both thresholds are inclusive. Only task credits
/// count, independent of current checkboxes, streak, score or entitlements.
enum HabitRank {
  bronze(1, 0),
  silver(2, 3),
  gold(3, 5),
  platinum(4, 8),
  diamond(5, 12),
  master(6, 18),
  legend(7, 24);

  const HabitRank(this.minimumLevel, this.activeDays);

  final int minimumLevel;
  final int activeDays;
  int get minimumXp => xpToReachLevel(minimumLevel);

  /// Compatibility for the existing palette until the UI adopts Legend.
  static const elite = legend;
}

class RankProgress {
  RankProgress._(this.xp, this.creditedDays, this.rank);

  factory RankProgress.fromCredits({required int xp, required int days}) {
    final safeXp = math.max(0, xp);
    final safeDays = math.max(0, days);
    final rank = HabitRank.values.lastWhere(
      (r) => safeXp >= r.minimumXp && safeDays >= r.activeDays,
    );
    return RankProgress._(safeXp, safeDays, rank);
  }

  final int xp;
  final int creditedDays;
  final HabitRank rank;

  HabitRank? get next =>
      rank == HabitRank.legend ? null : HabitRank.values[rank.index + 1];

  int get xpRemaining => math.max(0, (next?.minimumXp ?? 0) - xp);
  int get daysRemaining => math.max(0, (next?.activeDays ?? 0) - creditedDays);

  /// The less complete of the two requirements limits progress to the next
  /// rank. A full bar means both are met, or the user has reached Legend.
  double get fraction {
    final target = next;
    if (target == null) return 1;
    return math.min(
      (xp - rank.minimumXp) / (target.minimumXp - rank.minimumXp),
      (creditedDays - rank.activeDays) / (target.activeDays - rank.activeDays),
    );
  }
}
