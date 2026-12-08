import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../gamification/presentation/habit_journey_card.dart';
import '../../localization/application/localized_numbers.dart';
import '../application/progress_providers.dart';
import '../application/progress_routes.dart';
import '../domain/habit_report.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  ReportPeriod _period = ReportPeriod.week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report = ref.watch(habitReportProvider(_period));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.progress)),
      body: AppBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const HabitJourneyCard(),
            const SizedBox(height: 16),
            AppSurface(
              gradient: AppGradients.surface,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<ReportPeriod>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ReportPeriod.week,
                        label: Text(
                          l10n.progressWeek,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      ButtonSegment(
                        value: ReportPeriod.month,
                        label: Text(
                          l10n.progressMonth,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    selected: {_period},
                    onSelectionChanged: (value) =>
                        setState(() => _period = value.single),
                  ),
                  const SizedBox(height: 18),
                  report.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, _) => _InlineError(text: l10n.planError),
                    data: (data) => _HabitSummary(report: data),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppSurface(
              radius: 20,
              padding: const EdgeInsets.all(16),
              onTap: () => context.push(photoTimelinePath),
              child: Row(
                children: [
                  const AppIconBadge(icon: Icons.photo_library_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l10n.photoTimeline, style: AppTypography.h3),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            AppSurface(
              radius: 20,
              padding: const EdgeInsets.all(16),
              onTap: () => context.push(skinRoutinePath),
              child: Row(
                children: [
                  const AppIconBadge(
                    icon: Icons.spa_outlined,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l10n.routineTitle, style: AppTypography.h3),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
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

class _HabitSummary extends StatelessWidget {
  const _HabitSummary({required this.report});
  final HabitReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (report.planned == 0) {
      return _InlineError(
        text: l10n.progressNoHabits,
        icon: Icons.insights_outlined,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: l10n.progressCompleted,
                value: report.completed,
                tone: AppColors.success,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(label: l10n.progressPlanned, value: report.planned),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(
                label: l10n.progressActiveDays,
                value: report.activeDays,
                tone: AppColors.accentSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Icon(
              Icons.track_changes_rounded,
              size: 18,
              color: AppColors.accentSoft,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l10n.progressNextFocus, style: AppTypography.h3),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AppProgressBar(value: report.completed / report.planned),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.tone = AppColors.textPrimary,
  });

  final String label;
  final int value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSurface(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      color: AppColors.backgroundRaised,
      child: AppMetric(
        label: label,
        value: localizedNumber(l10n, value),
        tone: tone,
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({
    required this.text,
    this.icon = Icons.error_outline_rounded,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accentSoft, size: 22),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppTypography.bodyMedium)),
      ],
    );
  }
}
