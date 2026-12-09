import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../wellbeing/application/wellbeing_providers.dart';
import '../../wellbeing/application/wellbeing_routes.dart';
import '../application/scan_providers.dart';
import '../application/scan_routes.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  Future<void> _dismissCheckIn(WidgetRef ref) async {
    final actions = await ref.read(wellbeingActionsProvider.future);
    await actions.dismissScanCheckIn();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scans = ref.watch(scanHistoryProvider(1));
    final latest = scans.valueOrNull?.items.firstOrNull;
    final checkIn = ref.watch(scanCheckInProvider).valueOrNull ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scan)),
      body: AppBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            if (checkIn)
              AppSurface(
                gradient: AppGradients.surface,
                borderColor: AppColors.warning.withValues(alpha: .34),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppIconBadge(
                          icon: Icons.favorite_border_rounded,
                          color: AppColors.warning,
                          size: 44,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.wellbeingCheckInTitle,
                            style: AppTypography.h2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.wellbeingCheckInBody,
                      style: AppTypography.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        TextButton(
                          onPressed: () => context.push(wellbeingPath),
                          child: Text(l10n.wellbeingLearnMore),
                        ),
                        TextButton(
                          onPressed: () => _dismissCheckIn(ref),
                          child: Text(l10n.wellbeingImOkay),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              AppSurface(
                gradient: AppGradients.hero,
                borderColor: AppColors.accent.withValues(alpha: .32),
                padding: const EdgeInsets.all(22),
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppIconBadge(
                      icon: Icons.center_focus_strong_rounded,
                      size: 54,
                    ),
                    const SizedBox(height: 18),
                    Text(l10n.scanStart, style: AppTypography.h1),
                    const SizedBox(height: 8),
                    Text(l10n.scanIntro, style: AppTypography.bodyLarge),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.push(faceCapturePath),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(l10n.scanStart),
                    ),
                  ],
                ),
              ),
            if (scans.hasError) ...[
              const SizedBox(height: 12),
              AppStatePanel(
                title: l10n.scanStorageError,
                icon: Icons.lock_outline_rounded,
              ),
            ],
            if (latest != null) ...[
              const SizedBox(height: 20),
              AppSurface(
                radius: 20,
                padding: const EdgeInsets.all(14),
                onTap: () => context.pushNamed(
                  faceScanRouteName,
                  pathParameters: {faceScanIdParameter: latest.id},
                ),
                child: Row(
                  children: [
                    const AppIconBadge(icon: Icons.photo_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.scanLatest, style: AppTypography.h3),
                          const SizedBox(height: 2),
                          Text(
                            MaterialLocalizations.of(context)
                                .formatMediumDate(latest.takenAt.toLocal()),
                            style: AppTypography.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textTertiary,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
