import 'package:aurenmax/l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import 'package:aurenmax/app/theme/app_colors.dart';
import 'package:aurenmax/app/theme/app_typography.dart';
import 'package:aurenmax/app/ui/app_components.dart';

/// Internal design-system showcase. Reached from developer tooling only.
class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.previewTheme)),
      body: AppBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            _Section(
              title: l10n.previewTypography,
              child: AppSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _TextSample(
                      label: l10n.previewH1,
                      style: AppTypography.h1,
                      text: l10n.previewCoach,
                    ),
                    _TextSample(
                      label: l10n.previewH2,
                      style: AppTypography.h2,
                      text: l10n.previewFocus,
                    ),
                    _TextSample(
                      label: l10n.previewLarge,
                      style: AppTypography.bodyLarge,
                      text: l10n.previewReading,
                    ),
                    _TextSample(
                      label: l10n.previewMedium,
                      style: AppTypography.bodyMedium,
                      text: l10n.previewSecondary,
                    ),
                    _TextSample(
                      label: l10n.previewSmall,
                      style: AppTypography.labelSmall,
                      text: l10n.previewMetric,
                      last: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            _Section(
              title: l10n.previewColors,
              child: AppSurface(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _ColorTile(l10n.previewAccent, AppColors.accent),
                    _ColorTile(l10n.previewBackground, AppColors.background),
                    _ColorTile(l10n.previewSurface, AppColors.surface),
                    _ColorTile(l10n.previewVariant, AppColors.surfaceVariant),
                    _ColorTile(l10n.previewSuccess, AppColors.success),
                    _ColorTile(l10n.previewWarning, AppColors.warning),
                    _ColorTile(l10n.previewError, AppColors.error),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            _Section(
              title: l10n.previewComponents,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSurface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.previewCard,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.previewCorners,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {},
                    child: Text(l10n.previewAction),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () {},
                    child: Text(l10n.previewAction),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: () {}, child: Text(l10n.previewAction)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppPill(
                        label: l10n.previewAccent,
                        icon: Icons.auto_awesome_rounded,
                        filled: true,
                      ),
                      AppPill(
                        label: l10n.previewWarning,
                        icon: Icons.schedule_rounded,
                        tone: AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppProgressBar(
                    value: .68,
                    semanticsLabel: l10n.previewComponents,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: title),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _TextSample extends StatelessWidget {
  const _TextSample({
    required this.label,
    required this.style,
    required this.text,
    this.last = false,
  });

  final String label;
  final TextStyle style;
  final String text;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.labelSmall),
              const SizedBox(height: 2),
              Text(text, style: style),
            ],
          ),
        ),
        if (!last) const Divider(indent: 18, endIndent: 18),
      ],
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      child: Container(
        width: 142,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.backgroundRaised,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: AppColors.textTertiary.withValues(alpha: .45),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
