import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../scan/application/scan_providers.dart';
import '../../scan/application/scan_routes.dart';
import '../../scan/data/scan_repository.dart';
import '../../scan/domain/scan_capture.dart';

class PhotoTimelineScreen extends ConsumerStatefulWidget {
  const PhotoTimelineScreen({super.key});

  @override
  ConsumerState<PhotoTimelineScreen> createState() =>
      _PhotoTimelineScreenState();
}

class _PhotoTimelineScreenState extends ConsumerState<PhotoTimelineScreen> {
  static const _pageSize = 25;
  var _limit = _pageSize;
  ScanHistory? _visible;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(scanHistoryProvider(_limit));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoTimeline)),
      body: AppBackdrop(
        child: history.when(
          loading: () => _visible == null
              ? _panel(AppStatePanel(title: l10n.photoTimeline, loading: true))
              : _history(context, _visible!, loadingOlder: true),
          error: (_, _) => _panel(
            AppStatePanel(
              title: l10n.scanStorageError,
              icon: Icons.lock_outline_rounded,
            ),
          ),
          data: (page) {
            _visible = page;
            return page.items.isEmpty
                ? _panel(
                    AppStatePanel(
                      title: l10n.photoTimelineEmpty,
                      icon: Icons.photo_library_outlined,
                    ),
                  )
                : _history(context, page);
          },
        ),
      ),
    );
  }

  Widget _panel(Widget child) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
    children: [child],
  );

  Widget _history(
    BuildContext context,
    ScanHistory page, {
    bool loadingOlder = false,
  }) {
    final l10n = AppLocalizations.of(context);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.photoTimelineIntro, style: AppTypography.bodyLarge),
                if (page.items.length > 1) ...[
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    icon: const Icon(Icons.compare_outlined),
                    onPressed: () => _compare(context, page.items),
                    label: Text(l10n.photoCompare),
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            itemCount: page.items.length,
            itemBuilder: (context, index) => _row(context, page.items[index]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          sliver: SliverToBoxAdapter(
            child: page.hasOlder
                ? OutlinedButton(
                    onPressed: loadingOlder
                        ? null
                        : () => setState(() => _limit += _pageSize),
                    child: Text(l10n.photoLoadOlder),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, ScanSummary scan) => Padding(
    key: ValueKey(scan.id),
    padding: const EdgeInsets.only(bottom: 8),
    child: AppSurface(
      radius: 20,
      padding: const EdgeInsets.all(14),
      onTap: () => context.pushNamed(
        faceScanRouteName,
        pathParameters: {faceScanIdParameter: scan.id},
      ),
      child: Row(
        children: [
          const AppIconBadge(icon: Icons.face_retouching_natural),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MaterialLocalizations.of(context)
                      .formatMediumDate(scan.takenAt.toLocal()),
                  style: AppTypography.h3,
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context).photoOpenScan,
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    ),
  );

  Future<void> _compare(BuildContext context, List<ScanSummary> scans) async {
    final pair = await showDialog<({ScanSummary earlier, ScanSummary later})>(
      context: context,
      builder: (_) => _ChooseDates(scans),
    );
    if (pair == null || !context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _PhotoComparison(earlier: pair.earlier, later: pair.later),
    );
  }
}

class _ChooseDates extends StatefulWidget {
  const _ChooseDates(this.scans);
  final List<ScanSummary> scans;

  @override
  State<_ChooseDates> createState() => _ChooseDatesState();
}

class _ChooseDatesState extends State<_ChooseDates> {
  late ScanSummary _earlier = widget.scans.last;
  late ScanSummary _later = widget.scans.first;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.photoSelectPair),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final earlier in [true, false])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<ScanSummary>(
                isExpanded: true,
                initialValue: earlier ? _earlier : _later,
                decoration: InputDecoration(
                  labelText: earlier ? l10n.photoEarlier : l10n.photoLater,
                ),
                items: [
                  for (final scan in widget.scans)
                    DropdownMenuItem(
                      value: scan,
                      child: Text(
                        dates.formatMediumDate(scan.takenAt.toLocal()),
                      ),
                    ),
                ],
                onChanged: (scan) {
                  if (scan == null) return;
                  setState(() {
                    if (earlier) {
                      _earlier = scan;
                    } else {
                      _later = scan;
                    }
                  });
                },
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _earlier.takenAt.isBefore(_later.takenAt)
              ? () => Navigator.pop(context, (earlier: _earlier, later: _later))
              : null,
          child: Text(l10n.photoCompare),
        ),
      ],
    );
  }
}

