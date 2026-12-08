import 'package:aurenmax/l10n/app_localizations.dart';
import 'package:aurenmax/features/localization/application/localized_numbers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../application/trackers_providers.dart';
import '../domain/water_logic.dart';

class WaterCard extends ConsumerWidget {
  const WaterCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ml = ref.watch(todayWaterMlProvider).valueOrNull ?? 0;
    final goal = ref.watch(waterGoalProvider).valueOrNull ?? defaultWaterGoalMl;

    return AppSurface(
      gradient: AppGradients.surface,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIconBadge(
                icon: Icons.water_drop_rounded,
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
                    Text(
                      l10n.waterCount(
                        localizedNumber(l10n, ml),
                        localizedNumber(l10n, goal),
                      ),
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppProgressBar(
            value: waterProgress(ml, goal),
            height: 9,
            color: AppColors.water,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final a = await ref.read(trackersActionsProvider.future);
                    await a.addGlass();
                  },
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(l10n.addWater(localizedNumber(l10n, glassMl))),
                ),
              ),
              const SizedBox(width: 10),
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
