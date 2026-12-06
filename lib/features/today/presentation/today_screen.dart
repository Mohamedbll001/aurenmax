import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_brand.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/database/app_database.dart';
import '../../gamification/application/gamification_providers.dart';
import '../../gamification/presentation/achievement_copy.dart';
import '../../gamification/presentation/gamification_widgets.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../../trackers/presentation/water_card.dart';
import '../application/today_providers.dart';
import 'task_copy.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // New day while the app was in the background: rebuild the plan.
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(todayKeyProvider);
    }
  }

  Future<void> _setDone(String taskKey, bool done) async {
    final service = await ref.read(gamificationServiceProvider.future);
    final date = ref.read(todayKeyProvider);
    if (!done) {
      await service.uncompleteTask(date, taskKey);
      return;
    }
    final r = await service.completeTask(date, taskKey);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final parts = <String>[
      if (r.xpGained > 0) l10n.earnedXp(localizedNumber(l10n, r.xpGained)),
      if (r.leveledUp) l10n.newLevel(localizedNumber(l10n, r.level)),
      for (final key in r.unlocked)
        l10n.achievementAward(achievementCopy(l10n, key).$1),
    ];
    if (parts.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(parts.join(l10n.summarySeparator))),
      );
  }

  void _openDetail(DailyTask task) {
    final l10n = AppLocalizations.of(context);
    final (title, details) = taskCopy(l10n, task.taskKey);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.h2),
              const SizedBox(height: 8),
              Text(details, style: AppTypography.bodyMedium),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _setDone(task.taskKey, !task.done);
                  },
                  child: Text(task.done ? l10n.markPending : l10n.markDone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting(AppLocalizations l10n, int hour) {
    if (hour < 12) return l10n.goodMorning;
    if (hour < 18) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(todayTasksProvider);
    final name = ref.watch(profileProvider).valueOrNull?.displayName;
    final hour = ref.watch(clockProvider)().hour;
    final greeting = name == null || name.isEmpty
        ? _greeting(l10n, hour)
        : l10n.namedGreeting(_greeting(l10n, hour), name);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            const AppBrandMark(size: 32),
            const SizedBox(width: 12),
            Flexible(child: Text(l10n.today)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Text(greeting, style: AppTypography.h1),
          const SizedBox(height: 20),
          const ProgressCard(),
          const SizedBox(height: 12),
          const WaterCard(),
          const SizedBox(height: 20),
          ...tasks.when(
            loading: () => const [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (_, _) => [Center(child: Text(l10n.planError))],
            data: (list) => [
              _SummaryCard(
                done: list.where((task) => task.done).length,
                total: list.length,
              ),
              const SizedBox(height: 12),
              for (final task in list)
                _TaskRow(task: task, onTap: () => _openDetail(task)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int done;
  final int total;

  const _SummaryCard({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = total == 0 ? 0.0 : done / total;
    final finished = total > 0 && done == total;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 400),
              builder: (context, v, _) => CircularProgressIndicator(
                value: v,
                strokeWidth: 8,
                backgroundColor: AppColors.surfaceVariant,
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.planCounts(
                    localizedNumber(l10n, done),
                    localizedNumber(l10n, total),
                  ),
                  style: AppTypography.h2,
                ),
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

class _TaskRow extends StatelessWidget {
  final DailyTask task;
  final VoidCallback onTap;

  const _TaskRow({required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = taskCopy(l10n, task.taskKey).$1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Icon(
                  task.done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: task.done ? AppColors.accent : AppColors.textTertiary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.bodyLarge.copyWith(
                      color: task.done
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
