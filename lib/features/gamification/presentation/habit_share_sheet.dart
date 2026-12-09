import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../app/app_brand.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../localization/application/localized_numbers.dart';
import '../data/progress_share_channel.dart';
import '../domain/habit_journey.dart';
import 'rank_palette.dart';

Future<void> showHabitShareSheet(BuildContext context, HabitJourney journey) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _HabitShareSheet(journey),
    );

class _HabitShareSheet extends StatefulWidget {
  const _HabitShareSheet(this.journey);

  final HabitJourney journey;

  @override
  State<_HabitShareSheet> createState() => _HabitShareSheetState();
}

class _HabitShareSheetState extends State<_HabitShareSheet> {
  final _card = GlobalKey();
  var _sharing = false;
  var _failed = false;

  Future<void> _share() async {
    if (_sharing) return;
    setState(() {
      _sharing = true;
      _failed = false;
    });
    ui.Image? image;
    try {
      final view =
          _card.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (view == null) throw const FormatException();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      image = await view.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) throw const FormatException();
      await progressShareChannel.invokeMethod<void>(
        shareProgressCardMethod,
        png.buffer.asUint8List(),
      );
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      image?.dispose();
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(
              title: l10n.shareHabitCard,
              subtitle: l10n.shareHabitPreviewHint,
              icon: Icons.ios_share_rounded,
            ),
            const SizedBox(height: 18),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: RepaintBoundary(
                  key: _card,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: AppGradients.hero,
                      ),
                      child: Stack(
                        children: [
                          const PositionedDirectional(
                            top: -70,
                            end: -50,
                            child: IgnorePointer(
                              child: SizedBox.square(
                                dimension: 210,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: AppGradients.glow,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 26, 20, 30),
                            child: Column(
                              children: [
                                const AppBrandLockup(),
                                const SizedBox(height: 26),
                                Text(
                                  l10n.aurenScore,
                                  style: AppTypography.overline,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    localizedNumber(l10n, widget.journey.score),
                                    style: AppTypography.display.copyWith(
                                      fontSize: 60,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                AppPill(
                                  label: habitRankLabel(
                                    l10n,
                                    widget.journey.rank,
                                  ),
                                  icon: Icons.workspace_premium_rounded,
                                  tone: habitRankTone(widget.journey.rank),
                                  filled: true,
                                ),
                                const SizedBox(height: 22),
                                Container(height: 1, color: AppColors.border),
                                const SizedBox(height: 14),
                                Text(
                                  l10n.aurenScoreHint,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_failed) ...[
              const SizedBox(height: 14),
              AppInfoNote(
                message: l10n.shareHabitError,
                icon: Icons.error_outline_rounded,
                tone: AppColors.error,
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: _sharing
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.ios_share),
              onPressed: _sharing ? null : _share,
              label: Text(l10n.shareHabitCard),
            ),
          ],
        ),
      ),
    );
  }
}