class _PhotoComparison extends ConsumerStatefulWidget {
  const _PhotoComparison({required this.earlier, required this.later});
  final ScanSummary earlier;
  final ScanSummary later;

  @override
  ConsumerState<_PhotoComparison> createState() => _PhotoComparisonState();
}

class _PhotoComparisonState extends ConsumerState<_PhotoComparison> {
  late final FaceCapture _camera;
  late final Future<List<Uint8List?>> _photos;
  var _reveal = .5;

  @override
  void initState() {
    super.initState();
    _camera = ref.read(faceCaptureProvider);
    final vault = ref.read(scanPhotoVaultProvider);
    _photos = _camera
        .secureWindow(true)
        .then(
          (_) => Future.wait([
            vault.read(widget.earlier.id, CaptureAngle.front),
            vault.read(widget.later.id, CaptureAngle.front),
          ]),
        )
        .onError((Object _, StackTrace _) => [null, null]);
  }

  @override
  void dispose() {
    unawaited(
      _photos.then((photos) async {
        for (final photo in photos.nonNulls) {
          await MemoryImage(photo).evict();
        }
      }),
    );
    unawaited(_camera.secureWindow(false).then((_) {}, onError: (Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.photoCompare, style: AppTypography.h2),
            const SizedBox(height: 6),
            Text(l10n.photoCompareHint, style: AppTypography.bodyMedium),
            const SizedBox(height: 18),
            FutureBuilder(
              future: _photos,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return AppStatePanel(
                    title: l10n.scanStorageError,
                    icon: Icons.lock_outline_rounded,
                  );
                }
                final photos = snapshot.data;
                if (photos == null) {
                  return const SizedBox(
                    height: 280,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final before = photos[0];
                final after = photos[1];
                if (before == null || after == null) {
                  return AppStatePanel(
                    title: l10n.scanStorageError,
                    icon: Icons.lock_outline_rounded,
                  );
                }
                return Column(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * .56,
                        ),
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: .36),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withValues(
                                    alpha: .18,
                                  ),
                                  blurRadius: 24,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(21),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  const ColoredBox(color: Colors.black),
                                  Image.memory(
                                    before,
                                    fit: BoxFit.cover,
                                    semanticLabel: l10n.photoEarlier,
                                  ),
                                  ClipRect(
                                    clipper: _Reveal(
                                      _reveal,
                                      Directionality.of(context),
                                    ),
                                    child: Image.memory(
                                      after,
                                      fit: BoxFit.cover,
                                      semanticLabel: l10n.photoLater,
                                    ),
                                  ),
                                  PositionedDirectional(
                                    top: 12,
                                    start: 12,
                                    child: _PhotoTag(
                                      label: l10n.photoEarlier,
                                      tone: AppColors.accentSoft,
                                    ),
                                  ),
                                  PositionedDirectional(
                                    top: 12,
                                    end: 12,
                                    child: _PhotoTag(
                                      label: l10n.photoLater,
                                      tone: AppColors.premium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 9,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 20,
                        ),
                      ),
                      child: Slider(
                        value: _reveal,
                        onChanged: (value) => setState(() => _reveal = value),
                        semanticFormatterCallback: NumberFormat.percentPattern(
                          l10n.localeName,
                        ).format,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: _DateLabel(
                            label: l10n.photoEarlier,
                            date: dates.formatMediumDate(
                              widget.earlier.takenAt.toLocal(),
                            ),
                            alignment: CrossAxisAlignment.start,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateLabel(
                            label: l10n.photoLater,
                            date: dates.formatMediumDate(
                              widget.later.takenAt.toLocal(),
                            ),
                            alignment: CrossAxisAlignment.end,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoTag extends StatelessWidget {
  const _PhotoTag({required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .58),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withValues(alpha: .5)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: tone,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DateLabel extends StatelessWidget {
  const _DateLabel({
    required this.label,
    required this.date,
    required this.alignment,
  });

  final String label;
  final String date;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(label, style: AppTypography.labelSmall),
        const SizedBox(height: 2),
        Text(date, style: AppTypography.bodyLarge),
      ],
    );
  }
}

class _Reveal extends CustomClipper<Rect> {
  const _Reveal(this.fraction, this.direction);

  final double fraction;
  final TextDirection direction;

  @override
  Rect getClip(Size size) {
    final width = size.width * fraction;
    final start = direction == TextDirection.ltr ? size.width - width : 0.0;
    return Rect.fromLTWH(start, 0, width, size.height);
  }

  @override
  bool shouldReclip(_Reveal oldClipper) =>
      oldClipper.fraction != fraction || oldClipper.direction != direction;
}
