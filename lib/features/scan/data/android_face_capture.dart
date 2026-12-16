import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';

import '../domain/face_geometry.dart';
import '../domain/scan_capture.dart';

class AndroidFaceCapture implements FaceCapture, ScanPhotoVault {
  const AndroidFaceCapture();

  static const viewType = 'aurenmax/face_camera';
  static const _channel = MethodChannel('aurenmax/scan');
  static bool get supported => Platform.isAndroid;

  @override
  Future<CameraAccess> requestCamera() async {
    if (!supported) return CameraAccess.unsupported;
    try {
      final status = await _channel.invokeMethod<String>('requestCamera');
      return CameraAccess.values
              .where((value) => value.name == status)
              .firstOrNull ??
          CameraAccess.failed;
    } on PlatformException {
      return CameraAccess.failed;
    } on MissingPluginException {
      return CameraAccess.unsupported;
    }
  }

  @override
  Stream<PreviewState> previewStates(int view) =>
      EventChannel('$viewType/$view').receiveBroadcastStream().map(
        (state) =>
            PreviewState.values.where((s) => s.name == state).firstOrNull ??
            PreviewState.failed,
      );

  @override
  Future<CaptureResult> capture(int view, CaptureAngle angle) async {
    if (!supported) return const RejectedCapture(ScanIssue.unsupported);
    try {
      final raw = await _channel
          .invokeMapMethod<String, Object?>('capture', {
            'view': view,
            'angle': angle.name,
          })
          .timeout(const Duration(seconds: 15));
      return decodeCapture(raw, angle);
    } on TimeoutException {
      return const RejectedCapture(ScanIssue.timeout);
    } on PlatformException {
      return const RejectedCapture(ScanIssue.capture);
    } on MissingPluginException {
      return const RejectedCapture(ScanIssue.unsupported);
    }
  }

  @override
  Future<void> secureWindow(bool secure) async {
    if (supported) await _channel.invokeMethod<void>('secureWindow', secure);
  }

  @override
  Future<void> store(String id, Uint8List front, Uint8List side) => _channel
      .invokeMethod<void>('store', {'id': id, 'front': front, 'side': side});

  @override
  Future<Uint8List?> read(String id, CaptureAngle angle) =>
      _channel.invokeMethod<Uint8List>('read', {'id': id, 'angle': angle.name});

  @override
  Future<void> erase(String id) => _channel.invokeMethod<void>('erase', id);

  @override
  Future<void> reset() async {
    if (supported) await _channel.invokeMethod<void>('reset');
  }
}

CaptureResult decodeCapture(Map<String, Object?>? raw, CaptureAngle angle) {
  final issue = raw?['issue'];
  if (issue != null) {
    return RejectedCapture(
      ScanIssue.values.where((value) => value.name == issue).firstOrNull ??
          ScanIssue.capture,
    );
  }
  final bytes = raw?['photo'];
  if (bytes is! Uint8List ||
      bytes.length < 4 ||
      bytes.length > 1048576 ||
      bytes[0] != 0xff ||
      bytes[1] != 0xd8) {
    return const RejectedCapture(ScanIssue.capture);
  }
  if (angle == CaptureAngle.side) return AcceptedCapture(bytes);
  final outline = _points(raw?['outline']);
  final eyes = _points(raw?['eyes']);
  final geometry = outline == null || eyes == null
      ? null
      : measureFace(
          outline,
          eyes,
          browLine: _point(raw?['browLine']),
          noseBase: _point(raw?['noseBase']),
        );
  if (geometry == null) return const RejectedCapture(ScanIssue.landmarks);
  return AcceptedCapture(bytes, geometry: geometry);
}

List<Point<double>>? _points(Object? raw) {
  if (raw is! List || raw.length > 36) return null;
  final points = <Point<double>>[];
  for (final pair in raw) {
    final point = _point(pair);
    if (point == null) return null;
    points.add(point);
  }
  return points;
}

Point<double>? _point(Object? raw) {
  if (raw is! List || raw.length != 2) return null;
  final x = raw[0];
  final y = raw[1];
  if (x is! num || y is! num || !x.isFinite || !y.isFinite) return null;
  return Point(x.toDouble(), y.toDouble());
}
