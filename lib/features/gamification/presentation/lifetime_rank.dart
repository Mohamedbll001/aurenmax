import 'package:flutter/material.dart';

import '../../../app/theme/app_typography.dart';
import '../../../app/ui/rank_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rank_progress.dart';

/// The same public-safe rank summary appears in Progress and its PNG export.
class LifetimeRank extends StatelessWidget {
  const LifetimeRank({super.key, required this.rank});

  final HabitRank rank;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tier = rankTierFor(rank);
    return MergeSemantics(
      child: Row(
        children: [
          RankBadge(tier: tier, size: 52, glow: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.lifetimeRank, style: AppTypography.overline),
                Text(
                  rankTierLabel(l10n, tier),
                  style: AppTypography.h2.copyWith(color: rankTierTone(tier)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
