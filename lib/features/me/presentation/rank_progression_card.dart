import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../app/ui/rank_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../gamification/application/habit_journey_provider.dart';
import '../../gamification/domain/rank_progress.dart';
import '../../localization/application/localized_numbers.dart';

/// Shows every habit rank medal, the current rank and the step to the next.
class RankProgressionCard extends ConsumerWidget {
  const RankProgressionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progress = ref.watch(rankProgressProvider);
    return progress.when(
      loading: () => AppSurface(
        padding: const EdgeInsets.all(22),
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: l10n.rankProgression,
          ),
        ),
      ),
      error: (_, _) => AppStatePanel(
        title: l10n.rankLoadError,
        icon: Icons.insights_outlined,
        actionLabel: l10n.retry,
        onAction: () => ref.invalidate(rankProgressProvider),
      ),
      data: (value) => _RankProgression(progress: value),
    );
  }
}

class _RankProgression extends StatelessWidget {
  const _RankProgression({required this.progress});

  final RankProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentTier = rankTierFor(progress.rank);
    final tone = rankTierTone(currentTier);
    final ranks = HabitRank.values;
    final next = progress.next;
    final target = next == null
        ? l10n.rankTop
        : l10n.rankNext(rankTierLabel(l10n, rankTierFor(next)));
    String number(int value) => localizedNumber(l10n, value);

    return AppSurface(
      gradient: AppGradients.surface,
      borderColor: tone.withValues(alpha: .26),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: l10n.rankProgression),
          const SizedBox(height: 12),
          Row(
            children: [
              RankBadge(
                tier: currentTier,
                size: 72,
                glow: true,
                label: l10n.profileRank,
                selected: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rankTierLabel(l10n, currentTier),
                      style: AppTypography.h2.copyWith(color: tone),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.rankCredits(
                        number(progress.xp),
                        number(progress.creditedDays),
                      ),
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(target, style: AppTypography.h3),
          if (next != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.rankNextRequirement(
                number(next.minimumXp),
                number(next.activeDays),
              ),
              style: AppTypography.bodyMedium,
            ),
          ],
          const SizedBox(height: 10),
          AppProgressBar(
            value: progress.fraction,
            height: 7,
            color: tone,
            semanticsLabel: target,
          ),
          if (next != null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.rankRemaining(
                number(progress.xpRemaining),
                number(progress.daysRemaining),
              ),
              style: AppTypography.labelSmall.copyWith(color: tone),
            ),
          ],
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              // Fit whole medals at either end, allowing wider labels at
              // larger text scales.
              final minWidth = MediaQuery.textScalerOf(context)
                  .scale(76)
                  .clamp(76, double.infinity);
              final visible = (constraints.maxWidth / minWidth).floor().clamp(
                1,
                ranks.length,
              );
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final rank in ranks)
                      SizedBox(
                        width: constraints.maxWidth / visible,
                        child: _RankTierItem(
                          tier: rankTierFor(rank),
                          state: rank.index < progress.rank.index
                              ? _TierState.passed
                              : rank == progress.rank
                              ? _TierState.current
                              : _TierState.future,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          AppInfoNote(
            message: l10n.rankProgressionHint,
            icon: Icons.shield_outlined,
            tone: AppColors.success,
          ),
        ],
      ),
    );
  }
}

enum _TierState { passed, current, future }

class _RankTierItem extends StatelessWidget {
  const _RankTierItem({required this.tier, required this.state});

  final RankBadgeTier tier;
  final _TierState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = rankTierLabel(l10n, tier);
    final current = state == _TierState.current;
    final tone = rankTierTone(tier);
    final badgeSize = current ? 58.0 : 48.0;
    return Semantics(
      container: true,
      button: false,
      selected: current,
      label: label,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: current ? tone : Colors.transparent,
                  width: 2,
                ),
                color: current
                    ? tone.withValues(alpha: .12)
                    : Colors.transparent,
              ),
              child: RankBadge(
                key: ValueKey('rank-tier-${tier.name}'),
                tier: tier,
                size: badgeSize,
                muted: state == _TierState.future,
                glow: current,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(
                color: current
                    ? tone
                    : state == _TierState.passed
                    ? AppColors.textSecondary
                    : AppColors.textTertiary,
                fontWeight: current ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
