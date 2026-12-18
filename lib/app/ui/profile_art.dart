import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../shared/profile/profile_identity.dart';
import '../theme/app_colors.dart';

/// Banner gradients used by the profile hero, the picker and the public
/// preview. Kept as static gradients so scrolling never triggers a blur pass.
LinearGradient profileBannerGradient(ProfileBanner banner) => switch (banner) {
  ProfileBanner.aurora => const LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF3A2A78), Color(0xFF7C58E8), Color(0xFF1A1330)],
    stops: [0, .55, 1],
  ),
  ProfileBanner.ember => const LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF6A2B3B), Color(0xFFD9784A), Color(0xFF21101A)],
    stops: [0, .55, 1],
  ),
  ProfileBanner.tide => const LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF123E52), Color(0xFF2E8BA6), Color(0xFF0D1C2A)],
    stops: [0, .55, 1],
  ),
  ProfileBanner.midnight => const LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF221E58), Color(0xFF4A3B96), Color(0xFF0A0914)],
    stops: [0, .55, 1],
  ),
};

Color profileAvatarTone(ProfileAvatar avatar) => switch (avatar) {
  ProfileAvatar.star => const Color(0xFFD9CCFF),
  ProfileAvatar.moon => const Color(0xFFA9B6FF),
  ProfileAvatar.leaf => const Color(0xFF7DE0B8),
  ProfileAvatar.peak => const Color(0xFF8ADFFF),
  ProfileAvatar.flame => const Color(0xFFFFC46B),
  ProfileAvatar.crown => const Color(0xFFFFD37A),
};

Color _avatarDeep(ProfileAvatar avatar) => switch (avatar) {
  ProfileAvatar.star => const Color(0xFF5B3FD6),
  ProfileAvatar.moon => const Color(0xFF3946A8),
  ProfileAvatar.leaf => const Color(0xFF1F6E55),
  ProfileAvatar.peak => const Color(0xFF275C88),
  ProfileAvatar.flame => const Color(0xFFB84E2E),
  ProfileAvatar.crown => const Color(0xFF9A641B),
};

/// Original painted avatar medallion.
class ProfileAvatarArt extends StatelessWidget {
  const ProfileAvatarArt({super.key, required this.avatar, this.size = 48});

  final ProfileAvatar avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = profileAvatarTone(avatar);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tone, _avatarDeep(avatar)],
          ),
          border: Border.all(
            color: AppColors.textPrimary.withValues(alpha: .38),
            width: math.max(1, size * .035),
          ),
          boxShadow: [
            BoxShadow(
              color: tone.withValues(alpha: .26),
              blurRadius: size * .3,
              offset: Offset(0, size * .1),
            ),
          ],
        ),
        padding: EdgeInsets.all(size * .23),
        child: CustomPaint(painter: _AvatarGlyphPainter(avatar)),
      ),
    );
  }
}

class _AvatarGlyphPainter extends CustomPainter {
  const _AvatarGlyphPainter(this.avatar);

