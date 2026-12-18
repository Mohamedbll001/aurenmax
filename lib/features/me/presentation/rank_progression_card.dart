import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../app/ui/rank_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../gamification/application/habit_journey_provider.dart';
import '../../gamification/domain/habit_journey.dart';
import '../../localization/application/localized_numbers.dart';

/// Shows every habit rank medal, the current rank and the step to the next.
class RankProgressionCard extends ConsumerWidget {
  const RankProgressionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final journey = ref.watch(habitJourneyProvider);
    return journey.when(
      loading: () => AppSurface(
        padding: const EdgeInsets.all(22),
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: l10n.rankProgression,
          ),
        ),
      ),
      error: (_, _) => AppStatePanel(
        title: l10n.planError,
        icon: Icons.insights_outlined,
        actionLabel: l10n.retry,
        onAction: () => ref.invalidate(habitJourneyProvider),
      ),
      data: (value) => _RankProgression(journey: value),
    );
  }
}

class _RankProgression extends StatelessWidget {
  const _RankProgression({required this.journey});

  final HabitJourney journey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentTier = rankTierFor(journey.rank);
    final tone = rankTierTone(currentTier);
    final ranks = HabitRank.values;
    final next = journey.rank.index + 1 < ranks.length
        ? ranks[journey.rank.index + 1]
        : null;
    final nextLabel = next == null
        ? null
        : rankTierLabel(l10n, rankTierFor(next));
    final requirement = next == null
        ? null
        : l10n.rankNextRequirement(
            localizedNumber(l10n, next.minimumScore),
            localizedNumber(l10n, next.activeDays),
          );
    final progressValue = next == null
        ? 1.0
        : (journey.score / next.minimumScore).clamp(0.0, 1.0);

    return AppSurface(
      gradient: AppGradients.surface,
      borderColor: tone.withValues(alpha: .26),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppSectionHeader(
                  overline: l10n.aurenScore,
                  title: l10n.rankProgression,
                ),
              ),
              const SizedBox(width: 8),
              AppPill(
                label: localizedNumber(l10n, journey.score),
                icon: Icons.track_changes_rounded,
                tone: tone,
                filled: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              RankBadge(
                tier: currentTier,
                size: 78,
                glow: true,
                label: rankTierLabel(l10n, currentTier),
                selected: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nextLabel == null
                          ? l10n.rankTop
                          : l10n.rankNext(nextLabel),
                      style: AppTypography.h3,
                    ),
                    if (requirement != null) ...[
                      const SizedBox(height: 4),
                      Text(requirement, style: AppTypography.bodyMedium),
                    ],
                    const SizedBox(height: 10),
                    AppProgressBar(
                      value: progressValue,
                      height: 7,
                      color: tone,
                      semanticsLabel: nextLabel == null
                          ? l10n.rankTop
                          : l10n.rankNext(nextLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final rank in ranks)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: _RankTierItem(
                      tier: rankTierFor(rank),
                      state: rank.index < journey.rank.index
                          ? _TierState.passed
                          : rank == journey.rank
                          ? _TierState.current
                          : _TierState.future,
                    ),
                  ),
              ],
            ),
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
        child: SizedBox(
          width: 76,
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
      ),
    );
  }
}
