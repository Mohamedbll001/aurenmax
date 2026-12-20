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
import '../../localization/application/localized_numbers.dart';
import '../../today/application/today_providers.dart';
import '../application/profile_customization.dart';
import 'profile_edit_sheet.dart';

/// Profile hero: banner, painted avatar, display name, XP and key metrics.
class ProfileCustomizationCard extends ConsumerWidget {
  const ProfileCustomizationCard({super.key});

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
    final streak = ref.watch(streakDaysProvider).valueOrNull ?? 0;
    final rank = ref.watch(rankProgressProvider).valueOrNull?.rank;
    final tier = rank == null ? null : rankTierFor(rank);
    final xpLabel = l10n.xpProgress(
      localizedNumber(l10n, progress.totalXp),
      localizedNumber(l10n, progress.nextLevelXp),
      localizedNumber(l10n, progress.level),
    );
    final displayName = name == null || name.isEmpty
        ? l10n.publicProfileNameFallback
        : name;

    return ProfileBannerSurface(
      banner: banner,
      radius: 26,
      padding: const EdgeInsets.all(18),
      scrim: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileAvatarArt(avatar: avatar, size: 68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.h1.copyWith(fontSize: 24),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        AppPill(
                          label: l10n.profileLevel(
                            localizedNumber(l10n, progress.level),
                          ),
                          icon: Icons.military_tech_outlined,
                          tone: AppColors.accentSoft,
                          filled: true,
                        ),
                        AppPill(
                          label: l10n.premiumFree,
                          icon: Icons.verified_user_outlined,
                          tone: AppColors.success,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: const ValueKey('profile-edit'),
                tooltip: l10n.profileEdit,
                onPressed: () => showProfileEditSheet(
                  context,
                  name: name,
                  avatar: avatar,
                  banner: banner,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.background.withValues(alpha: .4),
                  foregroundColor: AppColors.textPrimary,
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            xpLabel,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          AppProgressBar(
            value: progress.fraction,
            height: 9,
            semanticsLabel: xpLabel,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: l10n.profileLevelLabel,
                  value: localizedNumber(l10n, progress.level),
                  icon: Icons.stairs_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  label: l10n.profileTotalXp,
                  value: localizedNumber(l10n, progress.totalXp),
                  icon: Icons.bolt_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: l10n.profileRank,
                  value: tier == null ? '' : rankTierLabel(l10n, tier),
                  tier: tier,
                  icon: Icons.workspace_premium_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  label: l10n.profileStreak,
                  value: localizedNumber(l10n, streak),
                  icon: Icons.local_fire_department_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.icon,
    this.tier,
  });

  final String label;
  final String value;
  final IconData icon;
  final RankBadgeTier? tier;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: .36),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (tier case final rankTier?)
                  RankBadge(tier: rankTier, size: 18)
                else
                  Icon(icon, size: 15, color: AppColors.accentSoft),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.h3.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
