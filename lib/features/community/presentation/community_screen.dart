import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../app/ui/profile_art.dart';
import '../../../app/ui/rank_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../gamification/application/gamification_providers.dart';
import '../../gamification/application/habit_journey_provider.dart';
import '../../gamification/domain/habit_journey.dart';
import '../../localization/application/localized_numbers.dart';
import '../../me/application/profile_customization.dart';
import '../../today/application/today_providers.dart';
import '../application/community_providers.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.communityTitle)),
      body: AppBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                _CommunityHeader(),
                const SizedBox(height: 16),
                const _WeeklyChallengesCard(),
                const SizedBox(height: 16),
                const _LeaderboardCard(weekly: false),
                const SizedBox(height: 12),
                const _LeaderboardCard(weekly: true),
                const SizedBox(height: 16),
                const _PublicProfilePreviewCard(),
                const SizedBox(height: 16),
                const _AppearanceRankConceptCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CommunityHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      gradient: AppGradients.hero,
      borderColor: AppColors.accent.withValues(alpha: .3),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIconBadge(icon: Icons.groups_outlined, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.communityEntry, style: AppTypography.h1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.communityIntro, style: AppTypography.bodyLarge),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppPill(
                label: l10n.communityPreview,
                icon: Icons.visibility_outlined,
                tone: AppColors.accentSoft,
                filled: true,
              ),
              AppPill(
                label: l10n.communityNotConnected,
                icon: Icons.cloud_off_outlined,
                tone: AppColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyChallengesCard extends ConsumerWidget {
  const _WeeklyChallengesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final journey = ref.watch(habitJourneyProvider);
    return AppSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            overline: l10n.communityPreview,
            title: l10n.weeklyChallengesTitle,
          ),
          const SizedBox(height: 6),
          Text(l10n.weeklyChallengesHint, style: AppTypography.bodyMedium),
          const SizedBox(height: 14),
          journey.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: LinearProgressIndicator(),
            ),
            error: (_, _) => AppStatePanel(
              title: l10n.planError,
              icon: Icons.insights_outlined,
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(habitJourneyProvider),
            ),
            data: (value) => Column(
              children: [
                _ChallengeRow(
                  icon: Icons.bolt_rounded,
                  title: l10n.dailyHabitChallenge,
                  description: l10n.dailyHabitChallengeHint,
                  done: value.todayCompleted ? 1 : 0,
                  target: 1,
                ),
                const SizedBox(height: 8),
                _ChallengeRow(
                  icon: Icons.calendar_view_week_rounded,
                  title: l10n.weeklyHabitChallenge,
                  description: l10n.weeklyHabitChallengeHint,
                  done: value.weekDays,
                  target: HabitJourney.weekTarget,
                ),
                const SizedBox(height: 8),
                _ChallengeRow(
                  icon: Icons.calendar_month_rounded,
                  title: l10n.seasonHabitChallenge,
                  description: l10n.seasonHabitChallengeHint,
                  done: value.seasonDays,
                  target: value.season.targetDays,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeRow extends StatelessWidget {
  const _ChallengeRow({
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
    final complete = done >= target;
    final tone = complete ? AppColors.success : AppColors.accentSoft;
    final progress = target == 0 ? 1.0 : (done / target).clamp(0.0, 1.0);
    final progressLabel = l10n.achievementsUnlockedCount(
      localizedNumber(l10n, done > target ? target : done),
      localizedNumber(l10n, target),
    );
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.backgroundRaised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppIconBadge(icon: icon, color: tone, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.h3),
                      const SizedBox(height: 2),
                      Text(description, style: AppTypography.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final largeText =
                    MediaQuery.textScalerOf(context).scale(14) > 18;
                final bar = AppProgressBar(
                  value: progress,
                  height: 6,
                  color: tone,
                  semanticsLabel: progressLabel,
                );
                final pill = complete
                    ? AppPill(
                        label: l10n.challengeComplete,
                        icon: Icons.check_rounded,
                        tone: AppColors.success,
                        filled: true,
                      )
                    : AppPill(label: progressLabel, tone: tone);
                if (largeText || constraints.maxWidth < 280) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [bar, const SizedBox(height: 8), pill],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: bar),
                    const SizedBox(width: 10),
                    pill,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardCard extends ConsumerWidget {
  const _LeaderboardCard({required this.weekly});

  final bool weekly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final totalXp = ref.watch(levelProgressProvider).totalXp;
    final weekXp = ref.watch(weeklyXpProvider).valueOrNull ?? 0;
    if (weekly) {
      return _build(
        context,
        cardKey: const ValueKey('leaderboard-weekly'),
        title: l10n.leaderboardWeeklyTitle,
        hint: l10n.leaderboardWeeklyHint,
        localLabel: l10n.leaderboardYourWeekXp,
        localXp: weekXp,
      );
    }
    return _build(
      context,
      cardKey: const ValueKey('leaderboard-global'),
      title: l10n.leaderboardGlobalTitle,
      hint: l10n.leaderboardGlobalHint,
      localLabel: l10n.leaderboardYourTotalXp,
      localXp: totalXp,
    );
  }

  Widget _build(
    BuildContext context, {
    required Key cardKey,
    required String title,
    required String hint,
    required String localLabel,
    required int localXp,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      key: cardKey,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconBadge(
                icon: weekly ? Icons.date_range_outlined : Icons.public_rounded,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: AppTypography.h2),
                    ),
                    const SizedBox(height: 2),
                    Text(hint, style: AppTypography.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              AppPill(
                label: l10n.communityPreview,
                icon: Icons.visibility_outlined,
              ),
              AppPill(
                label: l10n.communityNotConnected,
                icon: Icons.cloud_off_outlined,
                tone: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppInfoNote(
            message: l10n.leaderboardUnavailable,
            icon: Icons.lock_outline_rounded,
            tone: AppColors.warning,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.backgroundRaised,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const AppIconBadge(
                  icon: Icons.person_outline_rounded,
                  size: 38,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(localLabel, style: AppTypography.bodyMedium),
                ),
                const SizedBox(width: 8),
                Text(
                  localizedNumber(l10n, localXp),
                  style: AppTypography.metric,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PublicProfilePreviewCard extends ConsumerWidget {
  const _PublicProfilePreviewCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider).valueOrNull;
    final name = profile?.displayName?.trim();
    final avatar =
        ref.watch(profileAvatarProvider).valueOrNull ?? ProfileAvatar.star;
    final banner =
        ref.watch(profileBannerProvider).valueOrNull ?? ProfileBanner.aurora;
    final progress = ref.watch(levelProgressProvider);
    final journey = ref.watch(habitJourneyProvider).valueOrNull;
    final streak = ref.watch(streakDaysProvider).valueOrNull ?? 0;
    final displayName = name == null || name.isEmpty
        ? l10n.publicProfileNameFallback
        : name;
    return AppSurface(
      key: const ValueKey('public-profile-preview'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconBadge(icon: Icons.badge_outlined, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.publicProfilePreviewTitle,
                    style: AppTypography.h2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ProfileBannerSurface(
            banner: banner,
            radius: 20,
            padding: const EdgeInsets.all(16),
            scrim: true,
            child: Row(
              children: [
                ProfileAvatarArt(avatar: avatar, size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.h2,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          AppPill(
                            label: l10n.profileLevel(
                              localizedNumber(l10n, progress.level),
                            ),
                            tone: AppColors.accentSoft,
                            filled: true,
                          ),
                          if (journey != null)
                            AppPill(
                              label: rankTierLabel(
                                l10n,
                                rankTierFor(journey.rank),
                              ),
                              icon: Icons.workspace_premium_outlined,
                              tone: rankTierTone(rankTierFor(journey.rank)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (journey != null) ...[
                  const SizedBox(width: 10),
                  RankBadge(
                    tier: rankTierFor(journey.rank),
                    size: 54,
                    glow: true,
                    label: rankTierLabel(l10n, rankTierFor(journey.rank)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppPill(
                label: l10n.profileTotalXp,
                icon: Icons.bolt_rounded,
                tone: AppColors.accentSoft,
              ),
              AppPill(
                label: localizedNumber(l10n, progress.totalXp),
                tone: AppColors.textPrimary,
              ),
              AppPill(
                label: l10n.profileStreak,
                icon: Icons.local_fire_department_rounded,
                tone: AppColors.warning,
              ),
              AppPill(
                label: localizedNumber(l10n, streak),
                tone: AppColors.textPrimary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppInfoNote(
            message: l10n.publicProfilePreviewNote,
            icon: Icons.lock_outline_rounded,
            tone: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _AppearanceRankConceptCard extends StatelessWidget {
  const _AppearanceRankConceptCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      key: const ValueKey('appearance-rank-concept'),
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.warning.withValues(alpha: .26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppIconBadge(
                icon: Icons.block_rounded,
                color: AppColors.warning,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.appearanceRankTitle,
                        style: AppTypography.h2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        AppPill(
                          label: l10n.appearanceRankConcept,
                          icon: Icons.lightbulb_outline_rounded,
                        ),
                        AppPill(
                          label: l10n.communityUnavailable,
                          icon: Icons.lock_outline_rounded,
                          tone: AppColors.warning,
                          filled: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppInfoNote(
            message: l10n.appearanceRankNote,
            icon: Icons.shield_outlined,
            tone: AppColors.success,
          ),
        ],
      ),
    );
  }
}
