import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/habit_journey.dart';

/// Visual tone for each habit rank. Habit-only: never derived from a scan.
Color habitRankTone(HabitRank rank) => switch (rank) {
  HabitRank.bronze => const Color(0xFFD79A6A),
  HabitRank.silver => const Color(0xFFC9CBDD),
  HabitRank.gold => const Color(0xFFFFD37A),
  HabitRank.platinum => const Color(0xFFA8E8F0),
  HabitRank.diamond => const Color(0xFF9DB9FF),
  HabitRank.master => const Color(0xFFC8A6FF),
  HabitRank.elite => const Color(0xFFFFA6D8),
};

String habitRankLabel(AppLocalizations l10n, HabitRank rank) => switch (rank) {
  HabitRank.bronze => l10n.habitRankBronze,
  HabitRank.silver => l10n.habitRankSilver,
  HabitRank.gold => l10n.habitRankGold,
  HabitRank.platinum => l10n.habitRankPlatinum,
  HabitRank.diamond => l10n.habitRankDiamond,
  HabitRank.master => l10n.habitRankMaster,
  HabitRank.elite => l10n.habitRankElite,
};
