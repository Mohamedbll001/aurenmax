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
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surfaceElevated, AppColors.accentDeep],
          ),
          border: Border.all(
            color: AppColors.accentSoft.withValues(alpha: .42),
          ),
          borderRadius: BorderRadius.circular(size * .3),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: .28),
              blurRadius: size * .34,
              offset: Offset(0, size * .12),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(size * .22),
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
      ..color = const Color(0xfffbf9ff)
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
      stroke..color = const Color(0xffd8cbff),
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
        const SizedBox(height: 18),
        Semantics(
          label: 'AurenMax',
          child: ExcludeSemantics(
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.textPrimary,
                  AppColors.accentSoft,
                  AppColors.accent,
                ],
                stops: [0, .62, 1],
              ).createShader(bounds),
              child: Text(
                'AurenMax',
                style: AppTypography.h1.copyWith(
                  color: Colors.white,
                  letterSpacing: -.9,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
