import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          const HabitJourneyCard(),
          const SizedBox(height: 16),
          Card(
            child: Padding(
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
                  const SizedBox(height: 16),
                  report.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => Text(l10n.planError),
                    data: (data) => _HabitSummary(report: data),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.photoTimeline),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(photoTimelinePath),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.spa_outlined),
              title: Text(l10n.routineTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(skinRoutinePath),
            ),
          ),
        ],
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
    if (report.planned == 0) return Text(l10n.progressNoHabits);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line(context, l10n.progressCompleted, report.completed),
        _line(context, l10n.progressPlanned, report.planned),
        _line(context, l10n.progressActiveDays, report.activeDays),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: report.completed / report.planned),
        const SizedBox(height: 12),
        Text(l10n.progressNextFocus),
      ],
    );
  }

  Widget _line(BuildContext context, String label, int value) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(
      localizedNumber(AppLocalizations.of(context), value),
      style: Theme.of(context).textTheme.titleMedium,
    ),
  );
}
