import 'package:flutter/material.dart';

import '../../../app/theme/app_typography.dart';

/// Shared layout: scrollable content + one big button at the bottom.
class OnboardingPageLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? child;
  final String buttonLabel;
  final VoidCallback? onPressed;

  const OnboardingPageLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.h1),
                const SizedBox(height: 8),
                Text(subtitle, style: AppTypography.bodyMedium),
                if (child != null) ...[const SizedBox(height: 24), child!],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(onPressed: onPressed, child: Text(buttonLabel)),
        ),
      ],
    );
  }
}
