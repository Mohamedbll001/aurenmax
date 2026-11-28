import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../application/gamification_providers.dart';
import '../domain/achievement_rules.dart';

/// Streak flame + XP / level bar. Tap opens the achievements sheet.
class ProgressCard extends ConsumerWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakDaysProvider).valueOrNull ?? 0;
    final p = ref.watch(levelProgressProvider);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showAchievementsSheet(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: streak > 0
                        ? AppColors.warning
                        : AppColors.textTertiary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    streak == 1 ? '1 day streak' : '$streak day streak',
                    style: AppTypography.h2,
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.emoji_events_outlined,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'XP ${p.totalXp} / ${p.nextLevelXp} · Level ${p.level}',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: p.fraction,
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceVariant,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showAchievementsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    builder: (_) => const _AchievementsSheet(),
  );
}

class _AchievementsSheet extends ConsumerWidget {
  const _AchievementsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(unlockedAchievementsProvider).valueOrNull ?? {};
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Achievements', style: AppTypography.h2),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final a in achievementCatalog)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        unlocked.contains(a.key)
                            ? Icons.emoji_events
                            : Icons.lock_outline,
                        color: unlocked.contains(a.key)
                            ? AppColors.accent
                            : AppColors.textTertiary,
                      ),
                      title: Text(a.title, style: AppTypography.bodyLarge),
                      subtitle: Text(
                        a.description,
                        style: AppTypography.bodyMedium,
                      ),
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
