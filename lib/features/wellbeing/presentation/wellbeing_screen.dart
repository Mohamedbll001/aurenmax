import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../application/wellbeing_providers.dart';

/// Static, local support copy plus controls for derived wellbeing records.
/// The support content is available offline and never sends data.
class WellbeingScreen extends ConsumerStatefulWidget {
  const WellbeingScreen({super.key});

  @override
  ConsumerState<WellbeingScreen> createState() => _WellbeingScreenState();
}

class _WellbeingScreenState extends ConsumerState<WellbeingScreen> {
  bool _deleting = false;

  Future<void> _deleteHistory() async {
    if (_deleting) return;
    setState(() => _deleting = true);
    final l10n = AppLocalizations.of(context);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(l10n.wellbeingDeleteHistory),
          content: Text(l10n.wellbeingDeleteHistoryConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final actions = await ref.read(wellbeingActionsProvider.future);
      await actions.deleteAll();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.wellbeingDeleteHistoryDone)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.wellbeingDeleteHistoryError)));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.wellbeingResources)),
      body: SafeArea(
        top: false,
        child: AppBackdrop(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(l10n.wellbeingIntro, style: AppTypography.bodyLarge),
              const SizedBox(height: 16),
              _SupportCard(
                icon: Icons.emergency_outlined,
                title: l10n.wellbeingEmergencyTitle,
                body: l10n.wellbeingEmergencyBody,
              ),
              _SupportCard(
                icon: Icons.people_outline,
                title: l10n.wellbeingTrustedTitle,
                body: l10n.wellbeingTrustedBody,
              ),
              _SupportCard(
                icon: Icons.medical_services_outlined,
                title: l10n.wellbeingProfessionalTitle,
                body: l10n.wellbeingProfessionalBody,
              ),
              _SupportCard(
                icon: Icons.restaurant_outlined,
                title: l10n.wellbeingFoodTitle,
                body: l10n.wellbeingFoodBody,
              ),
              _SupportCard(
                icon: Icons.self_improvement_outlined,
                title: l10n.wellbeingEverydayTitle,
                body: l10n.wellbeingEverydayBody,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.wellbeingResourcesNote,
                style: AppTypography.labelSmall,
              ),
              const SizedBox(height: 20),
              AppSurface(
                radius: 22,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppIconBadge(
                          icon: Icons.history_outlined,
                          size: 42,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.wellbeingHistoryTitle,
                            style: AppTypography.h2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.wellbeingHistoryBody,
                      style: AppTypography.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.wellbeingRetentionNote,
                      style: AppTypography.labelSmall,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _deleting ? null : _deleteHistory,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.wellbeingDeleteHistory),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppSurface(
        radius: 22,
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIconBadge(icon: icon, color: AppColors.accentSoft, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.h2),
                  const SizedBox(height: 6),
                  Text(body, style: AppTypography.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
