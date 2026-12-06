import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../l10n/app_localizations.dart';
import '../../scan/application/scan_providers.dart';
import '../../scan/application/scan_routes.dart';
import '../../scan/data/scan_repository.dart';
import '../../scan/domain/scan_capture.dart';

class PhotoTimelineScreen extends ConsumerWidget {
  const PhotoTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final scans = ref.watch(savedScansProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoTimeline)),
      body: scans.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.scanStorageError)),
        data: (items) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              items.isEmpty ? l10n.photoTimelineEmpty : l10n.photoTimelineIntro,
            ),
            if (items.length > 1) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.compare_outlined),
                onPressed: () => _compare(context, items),
                label: Text(l10n.photoCompare),
              ),
            ],
            const SizedBox(height: 16),
            for (final scan in items)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.photo_outlined),
                  title: Text(dates.formatMediumDate(scan.takenAt.toLocal())),
                  subtitle: Text(l10n.photoOpenScan),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.pushNamed(
                    faceScanRouteName,
                    pathParameters: {faceScanIdParameter: scan.id},
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _compare(BuildContext context, List<SavedScan> scans) async {
    final pair = await showDialog<({SavedScan earlier, SavedScan later})>(
      context: context,
      builder: (_) => _ChooseDates(scans),
    );
    if (pair == null || !context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) =>
          _PhotoComparison(earlier: pair.earlier, later: pair.later),
    );
  }
}

class _ChooseDates extends StatefulWidget {
  const _ChooseDates(this.scans);
  final List<SavedScan> scans;

  @override
  State<_ChooseDates> createState() => _ChooseDatesState();
}

class _ChooseDatesState extends State<_ChooseDates> {
  late SavedScan _earlier = widget.scans.last;
  late SavedScan _later = widget.scans.first;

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
            DropdownButtonFormField<SavedScan>(
              isExpanded: true,
              initialValue: earlier ? _earlier : _later,
              decoration: InputDecoration(
                labelText: earlier ? l10n.photoEarlier : l10n.photoLater,
              ),
              items: [
                for (final scan in widget.scans)
                  DropdownMenuItem(
                    value: scan,
                    child: Text(dates.formatMediumDate(scan.takenAt.toLocal())),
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
  final SavedScan earlier;
  final SavedScan later;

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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.photoCompare,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(l10n.photoCompareHint),
            const SizedBox(height: 16),
            FutureBuilder(
              future: _photos,
              builder: (context, snapshot) {
                final photos = snapshot.data;
                if (photos == null) return const LinearProgressIndicator();
                final before = photos[0];
                final after = photos[1];
                if (before == null || after == null) {
                  return Text(l10n.scanStorageError);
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
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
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
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Slider(
                      value: _reveal,
                      onChanged: (value) => setState(() => _reveal = value),
                      semanticFormatterCallback: NumberFormat.percentPattern(
                        l10n.localeName,
                      ).format,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dates.formatMediumDate(
                              widget.earlier.takenAt.toLocal(),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            dates.formatMediumDate(
                              widget.later.takenAt.toLocal(),
                            ),
                            textAlign: TextAlign.end,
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
