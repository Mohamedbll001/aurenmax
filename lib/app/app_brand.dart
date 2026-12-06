import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_typography.dart';

class AppBrandMark extends StatelessWidget {
  const AppBrandMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.lerp(AppColors.surface, AppColors.accent, 0.15),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Padding(
          padding: EdgeInsets.all(size * 0.24),
          child: const CustomPaint(painter: _BrandGlyph()),
        ),
      ),
    );
  }
}

class _BrandGlyph extends CustomPainter {
  const _BrandGlyph();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    final stroke = Paint()
      ..color = const Color(0xfff5efff)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(7, 39)
        ..lineTo(24, 8)
        ..lineTo(41, 39),
      stroke,
    );
    canvas.drawLine(
      const Offset(14, 30),
      const Offset(33, 30),
      stroke..color = const Color(0xffb59aff),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BrandGlyph oldDelegate) => false;
}

class AppBrandLockup extends StatelessWidget {
  const AppBrandLockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppBrandMark(size: 84),
        const SizedBox(height: 16),
        Text(
          'AurenMax',
          style: AppTypography.h1.copyWith(letterSpacing: -0.8),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        ),
      ],
    );
  }
}