  final ProfileAvatar avatar;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = const Color(0xFF12101C)
      ..style = PaintingStyle.fill;
    final path = switch (avatar) {
      ProfileAvatar.star => _starPath(w, h),
      ProfileAvatar.moon => _moonPath(w, h),
      ProfileAvatar.leaf => _leafPath(w, h),
      ProfileAvatar.peak => _peakPath(w, h),
      ProfileAvatar.flame => _flamePath(w, h),
      ProfileAvatar.crown => _crownPath(w, h),
    };
    canvas.drawPath(path, paint);
  }

  Path _starPath(double w, double h) {
    final path = Path();
    final cx = w / 2;
    final cy = h / 2;
    final outer = math.min(w, h) * .5;
    final inner = outer * .42;
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final x = cx + radius * math.cos(angle);
      final y = cy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }

  Path _moonPath(double w, double h) {
    final outer = Rect.fromCircle(
      center: Offset(w * .52, h * .5),
      radius: math.min(w, h) * .46,
    );
    final cut = Rect.fromCircle(
      center: Offset(w * .72, h * .36),
      radius: math.min(w, h) * .4,
    );
    return Path.combine(
      PathOperation.difference,
      Path()..addOval(outer),
      Path()..addOval(cut),
    );
  }

  Path _leafPath(double w, double h) {
    return Path()
      ..moveTo(w * .16, h * .82)
      ..quadraticBezierTo(w * .12, h * .26, w * .84, h * .16)
      ..quadraticBezierTo(w * .9, h * .74, w * .16, h * .82)
      ..close();
  }

  Path _peakPath(double w, double h) {
    return Path()
      ..moveTo(w * .08, h * .82)
      ..lineTo(w * .38, h * .28)
      ..lineTo(w * .54, h * .52)
      ..lineTo(w * .7, h * .2)
      ..lineTo(w * .94, h * .82)
      ..close();
  }

  Path _flamePath(double w, double h) {
    return Path()
      ..moveTo(w * .5, h * .08)
      ..cubicTo(w * .8, h * .34, w * .88, h * .58, w * .7, h * .82)
      ..cubicTo(w * .6, h * .95, w * .3, h * .92, w * .22, h * .72)
      ..cubicTo(w * .12, h * .48, w * .36, h * .34, w * .5, h * .08)
      ..close();
  }

  Path _crownPath(double w, double h) {
    return Path()
      ..moveTo(w * .12, h * .78)
      ..lineTo(w * .2, h * .34)
      ..lineTo(w * .38, h * .56)
      ..lineTo(w * .5, h * .22)
      ..lineTo(w * .62, h * .56)
      ..lineTo(w * .8, h * .34)
      ..lineTo(w * .88, h * .78)
      ..close();
  }

  @override
  bool shouldRepaint(_AvatarGlyphPainter oldDelegate) =>
      oldDelegate.avatar != avatar;
}

/// Gradient banner wash with subtle original ornament lines.
class ProfileBannerSurface extends StatelessWidget {
  const ProfileBannerSurface({
    super.key,
    required this.banner,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.scrim = false,
  });

  final ProfileBanner banner;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Adds a soft dark wash so text stays readable on every preset.
  final bool scrim;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: profileBannerGradient(banner),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(painter: _BannerOrnamentPainter(banner)),
              ),
            ),
            if (scrim)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.background.withValues(alpha: .08),
                        AppColors.background.withValues(alpha: .46),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _BannerOrnamentPainter extends CustomPainter {
  const _BannerOrnamentPainter(this.banner);

  final ProfileBanner banner;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: .14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final soft = Paint()..color = Colors.white.withValues(alpha: .06);
    final w = size.width;
    final h = size.height;
    switch (banner) {
      case ProfileBanner.aurora:
        for (var i = 0; i < 3; i++) {
          final path = Path()
            ..moveTo(-20, h * (.2 + i * .22))
            ..quadraticBezierTo(
              w * .45,
              h * (.02 + i * .26),
              w + 20,
              h * (.34 + i * .2),
            );
          canvas.drawPath(path, stroke);
        }
      case ProfileBanner.ember:
        for (var i = 0; i < 5; i++) {
          final cx = w * (.1 + i * .22);
          canvas.drawCircle(Offset(cx, h * .18), 26 - i * 3, soft);
        }
        canvas.drawPath(
          Path()
            ..moveTo(w * .05, h * .88)
            ..lineTo(w * .34, h * .42)
            ..lineTo(w * .58, h * .72)
            ..lineTo(w * .86, h * .26),
          stroke,
        );
      case ProfileBanner.tide:
        for (var i = 0; i < 4; i++) {
          final y = h * (.18 + i * .2);
          final path = Path()
            ..moveTo(-10, y)
            ..cubicTo(w * .22, y - 20, w * .36, y + 22, w * .58, y)
            ..cubicTo(w * .74, y - 16, w * .88, y + 12, w + 10, y);
          canvas.drawPath(path, stroke);
        }
      case ProfileBanner.midnight:
        final center = Offset(w * .82, h * .26);
        for (var i = 0; i < 4; i++) {
          canvas.drawCircle(center, 22.0 + i * 20, stroke);
        }
        for (var i = 0; i < 7; i++) {
          canvas.drawCircle(
            Offset(w * (.08 + i * .15), h * (.18 + (i % 3) * .24)),
            i.isEven ? 2.6 : 1.6,
            soft..color = Colors.white.withValues(alpha: .24),
          );
        }
    }
  }

  @override
  bool shouldRepaint(_BannerOrnamentPainter oldDelegate) =>
      oldDelegate.banner != banner;
}
