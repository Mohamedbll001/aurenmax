import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../onboarding/application/onboarding_controller.dart'
    show clockProvider;
import '../application/scan_providers.dart';
import '../data/scan_repository.dart';
import '../domain/scan_capture.dart';
import 'scan_camera_preview.dart';

class ScanCaptureScreen extends ConsumerStatefulWidget {
  const ScanCaptureScreen({super.key});

  @override
  ConsumerState<ScanCaptureScreen> createState() => _ScanCaptureScreenState();
}

class _ScanCaptureScreenState extends ConsumerState<ScanCaptureScreen> {
  CameraAccess? _access;
  PreviewState? _previewError;
  AcceptedCapture? _front;
  AcceptedCapture? _side;
  ScanIssue? _issue;
  int? _view;
  bool _busy = false;
  bool _saving = false;
  bool _cooldown = false;
  bool _storageError = false;
  FaceCapture? _secured;

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _storageError = false;
    });
    try {
      final repository = await ref.read(scanRepositoryProvider.future);
      if (!mounted) return;
      final canSave = await repository.canSave(ref.read(clockProvider)());
      if (!mounted) return;
      if (!canSave) {
        setState(() => _cooldown = true);
        return;
      }
      final camera = ref.read(faceCaptureProvider);
      final access = await camera.requestCamera();
      if (!mounted) return;
      if (access == CameraAccess.granted && _secured == null) {
        await camera.secureWindow(true);
        if (!mounted) {
          await camera.secureWindow(false);
          return;
        }
        _secured = camera;
      }
      setState(() {
        _access = access;
        _previewError = null;
        _issue = null;
      });
    } catch (_) {
      if (mounted) setState(() => _storageError = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _capture(int view, CaptureAngle angle) async {
    if (_busy || _view != view) return;
    setState(() {
      _busy = true;
      _issue = null;
    });
    final CaptureResult result;
    try {
      result = await ref.read(faceCaptureProvider).capture(view, angle);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _issue = ScanIssue.capture;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case RejectedCapture(:final issue):
          _issue = issue;
          if (issue == ScanIssue.timeout) {
            _view = null;
            _previewError = PreviewState.timeout;
          }
        case AcceptedCapture():
          if (angle == CaptureAngle.front) {
            _front = result;
          } else {
            _side = result;
            _view = null;
          }
      }
    });
  }

  Future<void> _save(AcceptedCapture front, AcceptedCapture side) async {
    setState(() {
      _saving = true;
      _storageError = false;
    });
    try {
      final repository = await ref.read(scanRepositoryProvider.future);
      if (!mounted) return;
      final outcome = await repository.save(
        front,
        side,
        ref.read(clockProvider)(),
      );
      if (!mounted) return;
      switch (outcome) {
        case ScanSaveResult.saved:
          setState(() => _saving = false);
          Navigator.of(context).pop(true);
        case ScanSaveResult.cooldown:
          setState(() => _cooldown = true);
        case ScanSaveResult.invalid:
          setState(() => _storageError = true);
      }
    } catch (_) {
      if (mounted) setState(() => _storageError = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    for (final capture in [_front, _side].nonNulls) {
      unawaited(MemoryImage(capture.photo).evict());
    }
    final camera = _secured;
    if (camera != null) {
      unawaited(
        camera.secureWindow(false).then((_) {}, onError: (Object _) {}),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final front = _front;
    final side = _side;
    final angle = front == null ? CaptureAngle.front : CaptureAngle.side;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.scan)),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              if (_cooldown)
                Text(l10n.scanCooldown)
              else if (front != null && side != null) ...[
                Text(
                  l10n.scanReview,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Row(
                      children: [
                        Expanded(
                          child: _reviewPhoto(front, l10n.scanFrontTitle),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: _reviewPhoto(side, l10n.scanSideTitle)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.scanLocalOnly),
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('scan-save'),
                  onPressed: _saving ? null : () => _save(front, side),
                  child: Text(l10n.scanSave),
                ),
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => setState(() {
                          unawaited(MemoryImage(front.photo).evict());
                          unawaited(MemoryImage(side.photo).evict());
                          _front = null;
                          _side = null;
                        }),
                  child: Text(l10n.scanRetake),
                ),
              ] else if (_access == CameraAccess.granted &&
                  _previewError == null) ...[
                Text(
                  angle == CaptureAngle.front
                      ? l10n.scanFrontTitle
                      : l10n.scanSideTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  angle == CaptureAngle.front
                      ? l10n.scanFrontHint
                      : l10n.scanSideHint,
                ),
                const SizedBox(height: 16),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 350,
                      maxHeight: (MediaQuery.sizeOf(context).height * .47)
                          .clamp(180, 450),
                    ),
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const ColoredBox(color: Colors.black),
                            ScanCameraPreview(
                              onReady: (id) => setState(() => _view = id),
                              onError: (error) => setState(() {
                                _view = null;
                                _previewError = error;
                              }),
                            ),
                            if (_view == null)
                              const Center(child: CircularProgressIndicator()),
                            IgnorePointer(
                              child: FractionallySizedBox(
                                widthFactor: 0.65,
                                heightFactor: 0.58,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(200),
                                    border: Border.all(
                                      color: const Color(0xCCBEA9FF),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_issue case final issue?) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(_captureIssue(l10n, issue)),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const ValueKey('scan-capture'),
                  onPressed: switch (_view) {
                    final view? when !_busy => () => _capture(view, angle),
                    _ => null,
                  },
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(l10n.scanTakePhoto),
                ),
              ] else ...[
                Text(
                  l10n.scanStart,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(l10n.scanLocalOnly),
                if (_access case final access?) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(switch (_previewError) {
                      PreviewState.busy => l10n.scanCameraBusy,
                      PreviewState.disabled => l10n.scanCameraDisabled,
                      PreviewState.timeout when _issue == ScanIssue.timeout =>
                        l10n.scanCaptureTimeout,
                      PreviewState.timeout => l10n.scanCameraTimeout,
                      PreviewState.denied => l10n.scanPermissionDenied,
                      PreviewState.unsupported => l10n.scanUnsupported,
                      _ => switch (access) {
                        CameraAccess.denied => l10n.scanPermissionDenied,
                        CameraAccess.unsupported => l10n.scanUnsupported,
                        _ => l10n.scanCameraFailed,
                      },
                    }),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('scan-permission'),
                  onPressed: _busy ? null : _start,
                  child: Text(
                    _access == null ? l10n.scanOpenCamera : l10n.retry,
                  ),
                ),
              ],
              if (_busy || _saving) const LinearProgressIndicator(),
              if (_storageError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.scanStorageError),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reviewPhoto(AcceptedCapture capture, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Image.memory(
            capture.photo,
            fit: BoxFit.cover,
            semanticLabel: label,
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(label),
    ],
  );
}

String _captureIssue(AppLocalizations l10n, ScanIssue issue) => switch (issue) {
  ScanIssue.unsupported => l10n.scanUnsupported,
  ScanIssue.notReady => l10n.scanNotReady,
  ScanIssue.timeout || ScanIssue.capture => l10n.scanCaptureError,
  ScanIssue.analysis => l10n.scanAnalysisError,
  ScanIssue.noFace => l10n.scanNoFace,
  ScanIssue.manyFaces => l10n.scanManyFaces,
  ScanIssue.far => l10n.scanTooFar,
  ScanIssue.near => l10n.scanTooNear,
  ScanIssue.center => l10n.scanCenter,
  ScanIssue.pose => l10n.scanPose,
  ScanIssue.dark => l10n.scanDark,
  ScanIssue.bright => l10n.scanBright,
  ScanIssue.blur => l10n.scanBlur,
  ScanIssue.landmarks => l10n.scanLandmarks,
};
