import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/gamification/domain/habit_journey.dart';
import '../../l10n/app_localizations.dart';

/// Visual tiers for the original habit rank medals.
///
/// The domain enum keeps its stored `elite` value for compatibility; the UI
/// presents that top tier as Legend.
enum RankBadgeTier { bronze, silver, gold, platinum, diamond, master, legend }

RankBadgeTier rankTierFor(HabitRank rank) => switch (rank) {
  HabitRank.bronze => RankBadgeTier.bronze,
  HabitRank.silver => RankBadgeTier.silver,
  HabitRank.gold => RankBadgeTier.gold,
  HabitRank.platinum => RankBadgeTier.platinum,
  HabitRank.diamond => RankBadgeTier.diamond,
  HabitRank.master => RankBadgeTier.master,
  HabitRank.elite => RankBadgeTier.legend,
};

String rankTierLabel(AppLocalizations l10n, RankBadgeTier tier) =>
    switch (tier) {
      RankBadgeTier.bronze => l10n.habitRankBronze,
      RankBadgeTier.silver => l10n.habitRankSilver,
      RankBadgeTier.gold => l10n.habitRankGold,
      RankBadgeTier.platinum => l10n.habitRankPlatinum,
      RankBadgeTier.diamond => l10n.habitRankDiamond,
      RankBadgeTier.master => l10n.habitRankMaster,
      RankBadgeTier.legend => l10n.rankLegend,
    };

Color rankTierTone(RankBadgeTier tier) => switch (tier) {
  RankBadgeTier.bronze => const Color(0xFFD79A6A),
  RankBadgeTier.silver => const Color(0xFFC9CBDD),
  RankBadgeTier.gold => const Color(0xFFFFD37A),
  RankBadgeTier.platinum => const Color(0xFFA8E8F0),
  RankBadgeTier.diamond => const Color(0xFF9DB9FF),
  RankBadgeTier.master => const Color(0xFFC8A6FF),
  RankBadgeTier.legend => const Color(0xFFFFA6D8),
};

Color _tierDeep(RankBadgeTier tier) => switch (tier) {
  RankBadgeTier.bronze => const Color(0xFF7A4427),
  RankBadgeTier.silver => const Color(0xFF6A7189),
  RankBadgeTier.gold => const Color(0xFFA56B1F),
  RankBadgeTier.platinum => const Color(0xFF44818E),
  RankBadgeTier.diamond => const Color(0xFF465EB8),
  RankBadgeTier.master => const Color(0xFF6C43B8),
  RankBadgeTier.legend => const Color(0xFFB4477F),
};

/// Original, self-contained medal artwork drawn with Flutter paths.
class RankBadge extends StatelessWidget {
  const RankBadge({
    super.key,
    required this.tier,
    this.size = 64,
    this.muted = false,
    this.glow = false,
    this.label,
    this.selected,
  });

  final RankBadgeTier tier;
  final double size;

  /// Future or locked tiers stay visible but subdued.
  final bool muted;
  final bool glow;
  final String? label;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final art = CustomPaint(
      size: Size.square(size),
      painter: _RankBadgePainter(tier: tier, muted: muted, glow: glow),
    );
    final child = ExcludeSemantics(child: art);
    if (label == null) return child;
    return Semantics(
      label: label,
      selected: selected ?? false,
      image: true,
      child: child,
    );
  }
}

class _RankBadgePainter extends CustomPainter {
  const _RankBadgePainter({
    required this.tier,
    required this.muted,
    required this.glow,
  });

  final RankBadgeTier tier;
  final bool muted;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final tone = rankTierTone(tier);
    final deep = _tierDeep(tier);
    final alpha = muted ? .42 : 1.0;
    final center = const Offset(50, 50);

