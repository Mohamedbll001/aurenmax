import 'dart:math';

enum FaceShape { oval, round, square, oblong, heart, diamond, uncertain }

enum FaceMeasurementCoverage { legacy, contourAndEyes, verticalLandmarks }

class FaceGeometry {
  const FaceGeometry({
    required this.lengthToWidth,
    required this.eyeSpacing,
    required this.sideDifference,
    required this.shape,
    this.lowerContourWidth,
    this.browToNoseShare,
  });

  final double lengthToWidth;
  final double eyeSpacing;

  /// Mean photo-plane left/right width difference about the eye midpoint.
  /// Version 2 normalizes each difference by its own cross-section width.
  final double sideDifference;
  final FaceShape shape;

  /// Width at 77% of the detected outline height, relative to the midface.
  final double? lowerContourWidth;

  /// Fraction of the brow-to-chin span occupied by the brow-to-nose span.
  final double? browToNoseShare;

  FaceMeasurementCoverage get coverage =>
      switch ((lowerContourWidth, browToNoseShare)) {
        (null, _) => FaceMeasurementCoverage.legacy,
        (_, null) => FaceMeasurementCoverage.contourAndEyes,
        _ => FaceMeasurementCoverage.verticalLandmarks,
      };

  Map<String, Object> toJson() => {
    'version': lowerContourWidth == null ? 1 : 2,
    'lengthToWidth': lengthToWidth,
    'eyeSpacing': eyeSpacing,
    'sideDifference': sideDifference,
    'shape': shape.name,
    'lowerContourWidth': ?lowerContourWidth,
    'browToNoseShare': ?browToNoseShare,
  };

  static FaceGeometry? fromJson(Object? data) {
    if (data is! Map) return null;
    final version = data['version'];
    if (version != 1 && version != 2) return null;
    final length = _fraction(data['lengthToWidth'], 0.7, 2.4);
    final spacing = _fraction(data['eyeSpacing'], 0.2, 0.65);
    final difference = _fraction(
      data['sideDifference'],
      0,
      version == 1 ? .38 : 1,
    );
    final shape = FaceShape.values
        .where((value) => value.name == data['shape'])
        .firstOrNull;
    final lower = version == 2 ? _positive(data['lowerContourWidth']) : null;
    final vertical = version == 2
        ? _fraction(data['browToNoseShare'], 0, 1)
        : null;
    if (length == null ||
        spacing == null ||
        difference == null ||
        shape == null ||
        (version == 2 && lower == null) ||
        (version == 2 &&
            data.containsKey('browToNoseShare') &&
            (vertical == null || vertical == 0 || vertical == 1))) {
      return null;
    }
    return FaceGeometry(
      lengthToWidth: length,
      eyeSpacing: spacing,
      sideDifference: difference,
      shape: shape,
      lowerContourWidth: lower,
      browToNoseShare: vertical,
    );
  }
}

double? _positive(Object? data) =>
    data is num && data.isFinite && data > 0 ? data.toDouble() : null;

double? _fraction(Object? data, double start, double end) {
  if (data is! num || !data.isFinite || data < start || data > end) return null;
  return data.toDouble();
}

typedef _Span = ({double left, double right});

