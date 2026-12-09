import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/face_geometry.dart';

/// Optional measurement details. Kept separate from the summary copy so the
/// main report stays readable at large text sizes.
class AppearanceMeasurements extends StatelessWidget {
  const AppearanceMeasurements({super.key, required this.geometry});

  final FaceGeometry geometry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final decimal = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 2;
    final percent = NumberFormat.percentPattern(l10n.localeName);
    return AppSurface(
      padding: EdgeInsets.zero,
      radius: 22,
      child: ExpansionTile(
        leading: const AppIconBadge(icon: Icons.straighten_rounded, size: 38),
        title: Text(l10n.appearanceGeometry, style: AppTypography.h3),
        shape: const Border(),
        collapsedShape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          AppInfoNote(
            message: l10n.appearanceMeasureHint,
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 8),
          _Measurement(
            l10n.appearanceHeightRatio,
            decimal.format(geometry.lengthToWidth),
          ),
          _Measurement(
            geometry.coverage == FaceMeasurementCoverage.legacy
                ? l10n.appearanceEyeSpacing
                : l10n.appearanceEyeCenters,
            percent.format(geometry.eyeSpacing),
          ),
          _Measurement(
            l10n.appearanceSideDifference,
            percent.format(geometry.sideDifference),
          ),
          if (geometry.lowerContourWidth case final width?)
            _Measurement(l10n.appearanceLowerContour, percent.format(width)),
          if (geometry.browToNoseShare case final share?) ...[
            _Measurement(l10n.appearanceBrowNoseSpan, percent.format(share)),
            _Measurement(
              l10n.appearanceNoseChinSpan,
              percent.format(1 - share),
            ),
            Text(l10n.appearanceVerticalBasis, style: AppTypography.bodyMedium),
            const SizedBox(height: 8),
          ],
          Text(switch (geometry.coverage) {
            FaceMeasurementCoverage.legacy => l10n.appearanceLegacyGeometry,
            FaceMeasurementCoverage.contourAndEyes =>
              l10n.appearanceCoveragePartial,
            FaceMeasurementCoverage.verticalLandmarks =>
              l10n.appearanceCoverageFull,
          }, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}

class _Measurement extends StatelessWidget {
  const _Measurement(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label, style: AppTypography.bodyMedium)),
            const SizedBox(width: 12),
            AppPill(label: value, tone: AppColors.accentSoft),
          ],
        ),
      ),
    );
  }
}
