import 'package:flutter/material.dart';

import 'package:aurenmax/app/theme/app_colors.dart';
import 'package:aurenmax/app/theme/app_typography.dart';

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Preview'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection('Typography', [
              _buildTextSample('H1 (28px)', AppTypography.h1, 'AurenMax Coach'),
              _buildTextSample(
                'H2 (20px)',
                AppTypography.h2,
                'Your Daily Focus',
              ),
              _buildTextSample(
                'Body Large (16px)',
                AppTypography.bodyLarge,
                'This is how the primary reading text looks in the app.',
              ),
              _buildTextSample(
                'Body Medium (14px)',
                AppTypography.bodyMedium,
                'Secondary text used for hints and descriptions.',
              ),
              _buildTextSample(
                'Label Small (12px)',
                AppTypography.labelSmall,
                'METRIC LABEL',
              ),
            ]),
            const SizedBox(height: 32),
            _buildSection('Colors', [
              _buildColorChip('Accent (Electric Violet)', AppColors.accent),
              _buildColorChip('Background', AppColors.background),
              _buildColorChip('Surface', AppColors.surface),
              _buildColorChip('Surface Variant', AppColors.surfaceVariant),
              _buildColorChip('Success', AppColors.success),
              _buildColorChip('Warning', AppColors.warning),
              _buildColorChip('Error', AppColors.error),
            ]),
            const SizedBox(height: 32),
            _buildSection('Components', [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Card Component',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Using surface color and 24px corners.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {},
                child: const Text('Primary Action Button'),
              ),
            ]),
          ],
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
