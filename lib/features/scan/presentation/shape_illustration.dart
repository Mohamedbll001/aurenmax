import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../domain/face_geometry.dart';

/// A schematic of the named category. Never reconstructs a saved face.
class ShapeIllustration extends StatelessWidget {
  const ShapeIllustration(this.shape, {super.key});

  final FaceShape shape;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(96, 112),
      painter: _ShapePainter(shape),
    ),
  );
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.shape);

  final FaceShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()..shader = AppGradients.glow.createShader(bounds),
    );
    canvas.translate(48, 56);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.accentSoft;

    // Each half runs from forehead to chin. Mirror it across the centre.
    final edge = switch (shape) {
      FaceShape.round =>
        Path()
          ..moveTo(0, -42)
          ..cubicTo(56, -42, 56, 42, 0, 42),
      FaceShape.square =>
        Path()
          ..moveTo(0, -44)
          ..cubicTo(38, -44, 38, -33, 38, 0)
          ..lineTo(36, 26)
          ..quadraticBezierTo(35, 44, 0, 44),
      FaceShape.oblong =>
        Path()
          ..moveTo(0, -51)
          ..cubicTo(31, -51, 31, -28, 31, 0)
          ..cubicTo(31, 37, 20, 51, 0, 51),
      FaceShape.heart =>
        Path()
          ..moveTo(0, -43)
          ..cubicTo(32, -52, 46, -30, 38, 0)
          ..quadraticBezierTo(32, 25, 0, 47),
      FaceShape.diamond =>
        Path()
          ..moveTo(0, -48)
          ..quadraticBezierTo(22, -48, 28, -28)
          ..lineTo(41, -2)
          ..lineTo(26, 26)
          ..lineTo(0, 48),
      FaceShape.oval =>
        Path()
          ..moveTo(0, -48)
          ..cubicTo(58, -48, 38, 48, 0, 48),
      FaceShape.uncertain => null,
    };
    for (final sign in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(sign, 1);
      if (edge != null) {
        canvas.drawPath(
          Path.from(edge)..close(),
          Paint()..color = AppColors.accentLowOpacity,
        );
        canvas.drawPath(edge, line..strokeWidth = 2.2);
      } else {
        // Neutral framing marks avoid assigning an outline to an uncertain scan.
        for (final y in [-1.0, 1.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(28, 39 * y)
              ..lineTo(40, 39 * y)
              ..lineTo(40, 26 * y),
            line..strokeWidth = 2,
          );
        }
      }
      line.strokeWidth = 1.5;
      canvas.drawPath(
        Path()
          ..moveTo(6, -12)
          ..quadraticBezierTo(16, -18, 27, -12)
          ..moveTo(7, -4)
          ..quadraticBezierTo(17, -12, 25, -4)
          ..quadraticBezierTo(17, 2, 7, -4)
          ..moveTo(0, 25)
          ..quadraticBezierTo(6, 26, 11, 22)
          ..quadraticBezierTo(5, 19, 0, 21),
        line,
      );
      canvas.drawCircle(
        const Offset(16, -5),
        2.3,
        Paint()..color = AppColors.textPrimary,
      );
      canvas.restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(-3, 11)
        ..quadraticBezierTo(0, 14, 4, 11),
      line,
    );
    line
      ..strokeWidth = .8
      ..color = AppColors.accentSoft.withValues(alpha: .5);
    for (int x = -44; x < 44; x += 5) {
      canvas.drawLine(Offset(x.toDouble(), -5), Offset(x + 2.0, -5), line);
    }
  }

  @override
  bool shouldRepaint(_ShapePainter oldDelegate) => oldDelegate.shape != shape;
}
