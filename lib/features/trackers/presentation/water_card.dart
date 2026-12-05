import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../application/trackers_providers.dart';
import '../domain/water_logic.dart';

class WaterCard extends ConsumerWidget {
  const WaterCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ml = ref.watch(todayWaterMlProvider).valueOrNull ?? 0;
    final goal = ref.watch(waterGoalProvider).valueOrNull ?? defaultWaterGoalMl;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, color: AppColors.accent),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.water, style: AppTypography.h2)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.waterCount(
                    localizedNumber(l10n, ml),
                    localizedNumber(l10n, goal),
                  ),
                  style: AppTypography.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: waterProgress(ml, goal),
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final a = await ref.read(trackersActionsProvider.future);
                    await a.addGlass();
                  },
                  child: Text(l10n.addWater(localizedNumber(l10n, glassMl))),
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: ml == 0
                    ? null
                    : () async {
                        final a = await ref.read(
                          trackersActionsProvider.future,
                        );
                        await a.undoGlass();
                      },
                child: Text(l10n.undo),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
