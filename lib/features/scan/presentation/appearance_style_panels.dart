import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/application/progress_routes.dart';
import '../domain/face_geometry.dart';

/// Choices live only for the current report visit.
class AppearanceStylePanels extends StatefulWidget {
  const AppearanceStylePanels({super.key, required this.shape});
  final FaceShape shape;

  @override
  State<AppearanceStylePanels> createState() => _AppearanceStylePanelsState();
}

class _AppearanceStylePanelsState extends State<AppearanceStylePanels> {
  // The atlas rows are hair, beard and glasses. Each row offers three looks.
  late final List<int> _choices = switch (widget.shape) {
    FaceShape.square || FaceShape.diamond => [0, 0, 0],
    FaceShape.oblong => [1, 1, 1],
    FaceShape.round || FaceShape.heart => [2, 2, 2],
    FaceShape.oval || FaceShape.uncertain => [0, 1, 2],
  };
  bool _salon = false;

  Future<void> _choose(int row, String title, List<String> options) async {
    final selection = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: AppTypography.h2),
              ),
              for (int i = 0; i < options.length; i++)
                _StyleButton(
                  row: row,
                  column: i,
                  label: options[i],
                  selected: _choices[row] == i,
                  onTap: () => Navigator.pop(context, i),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && selection != null) setState(() => _choices[row] = selection);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final titles = [l.appearanceHair, l.appearanceBeard, l.appearanceGlasses];
    final options = [
      [l.appearancePart, l.appearanceVolume, l.appearanceTaper],
      [
        l.appearanceRounded,
        l.appearanceStubble,
        l.appearanceBoxed,
        l.appearanceClean,
      ],
      [
        l.appearanceRoundFrames,
        l.appearanceWideFrames,
        l.appearanceSlimFrames,
        l.appearanceNoFrames,
      ],
    ];
    final hair = _salon
        ? [
            l.appearanceSalonPart,
            l.appearanceSalonVolume,
            l.appearanceSalonTaper,
          ]
        : [l.appearanceHairSoft, l.appearanceHairWidth, l.appearanceHairAngles];
    final steps = [
      hair[_choices[0]],
      [
        l.appearanceBeardSoft,
        l.appearanceBeardWidth,
        l.appearanceBeardAngles,
        l.appearanceSkinPlan,
      ][_choices[1]],
      [
        l.appearanceGlassesSoft,
        l.appearanceGlassesWidth,
        l.appearanceGlassesAngles,
        l.appearancePlanAdvice,
      ][_choices[2]],
    ];
    final numbers = NumberFormat.decimalPattern(l.localeName);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l.appearanceStyles, style: AppTypography.h2),
        ),
        const SizedBox(height: 4),
        Text(l.appearanceSuggestionNote, style: AppTypography.bodyMedium),
        const SizedBox(height: 10),
        AppSurface(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < titles.length; i++) ...[
                _StyleButton(
                  title: titles[i],
                  row: i,
                  column: _choices[i],
                  label: options[i][_choices[i]],
                  onTap: () => _choose(i, titles[i], options[i]),
                ),
                const Divider(height: 1),
              ],
              const SizedBox(height: 12),
              Text(l.appearanceGrooming, style: AppTypography.bodyMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final salon in [false, true])
                    ChoiceChip(
                      label: Text(salon ? l.appearanceSalon : l.appearanceHome),
                      selected: _salon == salon,
                      onSelected: (_) => setState(() => _salon = salon),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppSurface(
          gradient: AppGradients.hero,
          borderColor: AppColors.accentMediumOpacity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(l.appearancePlan, style: AppTypography.h2),
              ),
              for (int i = 0; i < steps.length; i++)
                MergeSemantics(
                  key: ValueKey('style-step-$i'),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          numbers.format(i + 1),
                          style: AppTypography.h3.copyWith(
                            color: AppColors.accentSoft,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(steps[i], style: AppTypography.bodyLarge),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_choices[1] == 3)
                TextButton(
                  onPressed: () => context.push(skinRoutinePath),
                  child: Text(l.appearanceOpenRoutine),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StyleButton extends StatelessWidget {
  const _StyleButton({
    required this.row,
    required this.column,
    required this.label,
    required this.onTap,
    this.title,
    this.selected,
  });

  final int row;
  final int column;
  final String label;
  final String? title;
  final bool? selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(16) > 21;
    final size = large
        ? 56.0
        : title == null
        ? 96.0
        : 76.0;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox.square(
                  dimension: size,
                  child: column == 3
                      ? const ColoredBox(
                          color: AppColors.surfaceVariant,
                          child: Icon(Icons.remove_rounded),
                        )
                      : OverflowBox(
                          minWidth: 3 * size,
                          maxWidth: 3 * size,
                          minHeight: 3 * size,
                          maxHeight: 3 * size,
                          alignment: Alignment(column - 1.0, row - 1.0),
                          child: const Image(
                            image: AssetImage('assets/style_examples.webp'),
                            fit: BoxFit.fill,
                            excludeFromSemantics: true,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final heading?)
                      Text(heading, style: AppTypography.bodyMedium),
                    Text(label, style: AppTypography.h3),
                  ],
                ),
              ),
              if (selected == null)
                const Icon(Icons.expand_more, color: AppColors.accentSoft)
              else if (selected!)
                const Icon(Icons.check_circle, color: AppColors.success),
            ],
          ),
        ),
      ),
    );
  }
}
