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
              Text('Water', style: AppTypography.h2),
              const Spacer(),
              Text('$ml / $goal ml', style: AppTypography.bodyMedium),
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
                  child: const Text('+ 250 ml'),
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
                child: const Text('Undo'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
