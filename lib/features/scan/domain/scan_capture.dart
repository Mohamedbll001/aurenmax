import 'dart:typed_data';

import 'face_geometry.dart';

enum CaptureAngle { front, side }

enum CameraAccess { granted, denied, unsupported, failed }

enum PreviewState {
  starting,
  streaming,
  denied,
  unsupported,
  busy,
  disabled,
  failed,
  timeout,
}

enum ScanIssue {
  unsupported,
  notReady,
  timeout,
  capture,
  analysis,
  noFace,
  manyFaces,
  far,
  near,
  center,
  pose,
  dark,
  bright,
  blur,
  landmarks,
}

sealed class CaptureResult {
  const CaptureResult();
}

final class RejectedCapture extends CaptureResult {
  const RejectedCapture(this.issue);
  final ScanIssue issue;
}

final class AcceptedCapture extends CaptureResult {
  const AcceptedCapture(this.photo, {this.geometry});

  final Uint8List photo;
  final FaceGeometry? geometry;
}

abstract interface class FaceCapture {
  Future<CameraAccess> requestCamera();
  Stream<PreviewState> previewStates(int view);
  Future<CaptureResult> capture(int view, CaptureAngle angle);
  Future<void> secureWindow(bool secure);
}

abstract interface class ScanPhotoVault {
  Future<void> store(String id, Uint8List front, Uint8List side);
  Future<Uint8List?> read(String id, CaptureAngle angle);
  Future<void> erase(String id);
  Future<void> reset();
}
