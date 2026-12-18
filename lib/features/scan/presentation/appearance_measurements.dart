import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/face_geometry.dart';

class AppearanceMeasurements extends StatelessWidget {
  const AppearanceMeasurements({super.key, required this.geometry});

  final FaceGeometry geometry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final decimal = NumberFormat.decimalPattern(l.localeName)
      ..maximumFractionDigits = 2;
    final percent = NumberFormat.percentPattern(l.localeName);
    final ratio = decimal.format(geometry.lengthToWidth);
    final eyes = percent.format(geometry.eyeSpacing);
    final sides = percent.format(geometry.sideDifference);
    final lower = geometry.lowerContourWidth;
    final legacy = geometry.coverage == FaceMeasurementCoverage.legacy;
    final cards = [
      _Metric(
        l.appearanceRatio,
        l.appearanceMultiplier(ratio),
        l.appearanceRatioHint,
      ),
      _Metric(l.appearanceSpacing, eyes, l.appearanceSpacingHint),
      _Metric(l.appearanceSides, sides, l.appearanceSidesHint),
      _Metric(
        l.appearanceLower,
        lower == null ? null : percent.format(lower),
        l.appearanceLowerHint,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final single =
                constraints.maxWidth <
                276 * MediaQuery.textScalerOf(context).scale(14) / 14;
            return Table(
              defaultVerticalAlignment:
                  TableCellVerticalAlignment.intrinsicHeight,
              columnWidths: single ? null : const {1: FixedColumnWidth(10)},
              children: [
                for (int i = 0; i < cards.length; i += single ? 1 : 2)
                  TableRow(
                    children: [
                      cards[i],
                      if (!single) ...[const SizedBox.shrink(), cards[i + 1]],
                    ],
                  ),
              ],
            );
          },
        ),
        Text(l.appearanceUncertainty, style: AppTypography.bodyMedium),
        const SizedBox(height: 8),
        Text(l.appearanceReportBasis, style: AppTypography.labelSmall),
        const SizedBox(height: 12),
        AppSurface(
          padding: EdgeInsets.zero,
          radius: 18,
          child: ExpansionTile(
            title: Text(l.appearanceGeometry, style: AppTypography.h3),
            shape: const Border(),
            collapsedShape: const Border(),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Detail(l.appearanceHeightRatio, ratio),
              _Detail(
                legacy ? l.appearanceEyeSpacing : l.appearanceEyeCenters,
                eyes,
              ),
              _Detail(l.appearanceSideDifference, sides),
              if (lower != null)
                _Detail(l.appearanceLowerContour, percent.format(lower)),
              Text(
                legacy ? l.appearanceLegacyGeometry : l.appearanceMeasureHint,
                style: AppTypography.bodyMedium,
              ),
              if (!legacy) ...[
                const Divider(height: 24),
                Text(
                  geometry.browToNoseShare == null
                      ? l.appearanceCoveragePartial
                      : l.appearanceCoverageFull,
                  style: AppTypography.bodyMedium,
                ),
              ],
              if (geometry.browToNoseShare case final share?) ...[
                const SizedBox(height: 12),
                // A single stacked bar preserves the order from brow to chin.
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ExcludeSemantics(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 12,
                            child: ColoredBox(
                              color: AppColors.water,
                              child: FractionallySizedBox(
                                alignment: Alignment.topCenter,
                                heightFactor: share,
                                child: const ColoredBox(
                                  color: AppColors.accentSoft,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            _Detail(
                              l.appearanceBrowNoseSpan,
                              percent.format((share * 100).round() / 100),
                            ),
                            _Detail(
                              l.appearanceNoseChinSpan,
                              // Round once so the two displayed parts sum to 100%.
                              percent.format(
                                (100 - (share * 100).round()) / 100,
                              ),
                              tone: AppColors.water,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.appearanceVerticalBasis,
                  style: AppTypography.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.title, this.value, this.hint);

  final String title;
  final String? value;
  final String hint;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppSurface(
        gradient: AppGradients.surface,
        padding: const EdgeInsets.all(12),
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value ?? AppLocalizations.of(context).appearanceMissing,
              style: value == null
                  ? AppTypography.h3
                  : AppTypography.metric.copyWith(color: AppColors.accentSoft),
            ),
            const SizedBox(height: 5),
            Text(
              hint,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value, {this.tone = AppColors.accentSoft});
  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(label, style: AppTypography.bodyMedium),
          Text(value, style: AppTypography.h3.copyWith(color: tone)),
        ],
      ),
    ),
  );
}
