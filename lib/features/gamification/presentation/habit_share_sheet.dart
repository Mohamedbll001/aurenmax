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

Future<void> showHabitShareSheet(BuildContext context, HabitJourney journey) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: RepaintBoundary(
                  key: _card,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    decoration: const BoxDecoration(
                      gradient: AppGradients.hero,
                    ),
                    child: Column(
                      children: [
                        const AppBrandLockup(),
                        const SizedBox(height: 24),
                        Text(
                          l10n.aurenScore,
                          style: AppTypography.overline,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          localizedNumber(l10n, widget.journey.score),
                          style: AppTypography.display.copyWith(
                            fontSize: 56,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppPill(
                          label: habitRankLabel(l10n, widget.journey.rank),
                          icon: Icons.workspace_premium_rounded,
                          tone: AppColors.premium,
                          filled: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.shareHabitPreviewHint),
            if (_failed) Text(l10n.shareHabitError),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.ios_share),
              onPressed: _sharing ? null : _share,
              label: Text(l10n.shareHabitCard),
            ),
          ],
        ),
      ),
    );
  }
}

String habitRankLabel(AppLocalizations l10n, HabitRank rank) => switch (rank) {
  HabitRank.bronze => l10n.habitRankBronze,
  HabitRank.silver => l10n.habitRankSilver,
  HabitRank.gold => l10n.habitRankGold,
  HabitRank.platinum => l10n.habitRankPlatinum,
  HabitRank.diamond => l10n.habitRankDiamond,
  HabitRank.master => l10n.habitRankMaster,
  HabitRank.elite => l10n.habitRankElite,
};
