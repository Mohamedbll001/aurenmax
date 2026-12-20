import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../../trackers/application/trackers_providers.dart';
import '../../trackers/domain/water_logic.dart';
import '../../trackers/presentation/weekly_bars.dart';

/// Weekly water overview and the daily goal stepper (moved from the old Me tab).
class WaterGoalCard extends ConsumerWidget {
  const WaterGoalCard({super.key});

  Future<void> _changeGoal(WidgetRef ref, int goal, int delta) async {
    final actions = await ref.read(trackersActionsProvider.future);
    await actions.setWaterGoal(goal + delta);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final goal = ref.watch(waterGoalProvider).valueOrNull ?? defaultWaterGoalMl;
    final water = ref.watch(weekWaterProvider).valueOrNull ?? const [];
    return AppSurface(
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIconBadge(
                icon: Icons.water_drop_outlined,
                color: AppColors.water,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.water, style: AppTypography.h2),
                    const SizedBox(height: 2),
                    Text(l10n.week, style: AppTypography.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          WeeklyBars(data: water, goal: goal),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.waterGoal(localizedNumber(l10n, goal)),
                  style: AppTypography.bodyLarge,
                ),
              ),
              IconButton(
                key: const ValueKey('water-goal-lower'),
                tooltip: l10n.lowerGoal,
                onPressed: () => _changeGoal(ref, goal, -glassMl),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              IconButton(
                key: const ValueKey('water-goal-raise'),
                tooltip: l10n.raiseGoal,
                onPressed: () => _changeGoal(ref, goal, glassMl),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Weekly sleep overview with the existing bedtime, wake and quality controls.
class SleepTrackerCard extends ConsumerStatefulWidget {
  const SleepTrackerCard({super.key});

  @override
  ConsumerState<SleepTrackerCard> createState() => _SleepTrackerCardState();
}

class _SleepTrackerCardState extends ConsumerState<SleepTrackerCard> {
  TimeOfDay _bed = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 0);
  int? _quality;

  Future<void> _pick(bool bed) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: bed ? _bed : _wake,
    );
    if (picked == null || !mounted) return;
    setState(() => bed ? _bed = picked : _wake = picked);
  }

  Future<void> _save() async {
    final actions = await ref.read(trackersActionsProvider.future);
    final ok = await actions.saveSleepFromTimes(
      bedHour: _bed.hour,
      bedMinute: _bed.minute,
      wakeHour: _wake.hour,
      wakeMinute: _wake.minute,
      quality: _quality,
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? l10n.sleepSaved : l10n.sleepTimesError)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sleep = ref.watch(weekSleepProvider).valueOrNull ?? const [];
    final bedLabel = _bed.format(context);
    final wakeLabel = _wake.format(context);
    return AppSurface(
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIconBadge(
                icon: Icons.bedtime_outlined,
                color: AppColors.accentSoft,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.sleep, style: AppTypography.h2),
                    const SizedBox(height: 2),
                    Text(l10n.week, style: AppTypography.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          WeeklyBars(data: sleep, goal: 8 * 60),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pick(true),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l10n.bedtime(bedLabel)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pick(false),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l10n.wake(wakeLabel)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(l10n.sleepQuality, style: AppTypography.labelSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var q = 1; q <= 5; q++)
                ChoiceChip(
                  label: Text(localizedNumber(l10n, q)),
                  selected: _quality == q,
                  onSelected: (s) => setState(() => _quality = s ? q : null),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _save, child: Text(l10n.saveSleep)),
        ],
      ),
    );
  }
}
