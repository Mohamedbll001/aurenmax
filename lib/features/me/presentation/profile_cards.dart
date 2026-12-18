import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';

/// Entry point to the local community preview screen.
class CommunityEntryCard extends StatelessWidget {
  const CommunityEntryCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      radius: 22,
      padding: const EdgeInsets.all(16),
      borderColor: AppColors.accent.withValues(alpha: .24),
      onTap: onTap,
      child: Row(
        children: [
          const AppIconBadge(icon: Icons.groups_outlined, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.communityEntry, style: AppTypography.h3),
                const SizedBox(height: 2),
                Text(l10n.communityEntryHint, style: AppTypography.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

/// Free plan plus a clearly labelled entry to the planned Premium preview.
class MembershipCard extends StatelessWidget {
  const MembershipCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const premium = AppColors.premium;
    return AppSurface(
      radius: 22,
      padding: const EdgeInsets.all(16),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [premium.withValues(alpha: .12), AppColors.surface],
      ),
      borderColor: premium.withValues(alpha: .28),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIconBadge(
            icon: Icons.workspace_premium_outlined,
            color: premium,
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.premiumTitle, style: AppTypography.h3),
                const SizedBox(height: 2),
                Text(l10n.profileFreePlanHint, style: AppTypography.bodyMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    AppPill(
                      label: l10n.premiumFree,
                      icon: Icons.check_circle_outline_rounded,
                      tone: AppColors.success,
                      filled: true,
                    ),
                    AppPill(
                      label: l10n.premiumPlanned,
                      icon: Icons.auto_awesome_rounded,
                      tone: premium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

/// Honest local-privacy summary shown in the profile privacy section.
class ProfilePrivacyCard extends StatelessWidget {
  const ProfilePrivacyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      key: const ValueKey('profile-privacy-card'),
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIconBadge(
                icon: Icons.lock_outline_rounded,
                color: AppColors.success,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.profilePrivacy, style: AppTypography.h2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.profilePrivacyLocal, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}

/// Support and derived-data controls stay reachable offline.
class WellbeingResourcesCard extends StatelessWidget {
  const WellbeingResourcesCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      radius: 20,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          const AppIconBadge(
            icon: Icons.favorite_border_rounded,
            color: AppColors.warning,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.wellbeingResources, style: AppTypography.h3),
                const SizedBox(height: 2),
                Text(
                  l10n.wellbeingResourcesHint,
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

class CoachMemoryCard extends StatelessWidget {
  const CoachMemoryCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      key: const ValueKey('coach-memory-card'),
      radius: 20,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          const AppIconBadge(icon: Icons.bookmark_border_rounded),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.coachMemory, style: AppTypography.h3)),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}
