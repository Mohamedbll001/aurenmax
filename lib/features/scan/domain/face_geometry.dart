import 'dart:math';

enum FaceShape { oval, round, square, oblong, heart, diamond, uncertain }

class FaceGeometry {
  const FaceGeometry({
    required this.lengthToWidth,
    required this.eyeSpacing,
    required this.sideDifference,
    required this.shape,
  });

  final double lengthToWidth;
  final double eyeSpacing;

  /// Mean difference in horizontal width on either side of the eye midpoint,
  /// divided by width. This describes a single photo under its capture pose.
  final double sideDifference;
  final FaceShape shape;

  Map<String, Object> toJson() => {
    'version': 1,
    'lengthToWidth': lengthToWidth,
    'eyeSpacing': eyeSpacing,
    'sideDifference': sideDifference,
    'shape': shape.name,
  };

  static FaceGeometry? fromJson(Object? data) {
    if (data is! Map || data['version'] != 1) return null;
    final length = _fraction(data['lengthToWidth'], 0.7, 2.4);
    final spacing = _fraction(data['eyeSpacing'], 0.2, 0.65);
    final difference = _fraction(data['sideDifference'], 0, 0.38);
    final shape = FaceShape.values
        .where((value) => value.name == data['shape'])
        .firstOrNull;
    if (length == null ||
        spacing == null ||
        difference == null ||
        shape == null) {
      return null;
    }
    return FaceGeometry(
      lengthToWidth: length,
      eyeSpacing: spacing,
      sideDifference: difference,
      shape: shape,
    );
  }
}

double? _fraction(Object? data, double start, double end) {
  if (data is! num || !data.isFinite || data < start || data > end) return null;
  return data.toDouble();
}

FaceGeometry? measureFace(
  List<Point<double>> outline,
  List<Point<double>> eyes,
) {
  if (outline.length != 36 || eyes.length != 2) return null;
  if ([...outline, ...eyes].any((p) => !p.x.isFinite || !p.y.isFinite)) {
    return null;
  }
  final sorted = [...eyes]..sort((a, b) => a.x.compareTo(b.x));
  final delta = sorted[1] - sorted[0];
  if (delta.x <= 0) return null;
  final radians = atan2(delta.y, delta.x);
  if (radians.abs() > pi / 12) return null;
  final center = (sorted[0] + sorted[1]) * 0.5;
  final aligned = [
    for (final point in outline)
      Point(
        (point.x - center.x) * cos(radians) +
            (point.y - center.y) * sin(radians),
        (point.y - center.y) * cos(radians) -
            (point.x - center.x) * sin(radians),
      ),
  ];
  final y = aligned.map((p) => p.y);
  final top = y.reduce(min);
  final height = y.reduce(max) - top;
  if (height < 100 || top >= 0 || top + height <= 0) return null;

  final sections = [
    for (final level in [0.28, 0.42, 0.55, 0.67, 0.77])
      _section(aligned, top + height * level),
  ];
  if (sections.any((section) => section == null)) return null;
  final spans = sections.cast<({double left, double right})>();
  final widths = spans.map((span) => span.right - span.left).toList();
  final width = widths.sublist(1, 4).reduce(max);
  final lengthToWidth = height / width;
  final spacing = delta.distanceTo(const Point(0, 0)) / width;
  if (width < 90 ||
      spacing < 0.2 ||
      spacing > 0.65 ||
      lengthToWidth < 0.7 ||
      lengthToWidth > 2.4) {
    return null;
  }
  final meanDifference =
      spans
          .map((span) => (span.right + span.left).abs() / width)
          .reduce((a, b) => a + b) /
      spans.length;
  if (meanDifference > 0.38) return null;
  return FaceGeometry(
    lengthToWidth: lengthToWidth,
    eyeSpacing: spacing,
    sideDifference: meanDifference,
    shape: _shape(lengthToWidth, widths.first / width, widths.last / width),
  );
}

({double left, double right})? _section(List<Point<double>> outline, double y) {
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

FaceShape _shape(double length, double upper, double lower) {
  if (length >= 1.53 && upper >= 0.82 && lower >= 0.68) {
    return FaceShape.oblong;
  }
  if (upper >= 0.92 && lower <= 0.73) return FaceShape.heart;
  if (upper <= 0.82 && lower <= 0.75) return FaceShape.diamond;
  if (length <= 1.32 && upper >= 0.84 && lower >= 0.89) {
    return FaceShape.square;
  }
  if (length <= 1.20 && upper >= 0.84 && lower >= 0.76 && lower <= 0.84) {
    return FaceShape.round;
  }
  if (length >= 1.26 &&
      length <= 1.47 &&
      upper >= 0.84 &&
      lower >= 0.76 &&
      lower <= 0.87) {
    return FaceShape.oval;
  }
  return FaceShape.uncertain;
}
