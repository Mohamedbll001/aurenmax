import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../application/scan_routes.dart';
import '../domain/face_geometry.dart';

class AppearanceCards extends StatelessWidget {
  const AppearanceCards(this.geometry, {super.key});

  final FaceGeometry geometry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final decimal = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 2;
    final percent = NumberFormat.percentPattern(l10n.localeName);
    final style = _style(l10n, geometry.shape);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSurface(
          gradient: AppGradients.hero,
          borderColor: AppColors.accent.withValues(alpha: .3),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIconBadge(
                    icon: Icons.face_retouching_natural_rounded,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.appearanceShapeEstimate,
                      style: AppTypography.overline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _shapeLabel(l10n, geometry.shape),
                style: AppTypography.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(l10n.appearanceUncertainty, style: AppTypography.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppSurface(
          padding: EdgeInsets.zero,
          radius: 22,
          child: ExpansionTile(
            leading: const AppIconBadge(
              icon: Icons.straighten_rounded,
              size: 38,
            ),
            title: Text(l10n.appearanceGeometry, style: AppTypography.h3),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            shape: const Border(),
            collapsedShape: const Border(),
            children: [
              _Measurement(
                l10n.appearanceHeightRatio,
                decimal.format(geometry.lengthToWidth),
              ),
              _Measurement(
                l10n.appearanceEyeSpacing,
                percent.format(geometry.eyeSpacing),
              ),
              _Measurement(
                l10n.appearanceSideDifference,
                percent.format(geometry.sideDifference),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          icon: Icons.content_cut_rounded,
          title: l10n.appearanceHair,
          child: Text(style.hair, style: AppTypography.bodyLarge),
        ),
        _Panel(
          icon: Icons.face_rounded,
          title: l10n.appearanceBeard,
          child: Text(style.beard, style: AppTypography.bodyLarge),
        ),
        _Panel(
          icon: Icons.visibility_outlined,
          title: l10n.appearanceGlasses,
          child: Text(style.glasses, style: AppTypography.bodyLarge),
        ),
        _Panel(
          icon: Icons.spa_outlined,
          title: l10n.appearanceGrooming,
          child: Text(
            l10n.appearanceGroomingAdvice,
            style: AppTypography.bodyLarge,
          ),
        ),
        AppSurface(
          gradient: AppGradients.surface,
          borderColor: AppColors.accent.withValues(alpha: .3),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIconBadge(
                    icon: Icons.checklist_rounded,
                    color: AppColors.success,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l10n.appearancePlan, style: AppTypography.h2),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(style.focus, style: AppTypography.bodyLarge),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => context.go(appearanceHabitsPath),
                icon: const Icon(Icons.today_outlined),
                label: Text(l10n.appearanceOpenToday),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.icon, required this.title, required this.child});
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppSurface(
        radius: 22,
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIconBadge(icon: icon, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.h3),
                  const SizedBox(height: 6),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Measurement extends StatelessWidget {
  const _Measurement(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.bodyMedium)),
        const SizedBox(width: 12),
        AppPill(label: value, tone: AppColors.accentSoft),
      ],
    ),
  );
}

String _shapeLabel(AppLocalizations l10n, FaceShape shape) => switch (shape) {
  FaceShape.oval => l10n.faceShapeOval,
  FaceShape.round => l10n.faceShapeRound,
  FaceShape.square => l10n.faceShapeSquare,
  FaceShape.oblong => l10n.faceShapeOblong,
  FaceShape.heart => l10n.faceShapeHeart,
  FaceShape.diamond => l10n.faceShapeDiamond,
  FaceShape.uncertain => l10n.faceShapeUncertain,
};

({String hair, String beard, String glasses, String focus}) _style(
  AppLocalizations l10n,
  FaceShape shape,
) => switch (shape) {
  FaceShape.square || FaceShape.diamond => (
    hair: l10n.appearanceHairSoft,
    beard: l10n.appearanceBeardSoft,
    glasses: l10n.appearanceGlassesSoft,
    focus: l10n.appearanceFocusSoft,
  ),
  FaceShape.oblong => (
    hair: l10n.appearanceHairWidth,
    beard: l10n.appearanceBeardWidth,
    glasses: l10n.appearanceGlassesWidth,
    focus: l10n.appearanceFocusWidth,
  ),
  FaceShape.round || FaceShape.heart => (
    hair: l10n.appearanceHairAngles,
    beard: l10n.appearanceBeardAngles,
    glasses: l10n.appearanceGlassesAngles,
    focus: l10n.appearanceFocusAngles,
  ),
  FaceShape.oval || FaceShape.uncertain => (
    hair: l10n.appearanceHairGeneral,
    beard: l10n.appearanceBeardGeneral,
    glasses: l10n.appearanceGlassesGeneral,
    focus: l10n.appearancePlanAdvice,
  ),
};
