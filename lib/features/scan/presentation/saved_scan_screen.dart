import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../application/scan_providers.dart';
import '../domain/scan_capture.dart';
import 'appearance_cards.dart';

class SavedScanScreen extends ConsumerStatefulWidget {
  const SavedScanScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<SavedScanScreen> createState() => _SavedScanScreenState();
}

class _SavedScanScreenState extends ConsumerState<SavedScanScreen> {
  FaceCapture? _secured;
  Future<List<Uint8List?>>? _photos;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    final camera = ref.read(faceCaptureProvider);
    _secured = camera;
    final vault = ref.read(scanPhotoVaultProvider);
    _photos = camera
        .secureWindow(true)
        .then(
          (_) => Future.wait([
            vault.read(widget.id, CaptureAngle.front),
            vault.read(widget.id, CaptureAngle.side),
          ]),
        )
        .onError((Object _, StackTrace _) => [null, null]);
  }

  @override
  void dispose() {
    final photos = _photos;
    if (photos != null) {
      unawaited(
        photos.then((photos) async {
          for (final photo in photos.nonNulls) {
            await MemoryImage(photo).evict();
          }
        }),
      );
    }
    final camera = _secured;
    if (camera != null) {
      unawaited(
        camera.secureWindow(false).then((_) {}, onError: (Object _) {}),
      );
    }
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.scanDelete),
        content: Text(l10n.scanDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _deleting) return;
    setState(() => _deleting = true);
    try {
      final store = await ref.read(scanRepositoryProvider.future);
      await store.delete(widget.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.scanStorageError)));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scans = ref.watch(savedScansProvider);
    final scan = scans.valueOrNull
        ?.where((scan) => scan.id == widget.id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appearanceReport),
        actions: [
          if (scan != null)
            IconButton(
              onPressed: _deleting ? null : _delete,
              tooltip: l10n.scanDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (scan != null) ...[
            Text(
              MaterialLocalizations.of(context)
                  .formatMediumDate(scan.takenAt.toLocal()),
            ),
            const SizedBox(height: 12),
            AppearanceCards(scan.geometry),
            ExpansionTile(
              title: Text(l10n.scanReview),
              children: [
                FutureBuilder(
                  future: _photos,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return Text(l10n.scanStorageError);
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    return Row(
                      children: [
                        for (var i = 0; i < snapshot.data!.length; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: snapshot.data![i] == null
                                  ? Text(l10n.scanStorageError)
                                  : Image.memory(
                                      snapshot.data![i]!,
                                      semanticLabel: i == 0
                                          ? l10n.scanFrontTitle
                                          : l10n.scanSideTitle,
                                    ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ] else if (scans.isLoading)
            const LinearProgressIndicator()
          else
            Text(l10n.scanStorageError),
        ],
      ),
    );
  }
}
