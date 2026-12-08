import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_brand.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../core/database/app_database.dart';
import '../../gamification/application/gamification_providers.dart';
import '../../gamification/presentation/achievement_copy.dart';
import '../../gamification/presentation/gamification_widgets.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../../trackers/presentation/water_card.dart';
import '../application/today_providers.dart';
import 'task_copy.dart';
import 'today_cards.dart';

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
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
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
        titleSpacing: 20,
        title: Row(
          children: [
            const AppBrandMark(size: 34),
            const SizedBox(width: 12),
            Flexible(child: Text(l10n.today)),
          ],
        ),
      ),
      body: AppBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(greeting, style: AppTypography.h1),
            const SizedBox(height: 20),
            const ProgressCard(),
            const SizedBox(height: 12),
            const WaterCard(),
            const SizedBox(height: 24),
            AppSectionHeader(overline: l10n.today, title: l10n.dailyPlan),
            const SizedBox(height: 12),
            ...tasks.when(
              loading: () => [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: l10n.dailyPlan,
                    ),
                  ),
                ),
              ],
              error: (_, _) => [
                AppStatePanel(
                  title: l10n.planError,
                  icon: Icons.wifi_off_rounded,
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(todayTasksProvider),
                ),
              ],
              data: (list) => [
                TodayPlanSummary(
                  done: list.where((task) => task.done).length,
                  total: list.length,
                ),
                const SizedBox(height: 12),
                for (final task in list)
                  TodayTaskRow(task: task, onTap: () => _openDetail(task)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
