import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';

import 'achievement_copy.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../application/gamification_providers.dart';
import '../domain/achievement_rules.dart';

/// Streak flame + XP / level bar. Tap opens the achievements sheet.
class ProgressCard extends ConsumerWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final streak = ref.watch(streakDaysProvider).valueOrNull ?? 0;
    final p = ref.watch(levelProgressProvider);

    return AppSurface(
      gradient: AppGradients.hero,
      borderColor: AppColors.accent.withValues(alpha: .3),
      padding: const EdgeInsets.all(20),
      elevated: true,
      onTap: () => showAchievementsSheet(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: Icons.local_fire_department_rounded,
                color: streak > 0 ? AppColors.warning : AppColors.textTertiary,
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.streakDays(streak, localizedNumber(l10n, streak)),
                  style: AppTypography.h2,
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: l10n.achievements,
                child: const ExcludeSemantics(
                  child: AppIconBadge(
                    icon: Icons.emoji_events_outlined,
                    size: 38,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            l10n.xpProgress(
              localizedNumber(l10n, p.totalXp),
              localizedNumber(l10n, p.nextLevelXp),
              localizedNumber(l10n, p.level),
            ),
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 9),
          AppProgressBar(value: p.fraction, height: 9),
        ],
      ),
    );
  }
}

void showAchievementsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _AchievementsSheet(),
  );
}

class _AchievementsSheet extends ConsumerWidget {
  const _AchievementsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unlocked = ref.watch(unlockedAchievementsProvider).valueOrNull ?? {};
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppIconBadge(
                  icon: Icons.emoji_events_outlined,
                  color: AppColors.premium,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Text(l10n.achievements, style: AppTypography.h2),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: achievementCatalog.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final a = achievementCatalog[index];
                  final isUnlocked = unlocked.contains(a.key);
                  final copy = achievementCopy(l10n, a.key);
                  return AppSurface(
                    radius: 18,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    borderColor: isUnlocked
                        ? AppColors.accent.withValues(alpha: .3)
                        : AppColors.border,
                    color: isUnlocked
                        ? AppColors.accentLowOpacity
                        : AppColors.surface,
                    child: Row(
                      children: [
                        AppIconBadge(
                          icon: isUnlocked
                              ? Icons.emoji_events_rounded
                              : Icons.lock_outline_rounded,
                          color: isUnlocked
                              ? AppColors.premium
                              : AppColors.textTertiary,
                          size: 40,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(copy.$1, style: AppTypography.h3),
                              const SizedBox(height: 2),
                              Text(copy.$2, style: AppTypography.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
