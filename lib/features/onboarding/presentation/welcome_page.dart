import 'package:flutter/material.dart';

import '../../../app/app_brand.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import 'onboarding_page_layout.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingPageLayout(
      title: l10n.welcome,
      subtitle: l10n.welcomeBody,
      buttonLabel: l10n.getStarted,
      onPressed: onNext,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AppBrandMark(size: 84)),
          const SizedBox(height: 28),
          _WelcomeFeature(
            icon: Icons.lock_outline_rounded,
            tone: AppColors.success,
            title: l10n.onboardingPrivateTitle,
            body: l10n.onboardingPrivateBody,
          ),
          const SizedBox(height: 10),
          _WelcomeFeature(
            icon: Icons.checklist_rounded,
            tone: AppColors.accentSoft,
            title: l10n.onboardingHabitsTitle,
            body: l10n.onboardingHabitsBody,
          ),
          const SizedBox(height: 10),
          _WelcomeFeature(
            icon: Icons.trending_up_rounded,
            tone: AppColors.premium,
            title: l10n.onboardingProgressTitle,
            body: l10n.onboardingProgressBody,
          ),
        ],
      ),
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      radius: 20,
      padding: const EdgeInsets.all(14),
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
                const SizedBox(height: 2),
                Text(body, style: AppTypography.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
