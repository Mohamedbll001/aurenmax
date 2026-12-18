import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../gamification/application/gamification_providers.dart';
import '../../gamification/domain/achievement_rules.dart';
import '../../gamification/presentation/achievement_copy.dart';
import '../../gamification/presentation/gamification_widgets.dart';
import '../../localization/application/localized_numbers.dart';

/// Unlocked and locked achievement badges in a compact two-column grid.
class AchievementBadgesCard extends ConsumerWidget {
  const AchievementBadgesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unlocked = ref.watch(unlockedAchievementsProvider).valueOrNull ?? {};
    final total = achievementCatalog.length;
    return AppSurface(
      gradient: AppGradients.surface,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconBadge(
                icon: Icons.emoji_events_outlined,
                color: AppColors.premium,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.achievements, style: AppTypography.h2)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.achievementsUnlockedCount(
                    localizedNumber(l10n, unlocked.length),
                    localizedNumber(l10n, total),
                  ),
                  style: AppTypography.bodyMedium,
                ),
              ),
              const SizedBox(width: 4),
              TextButton(
                key: const ValueKey('achievements-see-all'),
                onPressed: () => showAchievementsSheet(context),
                child: Text(l10n.achievementsShowAll),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AppProgressBar(
            value: total == 0 ? 0 : unlocked.length / total,
            height: 6,
            color: AppColors.premium,
            semanticsLabel: l10n.achievements,
          ),
          const SizedBox(height: 14),
          if (unlocked.isEmpty) ...[
            AppInfoNote(
              message: l10n.achievementsEmpty,
              icon: Icons.emoji_events_outlined,
              tone: AppColors.premium,
            ),
            const SizedBox(height: 10),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final badge in achievementCatalog)
                    SizedBox(
                      width: width < 0 ? 0 : width,
                      child: _AchievementTile(
                        badgeKey: badge.key,
                        unlocked: unlocked.contains(badge.key),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.badgeKey, required this.unlocked});

  final String badgeKey;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = achievementCopy(l10n, badgeKey).$1;
    return Semantics(
      container: true,
      label: title,
      value: unlocked ? l10n.achievementsUnlocked : l10n.achievementsLocked,
      child: ExcludeSemantics(
        child: AppSurface(
          radius: 16,
          padding: const EdgeInsets.all(10),
          color: unlocked
              ? AppColors.premium.withValues(alpha: .07)
              : AppColors.backgroundRaised,
          borderColor: unlocked
              ? AppColors.premium.withValues(alpha: .3)
              : AppColors.border,
          child: Row(
            children: [
              _AchievementMedal(
                badgeKey: badgeKey,
                unlocked: unlocked,
                size: 38,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: unlocked
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Icon(
                      unlocked
                          ? Icons.verified_rounded
                          : Icons.lock_outline_rounded,
                      size: 15,
                      color: unlocked
                          ? AppColors.success
                          : AppColors.textTertiary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementMedal extends StatelessWidget {
  const _AchievementMedal({
    required this.badgeKey,
    required this.unlocked,
    required this.size,
  });

  final String badgeKey;
  final bool unlocked;
  final double size;

  IconData get _icon => switch (badgeKey) {
    'first_step' => Icons.flag_rounded,
    'streak_3' => Icons.local_fire_department_rounded,
    'streak_7' => Icons.whatshot_rounded,
    'streak_30' => Icons.auto_awesome_rounded,
    'tasks_10' => Icons.check_circle_outline_rounded,
    'tasks_50' => Icons.workspace_premium_rounded,
    'perfect_day' => Icons.wb_sunny_rounded,
    'level_5' => Icons.military_tech_rounded,
    _ => Icons.emoji_events_rounded,
  };

  Color get _tone => switch (badgeKey) {
    'first_step' => AppColors.accentSoft,
    'streak_3' => AppColors.warning,
    'streak_7' => const Color(0xFFFF9A62),
    'streak_30' => const Color(0xFFFF8AB8),
    'tasks_10' => AppColors.water,
    'tasks_50' => const Color(0xFF9DB9FF),
    'perfect_day' => AppColors.premium,
    'level_5' => const Color(0xFFC8A6FF),
    _ => AppColors.premium,
  };

  @override
  Widget build(BuildContext context) {
    final tone = unlocked ? _tone : AppColors.textTertiary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: unlocked
              ? [tone.withValues(alpha: .95), tone.withValues(alpha: .38)]
              : [AppColors.surfaceVariant, AppColors.backgroundRaised],
        ),
        border: Border.all(
          color: tone.withValues(alpha: unlocked ? .65 : .28),
          width: 1.5,
        ),
      ),
      child: Icon(
        unlocked ? _icon : Icons.lock_outline_rounded,
        size: size * .5,
        color: unlocked ? const Color(0xFF15101F) : AppColors.textTertiary,
      ),
    );
  }
}
