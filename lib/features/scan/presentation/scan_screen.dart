import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    final scans = ref.watch(savedScansProvider);
    final latest = scans.valueOrNull?.firstOrNull;
    final checkIn = ref.watch(scanCheckInProvider).valueOrNull ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scan)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          if (checkIn)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.favorite_border,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.wellbeingCheckInTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.wellbeingCheckInBody),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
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
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.center_focus_weak,
                      size: 36,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.scanStart,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.scanIntro),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.push(faceCapturePath),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(l10n.scanStart),
                    ),
                  ],
                ),
              ),
            ),
          if (scans.hasError) Text(l10n.scanStorageError),
          if (latest != null)
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: Text(l10n.scanLatest),
              subtitle: Text(
                MaterialLocalizations.of(context)
                    .formatMediumDate(latest.takenAt.toLocal()),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.pushNamed(
                faceScanRouteName,
                pathParameters: {faceScanIdParameter: latest.id},
              ),
            ),
        ],
      ),
    );
  }
}
