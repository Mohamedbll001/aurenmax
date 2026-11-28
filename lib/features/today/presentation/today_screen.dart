import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/database/app_database.dart';
import '../../gamification/application/gamification_providers.dart';
import '../../gamification/domain/achievement_rules.dart';
import '../../gamification/presentation/gamification_widgets.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../../trackers/presentation/water_card.dart';
import '../application/today_providers.dart';
import '../domain/plan_templates.dart';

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
    final parts = <String>[
      if (r.xpGained > 0) '+${r.xpGained} XP',
      if (r.leveledUp) 'Level ${r.level}!',
      for (final key in r.unlocked)
        'Achievement: ${achievementCatalog.firstWhere((a) => a.key == key).title}',
    ];
    if (parts.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(parts.join('  ·  '))));
  }

  void _openDetail(DailyTask task) {
    final template = planTemplatesByKey[task.taskKey];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(template?.title ?? task.taskKey, style: AppTypography.h2),
              const SizedBox(height: 8),
              Text(template?.why ?? '', style: AppTypography.bodyMedium),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _setDone(task.taskKey, !task.done);
                  },
                  child: Text(task.done ? 'Mark as not done' : 'Mark done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(todayTasksProvider);
    final name = ref.watch(profileProvider).valueOrNull?.displayName;
    final hour = ref.watch(clockProvider)().hour;
    final greeting = name == null || name.isEmpty
        ? _greeting(hour)
        : '${_greeting(hour)}, $name';

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: tasks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (list) {
          final done = list.where((t) => t.done).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              Text(greeting, style: AppTypography.h1),
              const SizedBox(height: 16),
              const ProgressCard(),
              const SizedBox(height: 12),
              const WaterCard(),
              const SizedBox(height: 12),
              _SummaryCard(done: done, total: list.length),
              const SizedBox(height: 16),
              for (final task in list)
                _TaskRow(task: task, onTap: () => _openDetail(task)),
            ],
          );
        },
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
                Text('$done of $total done', style: AppTypography.h2),
                const SizedBox(height: 4),
                Text(
                  finished
                      ? 'All done for today. Nice work.'
                      : 'Tap a task to see why it matters.',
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
    final title = planTemplatesByKey[task.taskKey]?.title ?? task.taskKey;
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
