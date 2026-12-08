import 'package:aurenmax/l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import 'package:aurenmax/app/theme/app_colors.dart';
import 'package:aurenmax/app/theme/app_typography.dart';
import 'package:aurenmax/app/ui/app_components.dart';

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.previewTheme),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: AppBackdrop(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection(l10n.previewTypography, [
                _buildTextSample(
                  l10n.previewH1,
                  AppTypography.h1,
                  l10n.previewCoach,
                ),
                _buildTextSample(
                  l10n.previewH2,
                  AppTypography.h2,
                  l10n.previewFocus,
                ),
                _buildTextSample(
                  l10n.previewLarge,
                  AppTypography.bodyLarge,
                  l10n.previewReading,
                ),
                _buildTextSample(
                  l10n.previewMedium,
                  AppTypography.bodyMedium,
                  l10n.previewSecondary,
                ),
                _buildTextSample(
                  l10n.previewSmall,
                  AppTypography.labelSmall,
                  l10n.previewMetric,
                ),
              ]),
              const SizedBox(height: 32),
              _buildSection(l10n.previewColors, [
                _buildColorChip(l10n.previewAccent, AppColors.accent),
                _buildColorChip(l10n.previewBackground, AppColors.background),
                _buildColorChip(l10n.previewSurface, AppColors.surface),
                _buildColorChip(l10n.previewVariant, AppColors.surfaceVariant),
                _buildColorChip(l10n.previewSuccess, AppColors.success),
                _buildColorChip(l10n.previewWarning, AppColors.warning),
                _buildColorChip(l10n.previewError, AppColors.error),
              ]),
              const SizedBox(height: 32),
              _buildSection(l10n.previewComponents, [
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
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  child: Text(l10n.previewAction),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.h2),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildTextSample(String label, TextStyle style, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSmall),
          Text(text, style: style),
        ],
      ),
    );
  }

  Widget _buildColorChip(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textTertiary.withValues(alpha: 0.5),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(label, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}
