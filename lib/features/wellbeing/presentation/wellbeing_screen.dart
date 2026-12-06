import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';

/// Static, local support copy. It is available offline and never sends data.
class WellbeingScreen extends StatelessWidget {
  const WellbeingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.wellbeingResources)),
      body: SafeArea(
        top: false,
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
            Text(l10n.wellbeingResourcesNote, style: AppTypography.labelSmall),
          ],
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
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent),
          const SizedBox(width: 14),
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
    );
  }
}
