import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';

/// One styling idea from the private appearance report.
class AppearanceStylePanel extends StatelessWidget {
  const AppearanceStylePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.tone = AppColors.accentSoft,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppSurface(
        radius: 22,
        padding: const EdgeInsets.all(18),
        borderColor: tone.withValues(alpha: .18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIconBadge(icon: icon, color: tone, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.h3),
                  const SizedBox(height: 6),
                  Text(body, style: AppTypography.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
