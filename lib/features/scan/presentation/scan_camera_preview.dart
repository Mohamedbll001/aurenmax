import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/scan_providers.dart';
import '../data/android_face_capture.dart';
import '../domain/scan_capture.dart';

final cameraPreviewProvider = Provider<Widget Function(ValueChanged<int>)>(
  (ref) =>
      (onCreated) => AndroidView(
        viewType: AndroidFaceCapture.viewType,
        onPlatformViewCreated: onCreated,
      ),
);

class ScanCameraPreview extends ConsumerStatefulWidget {
  const ScanCameraPreview({
    super.key,
    required this.onReady,
    required this.onError,
  });

  final ValueChanged<int?> onReady;
  final ValueChanged<PreviewState> onError;

  @override
  ConsumerState<ScanCameraPreview> createState() => _ScanCameraPreviewState();
}

class _ScanCameraPreviewState extends ConsumerState<ScanCameraPreview>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  StreamSubscription<PreviewState>? _events;
  Timer? _timeout;
  PreviewState _state = PreviewState.starting;

  // Scrolling the guide offscreen must not leave the shutter with a stale ID.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _watchStartup();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _watchStartup();

  void _watchStartup() {
    _timeout?.cancel();
    if (_state != PreviewState.starting ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    // Cover both AndroidView creation and a bound camera that stays IDLE.
    _timeout = Timer(const Duration(seconds: 12), () {
      _state = PreviewState.timeout;
      widget.onError(_state);
    });
  }

  void _created(int view) {
    if (!mounted || _state != PreviewState.starting) return;
    _events = ref.read(faceCaptureProvider).previewStates(view).listen((state) {
      if (_state == state) return;
      _state = state;
      _watchStartup();
      switch (state) {
        case PreviewState.streaming:
          widget.onReady(view);
        case PreviewState.starting:
          widget.onReady(null);
        default:
          widget.onError(state);
      }
    }, onError: (Object _) => widget.onError(PreviewState.failed));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timeout?.cancel();
    unawaited(_events?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ref.watch(cameraPreviewProvider)(_created);
  }
}
