import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/face_geometry.dart';
import 'appearance_measurements.dart';
import 'appearance_style_panels.dart';
import 'shape_illustration.dart';

class AppearanceCards extends StatelessWidget {
  const AppearanceCards(this.geometry, {super.key});

  final FaceGeometry geometry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shape = geometry.shape;
    final label = switch (shape) {
      FaceShape.oval => l.faceShapeOval,
      FaceShape.round => l.faceShapeRound,
      FaceShape.square => l.faceShapeSquare,
      FaceShape.oblong => l.faceShapeOblong,
      FaceShape.heart => l.faceShapeHeart,
      FaceShape.diamond => l.faceShapeDiamond,
      FaceShape.uncertain => l.faceShapeUncertain,
    };
    final stacked = MediaQuery.textScalerOf(context).scale(16) > 21;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSurface(
          gradient: AppGradients.hero,
          borderColor: AppColors.accentMediumOpacity,
          padding: const EdgeInsets.all(14),
          child: MergeSemantics(
            child: Flex(
              direction: stacked ? Axis.vertical : Axis.horizontal,
              children: [
                ShapeIllustration(shape),
                const SizedBox(width: 12, height: 8),
                Flexible(
                  flex: stacked ? 0 : 1,
                  child: Column(
                    crossAxisAlignment: stacked
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.appearanceShapeEstimate,
                        style: AppTypography.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(label, style: AppTypography.h1),
                      const SizedBox(height: 8),
                      Text(
                        geometry.coverage == FaceMeasurementCoverage.legacy
                            ? l.appearanceThree
                            : l.appearanceFour,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.accentSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        AppearanceMeasurements(geometry: geometry),
        const SizedBox(height: 22),
        AppearanceStylePanels(key: ValueKey(shape), shape: shape),
        const SizedBox(height: 12),
      ],
    );
  }
}
