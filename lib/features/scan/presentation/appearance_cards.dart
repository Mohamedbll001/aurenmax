import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/application/progress_routes.dart';
import '../application/scan_routes.dart';
import '../domain/face_geometry.dart';
import 'appearance_measurements.dart';
import 'appearance_style_panels.dart';

class AppearanceCards extends StatefulWidget {
  const AppearanceCards(this.geometry, {super.key});

  final FaceGeometry geometry;

  @override
  State<AppearanceCards> createState() => _AppearanceCardsState();
}

enum _AppearanceFocus { hair, beard, glasses, grooming, skincare }

class _AppearanceCardsState extends State<AppearanceCards> {
  _AppearanceFocus? _focus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final geometry = widget.geometry;
    final style = _style(l10n, geometry.shape);
    final focuses = {
      _AppearanceFocus.hair: l10n.appearanceHair,
      _AppearanceFocus.beard: l10n.appearanceBeard,
      _AppearanceFocus.glasses: l10n.appearanceGlasses,
      _AppearanceFocus.grooming: l10n.appearanceGrooming,
      _AppearanceFocus.skincare: l10n.skin,
    };
    final advice = switch (_focus) {
      _AppearanceFocus.hair => style.hair,
      _AppearanceFocus.beard => l10n.appearanceBeardByGrowth,
      _AppearanceFocus.glasses => style.glasses,
      _AppearanceFocus.grooming => l10n.appearanceGroomingAdvice,
      _AppearanceFocus.skincare => l10n.appearanceSkinPlan,
      null => style.focus,
    };
    final skincare = _focus == _AppearanceFocus.skincare;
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
              const SizedBox(height: 14),
              AppInfoNote(
                message: l10n.appearanceReportBasis,
                icon: Icons.verified_user_outlined,
                tone: AppColors.success,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppearanceMeasurements(geometry: geometry),
        const SizedBox(height: 10),
        AppearanceStylePanel(
          icon: Icons.content_cut_rounded,
          title: l10n.appearanceHair,
          body: style.hair,
        ),
        AppearanceStylePanel(
          icon: Icons.face_rounded,
          title: l10n.appearanceBeard,
          body: style.beard,
          tone: AppColors.warning,
        ),
        AppearanceStylePanel(
          icon: Icons.visibility_outlined,
          title: l10n.appearanceGlasses,
          body: style.glasses,
          tone: AppColors.water,
        ),
        AppearanceStylePanel(
          icon: Icons.spa_outlined,
          title: l10n.appearanceGrooming,
          body: l10n.appearanceGroomingAdvice,
          tone: AppColors.success,
        ),
        const SizedBox(height: 4),
        AppInfoNote(
          message: l10n.appearanceSuggestionNote,
          icon: Icons.tune_rounded,
        ),
        const SizedBox(height: 14),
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
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final entry in focuses.entries)
                    ChoiceChip(
                      key: ValueKey(entry.key),
                      label: Text(entry.value),
                      selected: _focus == entry.key,
                      onSelected: (selected) =>
                          setState(() => _focus = selected ? entry.key : null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.accentLowOpacity,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: .2),
                    ),
                  ),
                  child: Text(advice, style: AppTypography.bodyLarge),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: skincare
                    ? () => context.push(skinRoutinePath)
                    : () => context.go(appearanceHabitsPath),
                icon: Icon(
                  skincare ? Icons.spa_outlined : Icons.today_outlined,
                ),
                label: Text(
                  skincare
                      ? l10n.appearanceOpenRoutine
                      : l10n.appearanceOpenToday,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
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
