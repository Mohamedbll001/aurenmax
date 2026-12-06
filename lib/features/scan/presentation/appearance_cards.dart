import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../application/scan_routes.dart';
import '../domain/face_geometry.dart';

class AppearanceCards extends StatelessWidget {
  const AppearanceCards(this.geometry, {super.key});

  final FaceGeometry geometry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final decimal = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 2;
    final percent = NumberFormat.percentPattern(l10n.localeName);
    final style = _style(l10n, geometry.shape);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          icon: Icons.face_outlined,
          title: l10n.appearanceShapeEstimate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _shapeLabel(l10n, geometry.shape),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(l10n.appearanceUncertainty),
            ],
          ),
        ),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.straighten),
            title: Text(l10n.appearanceGeometry),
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
        _Panel(
          icon: Icons.content_cut,
          title: l10n.appearanceHair,
          child: Text(style.hair),
        ),
        _Panel(
          icon: Icons.face_retouching_natural,
          title: l10n.appearanceBeard,
          child: Text(style.beard),
        ),
        _Panel(
          icon: Icons.visibility_outlined,
          title: l10n.appearanceGlasses,
          child: Text(style.glasses),
        ),
        _Panel(
          icon: Icons.spa_outlined,
          title: l10n.appearanceGrooming,
          child: Text(l10n.appearanceGroomingAdvice),
        ),
        _Panel(
          icon: Icons.checklist,
          title: l10n.appearancePlan,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(style.focus),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go(appearanceHabitsPath),
                child: Text(l10n.appearanceOpenToday),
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
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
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
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    subtitle: Text(value, style: Theme.of(context).textTheme.titleMedium),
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