    if (glow && !muted) {
      final glowPaint = Paint()
        ..color = tone.withValues(alpha: .28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(center, 40, glowPaint);
    }

    // Outer medallion plate.
    final plate = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(tone, Colors.white, .18)!.withValues(alpha: alpha),
          tone.withValues(alpha: alpha),
          deep.withValues(alpha: alpha),
        ],
        stops: const [0, .48, 1],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100));
    canvas.drawCircle(center, 46, plate);

    // Metallic rim and inner bevel.
    canvas.drawCircle(
      center,
      45,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: muted ? .16 : .46),
    );
    canvas.drawCircle(
      center,
      36,
      Paint()
        ..color = const Color(0xFF15101F).withValues(alpha: muted ? .38 : .62),
    );
    canvas.drawCircle(
      center,
      36,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = tone.withValues(alpha: muted ? .3 : .7),
    );

    // Tier-specific ornaments on the outer plate.
    _paintRim(canvas, tier, tone, alpha, muted);

    // Emblem inside the dark centre.
    final emblem = Paint()
      ..style = PaintingStyle.fill
      ..color = (muted ? Color.lerp(tone, Colors.white, .25)! : tone)
          .withValues(alpha: muted ? .5 : 1);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF15101F).withValues(alpha: muted ? .22 : .55);
    _paintEmblem(canvas, tier, emblem, line, alpha);

    // Top glass highlight.
    canvas.drawArc(
      const Rect.fromLTWH(14, 12, 72, 72),
      math.pi * 1.06,
      math.pi * .52,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: muted ? .08 : .26),
    );
    canvas.restore();
  }

  void _paintRim(
    Canvas canvas,
    RankBadgeTier tier,
    Color tone,
    double alpha,
    bool muted,
  ) {
    final dot = Paint()
      ..color = Colors.white.withValues(alpha: muted ? .12 : .58);
    switch (tier) {
      case RankBadgeTier.bronze:
        for (final angle in [0.0, math.pi / 2, math.pi, math.pi * 1.5]) {
          canvas.drawCircle(
            Offset(50 + 41 * math.cos(angle), 50 + 41 * math.sin(angle)),
            1.9,
            dot,
          );
        }
      case RankBadgeTier.silver:
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3 + math.pi / 6;
          canvas.drawCircle(
            Offset(50 + 41.5 * math.cos(a), 50 + 41.5 * math.sin(a)),
            1.5,
            dot,
          );
        }
      case RankBadgeTier.gold:
        canvas.drawArc(
          const Rect.fromLTWH(9, 9, 82, 82),
          math.pi * 1.08,
          math.pi * .84,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: muted ? .1 : .42),
        );
        canvas.drawArc(
          const Rect.fromLTWH(9, 9, 82, 82),
          math.pi * .08,
          math.pi * .84,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: muted ? .1 : .42),
        );
      case RankBadgeTier.platinum:
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final p = Offset(50 + 41.5 * math.cos(a), 50 + 41.5 * math.sin(a));
          canvas.drawCircle(p, 1.6, dot);
        }
      case RankBadgeTier.diamond:
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2;
          final p = Offset(50 + 42 * math.cos(a), 50 + 42 * math.sin(a));
          canvas.drawCircle(p, 2.3, dot);
        }
      case RankBadgeTier.master:
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5;
          final p = Offset(50 + 41.5 * math.cos(a), 50 + 41.5 * math.sin(a));
          canvas.drawCircle(p, i.isEven ? 1.9 : 1.1, dot);
        }
      case RankBadgeTier.legend:
        canvas.drawArc(
          const Rect.fromLTWH(8, 8, 84, 84),
          0,
          math.pi * 2,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = tone.withValues(alpha: muted ? .2 : .65),
        );
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          canvas.drawCircle(
            Offset(50 + 42 * math.cos(a), 50 + 42 * math.sin(a)),
            1.5,
            dot,
          );
        }
    }
  }

  void _paintEmblem(
    Canvas canvas,
    RankBadgeTier tier,
    Paint emblem,
    Paint line,
    double alpha,
  ) {
    switch (tier) {
      case RankBadgeTier.bronze:
        _chevron(canvas, 50, 45, 17, 12, line, emblem);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(37, 58, 26, 4),
            const Radius.circular(2),
          ),
          emblem,
        );
      case RankBadgeTier.silver:
        _chevron(canvas, 50, 39, 16, 10, line, emblem);
        _chevron(canvas, 50, 52, 16, 10, line, emblem);
      case RankBadgeTier.gold:
        final crown = Path()
          ..moveTo(28, 60)
          ..lineTo(28, 38)
          ..lineTo(39, 48)
          ..lineTo(50, 31)
          ..lineTo(61, 48)
          ..lineTo(72, 38)
          ..lineTo(72, 60)
          ..close();
        canvas.drawPath(crown, emblem);
        canvas.drawPath(crown, line);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(31, 63, 38, 4),
            const Radius.circular(2),
          ),
          emblem,
        );
      case RankBadgeTier.platinum:
        final star = Path()
          ..moveTo(50, 26)
          ..quadraticBezierTo(54, 46, 74, 50)
          ..quadraticBezierTo(54, 54, 50, 74)
          ..quadraticBezierTo(46, 54, 26, 50)
          ..quadraticBezierTo(46, 46, 50, 26)
          ..close();
        canvas.drawPath(star, emblem);
        canvas.drawCircle(const Offset(50, 50), 5.5, line);
        canvas.drawCircle(
          const Offset(50, 50),
          3.6,
          Paint()..color = const Color(0xFFEAFBFF).withValues(alpha: alpha),
        );
      case RankBadgeTier.diamond:
        final gem = Path()
          ..moveTo(50, 27)
          ..lineTo(70, 42)
          ..lineTo(50, 74)
          ..lineTo(30, 42)
          ..close();
        canvas.drawPath(gem, emblem);
        final facet = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = const Color(0xFF15101F).withValues(alpha: .55);
        canvas.drawLine(const Offset(30, 42), const Offset(70, 42), facet);
        canvas.drawLine(const Offset(50, 27), const Offset(42, 42), facet);
        canvas.drawLine(const Offset(50, 27), const Offset(58, 42), facet);
        canvas.drawLine(const Offset(42, 42), const Offset(50, 74), facet);
        canvas.drawLine(const Offset(58, 42), const Offset(50, 74), facet);
      case RankBadgeTier.master:
        final wing = Path()
          ..moveTo(22, 44)
          ..quadraticBezierTo(34, 42, 43, 52)
          ..quadraticBezierTo(32, 52, 22, 58)
          ..close();
        canvas.drawPath(wing, emblem);
        final wingOther = Path()
          ..moveTo(78, 44)
          ..quadraticBezierTo(66, 42, 57, 52)
          ..quadraticBezierTo(68, 52, 78, 58)
          ..close();
        canvas.drawPath(wingOther, emblem);
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final radius = i.isEven ? 17.0 : 7.4;
          final angle = -math.pi / 2 + i * math.pi / 5;
          final p = Offset(
            50 + radius * math.cos(angle),
            49 + radius * math.sin(angle),
          );
          i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
        }
        star.close();
        canvas.drawPath(star, emblem);
        canvas.drawPath(star, line);
      case RankBadgeTier.legend:
        final ray = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = emblem.color;
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final inner = Offset(50 + 19 * math.cos(a), 50 + 19 * math.sin(a));
          final outer = Offset(50 + 26 * math.cos(a), 50 + 26 * math.sin(a));
          canvas.drawLine(inner, outer, ray);
        }
        final star = Path()
          ..moveTo(50, 27)
          ..lineTo(56, 44)
          ..lineTo(73, 50)
          ..lineTo(56, 56)
          ..lineTo(50, 73)
          ..lineTo(44, 56)
          ..lineTo(27, 50)
          ..lineTo(44, 44)
          ..close();
        canvas.drawPath(star, emblem);
        canvas.drawCircle(const Offset(50, 50), 5.2, line);
        canvas.drawCircle(
          const Offset(50, 50),
          3.2,
          Paint()..color = const Color(0xFFFFF3FB).withValues(alpha: alpha),
        );
    }
  }

  void _chevron(
    Canvas canvas,
    double cx,
    double top,
    double halfWidth,
    double height,
    Paint line,
    Paint fillPaint,
  ) {
    final path = Path()
      ..moveTo(cx - halfWidth, top + height)
      ..lineTo(cx, top)
      ..lineTo(cx + halfWidth, top + height)
      ..lineTo(cx + halfWidth - 5, top + height)
      ..lineTo(cx, top + 7)
      ..lineTo(cx - halfWidth + 5, top + height)
      ..close();
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(_RankBadgePainter oldDelegate) =>
      oldDelegate.tier != tier ||
      oldDelegate.muted != muted ||
      oldDelegate.glow != glow;
}
