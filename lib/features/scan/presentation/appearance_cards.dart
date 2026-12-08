import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../progress/application/progress_routes.dart';
import '../application/scan_routes.dart';
import '../domain/face_geometry.dart';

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
    final theme = Theme.of(context);
    final decimal = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 2;
    final percent = NumberFormat.percentPattern(l10n.localeName);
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
                _Measurement(
                  l10n.appearanceLowerContour,
                  percent.format(width),
                ),
              if (geometry.browToNoseShare case final share?) ...[
                _Measurement(
                  l10n.appearanceBrowNoseSpan,
                  percent.format(share),
                ),
                _Measurement(
                  l10n.appearanceNoseChinSpan,
                  percent.format(1 - share),
                ),
                ListTile(title: Text(l10n.appearanceVerticalBasis)),
              ],
              ListTile(
                title: Text(switch (geometry.coverage) {
                  FaceMeasurementCoverage.legacy =>
                    l10n.appearanceLegacyGeometry,
                  FaceMeasurementCoverage.contourAndEyes =>
                    l10n.appearanceCoveragePartial,
                  FaceMeasurementCoverage.verticalLandmarks =>
                    l10n.appearanceCoverageFull,
                }),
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
              Wrap(
                spacing: 8,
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
              Text(advice),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: skincare
                    ? () => context.push(skinRoutinePath)
                    : () => context.go(appearanceHabitsPath),
                child: Text(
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
