import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/gamification_providers.dart';
import '../application/habit_journey_provider.dart';
import '../domain/achievement_rules.dart';
import '../domain/habit_journey.dart';
import 'achievement_copy.dart';
import 'habit_share_sheet.dart';
import 'rank_palette.dart';

class HabitJourneyCard extends ConsumerWidget {
  const HabitJourneyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final journey = ref.watch(habitJourneyProvider);
    final unlocked = ref.watch(unlockedAchievementsProvider).valueOrNull ?? {};
    return journey.when(
      loading: () => AppStatePanel(title: l10n.aurenScore, loading: true),
      error: (_, _) => AppStatePanel(
        title: l10n.planError,
        icon: Icons.insights_outlined,
        actionLabel: l10n.retry,
        onAction: () => ref.invalidate(habitJourneyProvider),
      ),
      data: (value) => _JourneyCard(journey: value, unlocked: unlocked),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.journey, required this.unlocked});

  final HabitJourney journey;
  final Set<String> unlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = habitRankTone(journey.rank);
    return AppSurface(
      gradient: AppGradients.hero,
      borderColor: tone.withValues(alpha: .28),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.aurenScore, style: AppTypography.overline),
              ),
              Flexible(
                child: AppPill(
                  label: habitRankLabel(l10n, journey.rank),
                  icon: Icons.workspace_premium_rounded,
                  tone: tone,
                  filled: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RepaintBoundary(
                child: _ScoreRing(
                  score: journey.score,
                  label: l10n.aurenScore,
                  tone: tone,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  l10n.aurenScoreHint,
                  style: AppTypography.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppInfoNote(
            message: l10n.aurenScoreHabitOnly,
            icon: Icons.shield_outlined,
            tone: AppColors.success,
          ),
          const SizedBox(height: 18),
          _Challenge(
            icon: Icons.bolt_rounded,
            title: l10n.dailyHabitChallenge,
            description: l10n.dailyHabitChallengeHint,
            done: journey.todayCompleted ? 1 : 0,
            target: 1,
          ),
          const SizedBox(height: 8),
          _Challenge(
            icon: Icons.calendar_view_week_rounded,
            title: l10n.weeklyHabitChallenge,
            description: l10n.weeklyHabitChallengeHint,
            done: journey.weekDays,
            target: HabitJourney.weekTarget,
          ),
          const SizedBox(height: 8),
          _Challenge(
            icon: Icons.calendar_month_rounded,
            title: l10n.seasonHabitChallenge,
            description: l10n.seasonHabitChallengeHint,
            done: journey.seasonDays,
            target: journey.season.targetDays,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text(l10n.achievements, style: AppTypography.h3)),
              const SizedBox(width: 8),
              Flexible(
                child: AppPill(
                  label: l10n.achievementsUnlockedCount(
                    localizedNumber(l10n, unlocked.length),
                    localizedNumber(l10n, achievementCatalog.length),
                  ),
                  tone: AppColors.premium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (unlocked.isEmpty)
            AppInfoNote(
              message: l10n.achievementsEmpty,
              icon: Icons.emoji_events_outlined,
              tone: AppColors.premium,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final badge in achievementCatalog)
                  if (unlocked.contains(badge.key))
                    AppPill(
                      label: achievementCopy(l10n, badge.key).$1,
                      icon: Icons.emoji_events_rounded,
                      tone: AppColors.premium,
                    ),
              ],
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(l10n.shareHabitCard),
            onPressed: () => showHabitShareSheet(context, journey),
          ),
        ],
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({
    required this.score,
    required this.label,
    required this.tone,
  });

  final int score;
  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: label,
      value: localizedNumber(l10n, score),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: 96,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.backgroundRaised,
                  shape: BoxShape.circle,
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: score.clamp(0, 100) / 100),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.surfaceVariant,
                  color: tone,
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      localizedNumber(l10n, score),
                      style: AppTypography.h1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Challenge extends StatelessWidget {
  const _Challenge({
    required this.icon,
    required this.title,
    required this.description,
    required this.done,
    required this.target,
  });

  final IconData icon;
  final String title;
  final String description;
  final int done;
  final int target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final safeDone = done.clamp(0, target);
    final progress = l10n.planCounts(
      localizedNumber(l10n, safeDone),
      localizedNumber(l10n, target),
    );
    final complete = safeDone >= target;
    return Semantics(
      container: true,
      child: AppSurface(
        radius: 18,
        padding: const EdgeInsets.all(12),
        color: AppColors.background.withValues(alpha: .28),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIconBadge(
              icon: complete ? Icons.check_rounded : icon,
              color: complete ? AppColors.success : AppColors.accentSoft,
              size: 38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(title, style: AppTypography.h3)),
                      if (complete) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: AppPill(
                            label: l10n.challengeComplete,
                            icon: Icons.check_rounded,
                            tone: AppColors.success,
                            filled: true,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(description, style: AppTypography.bodyMedium),
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      progress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: complete
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  AppProgressBar(
                    value: target == 0 ? 0 : safeDone / target,
                    height: 6,
                    color: complete ? AppColors.success : AppColors.accent,
                    semanticsLabel: title,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
