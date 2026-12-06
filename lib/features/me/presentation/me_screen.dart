import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../commercial/application/commercial_routes.dart';
import '../../wellbeing/application/wellbeing_routes.dart';
import '../../trackers/application/trackers_providers.dart';
import '../../trackers/domain/water_logic.dart';
import '../../trackers/presentation/weekly_bars.dart';
import '../../localization/presentation/language_card.dart';
import '../../reminders/presentation/reminders_card.dart';
import 'profile_customization_card.dart';

class MeScreen extends ConsumerStatefulWidget {
  const MeScreen({super.key, required this.onOpenMemories});

  final VoidCallback onOpenMemories;

  @override
  ConsumerState<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends ConsumerState<MeScreen> {
  TimeOfDay _bed = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 0);
  int? _quality;

  Future<void> _pick(bool bed) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: bed ? _bed : _wake,
    );
    if (picked == null) return;
    setState(() => bed ? _bed = picked : _wake = picked);
  }

  Future<void> _save() async {
    final a = await ref.read(trackersActionsProvider.future);
    final ok = await a.saveSleepFromTimes(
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

  Future<void> _changeGoal(int goal, int delta) async {
    final a = await ref.read(trackersActionsProvider.future);
    await a.setWaterGoal(goal + delta);
  }

  Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.all(20),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goal = ref.watch(waterGoalProvider).valueOrNull ?? defaultWaterGoalMl;
    final water = ref.watch(weekWaterProvider).valueOrNull ?? const [];
    final sleep = ref.watch(weekSleepProvider).valueOrNull ?? const [];
    final bedLabel = _bed.format(context);
    final wakeLabel = _wake.format(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.me)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          const ProfileCustomizationCard(),
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: Text(l10n.premiumPreview),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(premiumPreviewPath),
            ),
          ),
          const SizedBox(height: 12),
          _card([
            Text(l10n.water, style: AppTypography.h2),
            const SizedBox(height: 4),
            Text(l10n.week, style: AppTypography.bodyMedium),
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
                  tooltip: l10n.lowerGoal,
                  onPressed: () => _changeGoal(goal, -glassMl),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                IconButton(
                  tooltip: l10n.raiseGoal,
                  onPressed: () => _changeGoal(goal, glassMl),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ]),
          _card([
            Text(l10n.sleep, style: AppTypography.h2),
            const SizedBox(height: 4),
            Text(l10n.week, style: AppTypography.bodyMedium),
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (var q = 1; q <= 5; q++)
                  ChoiceChip(
                    label: Text(localizedNumber(l10n, q)),
                    selected: _quality == q,
                    onSelected: (s) => setState(() => _quality = s ? q : null),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.sleepQuality, style: AppTypography.labelSmall),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _save, child: Text(l10n.saveSleep)),
          ]),
          const RemindersCard(),
          const LanguageCard(),
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.favorite_border),
              title: Text(l10n.wellbeingResources),
              subtitle: Text(l10n.wellbeingResourcesHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(wellbeingPath),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: Text(l10n.coachMemory),
              onTap: widget.onOpenMemories,
            ),
          ),
        ],
      ),
    );
  }
}
