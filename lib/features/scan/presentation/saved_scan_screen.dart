import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/ui/app_components.dart';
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
  late final FaceCapture _secured;
  late final Future<bool> _secureReady;
  Future<List<Uint8List?>>? _photos;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _secured = ref.read(faceCaptureProvider);
    _secureReady = _secured
        .secureWindow(true)
        .then((_) => true, onError: (Object _, StackTrace _) => false);
  }

  Future<List<Uint8List?>> _readPhotos() async {
    final vault = ref.read(scanPhotoVaultProvider);
    if (!await _secureReady || !mounted) return [null, null];
    return Future.wait([
      vault.read(widget.id, CaptureAngle.front),
      vault.read(widget.id, CaptureAngle.side),
    ]).onError((Object _, StackTrace _) => [null, null]);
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
    unawaited(
      _secureReady
          .then((secured) async {
            if (secured) await _secured.secureWindow(false);
          })
          .then((_) {}, onError: (Object _) {}),
    );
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
    final saved = ref.watch(savedScanProvider(widget.id));
    final scan = saved.valueOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appearanceReport),
        actions: [
          if (scan != null)
            IconButton(
              onPressed: _deleting ? null : _delete,
              tooltip: l10n.scanDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: AppBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (scan != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: AppPill(
                      label: DateFormat.yMMMMd(l10n.localeName)
                          .format(scan.takenAt.toLocal()),
                      icon: Icons.calendar_today_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    label: l10n.scanLocalOnly,
                    child: const ExcludeSemantics(
                      child: AppIconBadge(
                        icon: Icons.lock_outline_rounded,
                        color: AppColors.success,
                        size: 36,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (scan.geometry case final geometry?)
                AppearanceCards(geometry)
              else
                AppStatePanel(
                  title: l10n.scanStorageError,
                  icon: Icons.lock_outline_rounded,
                  actionLabel: l10n.scanDelete,
                  onAction: _deleting ? null : _delete,
                ),
              const SizedBox(height: 4),
              AppSurface(
                padding: EdgeInsets.zero,
                radius: 22,
                child: ExpansionTile(
                  leading: const AppIconBadge(
                    icon: Icons.photo_library_outlined,
                    size: 38,
                  ),
                  title: Text(l10n.scanReview, style: AppTypography.h3),
                  onExpansionChanged: (open) {
                    if (open && _photos == null) {
                      setState(() => _photos = _readPhotos());
                    }
                  },
                  shape: const Border(),
                  collapsedShape: const Border(),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    FutureBuilder(
                      future: _photos,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return AppStatePanel(
                            title: l10n.scanStorageError,
                            icon: Icons.lock_outline_rounded,
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < snapshot.data!.length; i++)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: snapshot.data![i] == null
                                      ? Text(l10n.scanStorageError)
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: AspectRatio(
                                            aspectRatio: 3 / 4,
                                            child: Image.memory(
                                              snapshot.data![i]!,
                                              fit: BoxFit.cover,
                                              semanticLabel: i == 0
                                                  ? l10n.scanFrontTitle
                                                  : l10n.scanSideTitle,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ] else if (saved.isLoading)
              AppStatePanel(title: l10n.appearanceReport, loading: true)
            else
              AppStatePanel(
                title: l10n.scanStorageError,
                icon: Icons.lock_outline_rounded,
              ),
          ],
        ),
      ),
    );
  }
}
