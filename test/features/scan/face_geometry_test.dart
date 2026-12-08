import 'dart:math';
import 'dart:typed_data';

import 'package:aurenmax/features/scan/data/android_face_capture.dart';
import 'package:aurenmax/features/scan/domain/face_geometry.dart';
import 'package:aurenmax/features/scan/domain/scan_capture.dart';
import 'package:flutter_test/flutter_test.dart';

const _eyes = [Point(-40.0, 0.0), Point(40.0, 0.0)];
const _brow = Point(0.0, -30.0);
const _nose = Point(0.0, 60.0);

List<Point<double>> _contour({
  double left = -100,
  double right = 100,
  double lowerScale = 1,
  double bottom = 240,
}) {
  final corners = [
    Point(left, -80.0),
    Point(right, -80.0),
    Point(right * lowerScale, bottom),
    Point(left * lowerScale, bottom),
  ];
  return [
    for (var side = 0; side < corners.length; side++)
      for (var step = 0; step < 9; step++)
        corners[side] +
            (corners[(side + 1) % corners.length] - corners[side]) * (step / 9),
  ];
}

void main() {
  test('measures the known geometry of a symmetric synthetic contour', () {
    final result = measureFace(
      _contour(),
      _eyes,
      browLine: _brow,
      noseBase: _nose,
    )!;
    expect(result.lengthToWidth, closeTo(1.6, 1e-12));
    expect(result.eyeSpacing, closeTo(.4, 1e-12));
    expect(result.sideDifference, closeTo(0, 1e-12));
    expect(result.lowerContourWidth, closeTo(1, 1e-12));
    expect(result.browToNoseShare, closeTo(1 / 3, 1e-12));
    expect(result.shape, FaceShape.oblong);
    expect(result.coverage, FaceMeasurementCoverage.verticalLandmarks);
  });

  test('all ratios survive translation, rotation, scale and reflection', () {
    final outline = _contour(left: -85, right: 115, lowerScale: .8);
    final original = measureFace(
      outline,
      _eyes,
      browLine: _brow,
      noseBase: _nose,
    )!;
    for (final scale in [.01, .25, 2.0, 30.0]) {
      Point<double> transform(Point<double> point) {
        const roll = -.14;
        final x = -point.x * scale;
        final y = point.y * scale;
        return Point(
          x * cos(roll) - y * sin(roll) + 37,
          x * sin(roll) + y * cos(roll) - 54,
        );
      }

      final transformed = measureFace(
        outline.reversed.map(transform).toList(),
        _eyes.map(transform).toList(),
        browLine: transform(_brow),
        noseBase: transform(_nose),
      )!;
      expect(transformed.eyeSpacing, closeTo(original.eyeSpacing, 1e-10));
      expect(transformed.lengthToWidth, closeTo(original.lengthToWidth, 1e-10));
      expect(transformed.sideDifference, closeTo(.15, 1e-10));
      expect(
        transformed.lowerContourWidth,
        closeTo(original.lowerContourWidth!, 1e-10),
      );
      expect(transformed.browToNoseShare, closeTo(1 / 3, 1e-10));
      expect(transformed.shape, original.shape);
    }
  });

  test('unstable rule matches keep the silhouette label uncertain', () {
    final result = measureFace(_contour(lowerScale: .65, bottom: 165), _eyes)!;
    expect(result.shape, FaceShape.uncertain);
    expect(
      result.lowerContourWidth,
      closeTo((1 - .35 * .77) / (1 - .35 * .42), 1e-10),
    );
  });

  test('missing or implausible optional landmarks do not fabricate spans', () {
    for (final nose in [
      null,
      const Point(0.0, -20.0),
      const Point(900.0, 60.0),
    ]) {
      final geometry = measureFace(
        _contour(),
        _eyes,
        browLine: _brow,
        noseBase: nose,
      )!;
      expect(geometry.coverage, FaceMeasurementCoverage.contourAndEyes);
      expect(geometry.browToNoseShare, isNull);
      expect(geometry.toJson(), isNot(contains('browToNoseShare')));
    }
  });

  test(
    'degenerate contours, displaced eyes, and extreme roll are rejected',
    () {
      final crossed = _contour();
      final point = crossed[3];
      crossed[3] = crossed[18];
      crossed[18] = point;
      expect(measureFace(crossed, _eyes), isNull);
      final duplicate = _contour()..[1] = _contour().first;
      expect(measureFace(duplicate, _eyes), isNull);
      final nonFinite = _contour()..[2] = const Point(double.infinity, 0);
      expect(measureFace(nonFinite, _eyes), isNull);
      expect(measureFace(_contour(), [_eyes.first, _eyes.first]), isNull);
      expect(
        measureFace(_contour(), const [Point(-145.0, 0.0), Point(-90.0, 0.0)]),
        isNull,
      );
      expect(
        measureFace(_contour(), const [Point(-40.0, -20.0), Point(40.0, 20.0)]),
        isNull,
      );
    },
  );

  test(
    'legacy and current results round-trip without a database migration',
    () {
      const legacy = FaceGeometry(
        lengthToWidth: 1.4,
        eyeSpacing: .4,
        sideDifference: .04,
        shape: FaceShape.oval,
      );
      final current = measureFace(
        _contour(),
        _eyes,
        browLine: _brow,
        noseBase: _nose,
      )!;
      expect(
        FaceGeometry.fromJson(legacy.toJson())?.coverage,
        FaceMeasurementCoverage.legacy,
      );
      expect(
        FaceGeometry.fromJson(current.toJson())?.toJson(),
        current.toJson(),
      );
      expect(
        FaceGeometry.fromJson({...current.toJson(), 'lowerContourWidth': 0}),
        isNull,
      );
      expect(
        FaceGeometry.fromJson({...current.toJson(), 'browToNoseShare': 1}),
        isNull,
      );
    },
  );

  test(
    'capture channels propagate optional measurements only for the front photo',
    () {
      List<double> pair(Point<double> point) => [point.x, point.y];
      final data = <String, Object?>{
        'photo': Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]),
        'outline': _contour().map(pair).toList(),
        'eyes': _eyes.map(pair).toList(),
        'browLine': pair(_brow),
        'noseBase': pair(_nose),
      };
      final front = decodeCapture(data, CaptureAngle.front) as AcceptedCapture;
      final side = decodeCapture(data, CaptureAngle.side) as AcceptedCapture;
      expect(
        front.geometry?.coverage,
        FaceMeasurementCoverage.verticalLandmarks,
      );
      expect(side.geometry, isNull);
      final partial = decodeCapture({
        ...data,
        'noseBase': [0, double.nan],
      }, CaptureAngle.front);
      expect(
        (partial as AcceptedCapture).geometry?.coverage,
        FaceMeasurementCoverage.contourAndEyes,
      );
      final rejected = decodeCapture({
        ...data,
        'issue': 'bright',
      }, CaptureAngle.front);
      expect((rejected as RejectedCapture).issue, ScanIssue.bright);
    },
  );
}
