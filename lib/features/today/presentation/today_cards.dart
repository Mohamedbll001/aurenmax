import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../core/database/app_database.dart';
import 'task_copy.dart';

/// Daily completion ring and plan copy.
class TodayPlanSummary extends StatelessWidget {
  const TodayPlanSummary({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = total == 0 ? 0.0 : done / total;
    final finished = total > 0 && done == total;
    final counts = l10n.planCounts(
      localizedNumber(l10n, done),
      localizedNumber(l10n, total),
    );
    return AppSurface(
      gradient: AppGradients.surface,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          _PlanRing(value: value, label: counts, complete: finished),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(counts, style: AppTypography.h2),
                const SizedBox(height: 4),
                Text(
                  finished ? l10n.planComplete : l10n.taskDetailsHint,
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanRing extends StatelessWidget {
  const _PlanRing({
    required this.value,
    required this.label,
    required this.complete,
  });

  final double value;
  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: 76,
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
                tween: Tween(begin: 0, end: value.clamp(0, 1)),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                builder: (context, animated, _) => CircularProgressIndicator(
                  value: animated,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.surfaceVariant,
                  color: complete ? AppColors.success : AppColors.accent,
                ),
              ),
              Center(
                child: Icon(
                  complete ? Icons.check_rounded : Icons.track_changes_rounded,
                  color: complete ? AppColors.success : AppColors.accentSoft,
                  size: 27,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable task row with a clear completion state.
class TodayTaskRow extends StatelessWidget {
  const TodayTaskRow({super.key, required this.task, required this.onTap});

  final DailyTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = taskCopy(l10n, task.taskKey).$1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        checked: task.done,
        label: title,
        onTap: onTap,
        child: ExcludeSemantics(
          child: AppSurface(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            color: task.done
                ? AppColors.surface.withValues(alpha: .72)
                : AppColors.surface,
            borderColor: task.done
                ? AppColors.success.withValues(alpha: .24)
                : AppColors.border,
            onTap: onTap,
            child: Row(
              children: [
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: task.done
                        ? AppColors.success.withValues(alpha: .16)
                        : AppColors.backgroundRaised,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: task.done
                          ? AppColors.success.withValues(alpha: .42)
                          : AppColors.border,
                    ),
                  ),
                  child: Icon(
                    task.done ? Icons.check_rounded : Icons.circle_outlined,
                    size: 19,
                    color: task.done
                        ? AppColors.success
                        : AppColors.textTertiary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.bodyLarge.copyWith(
                      color: task.done
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.textTertiary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