FaceGeometry? measureFace(
  List<Point<double>> outline,
  List<Point<double>> eyes, {
  Point<double>? browLine,
  Point<double>? noseBase,
}) {
  if (outline.length != 36 ||
      eyes.length != 2 ||
      !outline.every(_finite) ||
      !eyes.every(_finite)) {
    return null;
  }
  final (leftEye, rightEye) = eyes[0].x < eyes[1].x
      ? (eyes[0], eyes[1])
      : (eyes[1], eyes[0]);
  final delta = rightEye - leftEye;
  if (delta.x <= 0) return null;
  final radians = atan2(delta.y, delta.x);
  if (radians.abs() > pi / 12) return null;
  final distance = delta.magnitude;
  if (distance == 0 || !distance.isFinite) return null;
  final center = leftEye + delta * .5;
  final c = cos(radians);
  final s = sin(radians);
  // Normalize to the eye-distance unit. The native gate owns pixel support
  // and yaw/pitch rejection. Rotation here only levels the image plane.
  Point<double> align(Point<double> point) {
    final x = (point.x - center.x) / distance;
    final y = (point.y - center.y) / distance;
    return Point(x * c + y * s, y * c - x * s);
  }

  final aligned = outline.map(align).toList();
  if (!aligned.every(_finite) || !_simpleContour(aligned)) return null;
  final eyeLine = _section(aligned, 0);
  if (eyeLine == null || eyeLine.left >= -.5 || eyeLine.right <= .5) {
    return null;
  }
  final y = aligned.map((p) => p.y);
  final top = y.reduce(min);
  final chin = y.reduce(max);
  final height = chin - top;
  if (height <= 0 || !height.isFinite) return null;

  final sections = <_Span>[];
  for (final level in [.28, .42, .55, .67, .77]) {
    final span = _section(aligned, top + height * level);
    if (span == null) return null;
    sections.add(span);
  }
  final widths = sections.map(_width).toList();
  final middle = widths.sublist(1, 4)..sort();
  final width = middle.last;
  final length = height / width;
  final spacing = 1 / width;
  if (_fraction(length, .7, 2.4) == null ||
      _fraction(spacing, .2, .65) == null) {
    return null;
  }
  final sideDifference =
      sections
          .map((span) => (span.right + span.left).abs() / _width(span))
          .reduce((a, b) => a + b) /
      sections.length;

  FaceShape classify(double reference) => _shape(
    height / reference,
    widths.first / reference,
    widths.last / reference,
  );
  final shape = classify(width);
  // If removing the widest middle section changes the heuristic category,
  // the fitted label depends on a single width sample.
  final stableShape = shape == classify(middle[1])
      ? shape
      : FaceShape.uncertain;
  final vertical =
      browLine != null &&
          noseBase != null &&
          _finite(browLine) &&
          _finite(noseBase)
      ? _verticalShare(aligned, align(browLine), align(noseBase), chin)
      : null;

  return FaceGeometry(
    lengthToWidth: length,
    eyeSpacing: spacing,
    sideDifference: sideDifference,
    shape: stableShape,
    lowerContourWidth: widths.last / width,
    browToNoseShare: vertical,
  );
}

bool _finite(Point<double> point) => point.x.isFinite && point.y.isFinite;

double _width(_Span span) => span.right - span.left;

double? _verticalShare(
  List<Point<double>> outline,
  Point<double> brow,
  Point<double> nose,
  double chin,
) {
  bool inside(Point<double> point) {
    final span = _section(outline, point.y);
    return span != null && point.x > span.left && point.x < span.right;
  }

  if (brow.y >= 0 ||
      nose.y <= 0 ||
      nose.y >= chin ||
      !inside(brow) ||
      !inside(nose)) {
    return null;
  }
  return (nose.y - brow.y) / (chin - brow.y);
}

_Span? _section(List<Point<double>> outline, double y) {
  final intersections = <double>[];
  for (var i = 0; i < outline.length; i++) {
    final a = outline[i];
    final b = outline[(i + 1) % outline.length];
    if ((a.y <= y && b.y > y) || (b.y <= y && a.y > y)) {
      intersections.add(a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y));
    }
  }
  if (intersections.length != 2) return null;
  final left = intersections.reduce(min);
  final right = intersections.reduce(max);
  return left < 0 && right > 0 ? (left: left, right: right) : null;
}

bool _simpleContour(List<Point<double>> points) {
  if (points.toSet().length != points.length) return false;
  for (var i = 0; i < points.length; i++) {
    final a = points[i];
    final b = points[(i + 1) % points.length];
    // Adjacent edges share an endpoint. Only test nonadjacent edges.
    for (var j = i + 2; j < points.length; j++) {
      if (i == 0 && j == points.length - 1) continue;
      if (_intersects(a, b, points[j], points[(j + 1) % points.length])) {
        return false;
      }
    }
  }
  return true;
}

bool _intersects(
  Point<double> a,
  Point<double> b,
  Point<double> c,
  Point<double> d,
) {
  double cross(Point<double> p, Point<double> q, Point<double> r) =>
      (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x);
  bool spans(double u, double v, double w, double x) =>
      max(min(u, v), min(w, x)) <= min(max(u, v), max(w, x));
  if (!spans(a.x, b.x, c.x, d.x) || !spans(a.y, b.y, c.y, d.y)) return false;
  return cross(a, b, c) * cross(a, b, d) <= 0 &&
      cross(c, d, a) * cross(c, d, b) <= 0;
}

FaceShape _shape(double length, double upper, double lower) {
  final matches = [
    if (length >= 1.53 && upper >= .82 && lower >= .68) FaceShape.oblong,
    if (upper >= .92 && lower <= .73) FaceShape.heart,
    if (upper <= .82 && lower <= .75) FaceShape.diamond,
    if (length <= 1.32 && upper >= .84 && lower >= .89) FaceShape.square,
    if (length <= 1.20 && upper >= .84 && lower >= .76 && lower <= .84)
      FaceShape.round,
    if (length >= 1.26 &&
        length <= 1.47 &&
        upper >= .84 &&
        lower >= .76 &&
        lower <= .87)
      FaceShape.oval,
  ];
  return matches.singleOrNull ?? FaceShape.uncertain;
}
