import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Ambient violet wash used behind primary screens.
///
/// Gradients only: no blur filters, so scrolling stays cheap.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.page),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const PositionedDirectional(
            top: -120,
            end: -100,
            child: IgnorePointer(
              child: SizedBox.square(
                dimension: 300,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.glow,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          const PositionedDirectional(
            bottom: -140,
            start: -110,
            child: IgnorePointer(
              child: SizedBox.square(
                dimension: 260,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.glow,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Compact overline + heading row with optional trailing content.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.overline,
    this.trailing,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? overline;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (overline case final label?) ...[
                    Text(label, style: AppTypography.overline),
                    const SizedBox(height: 4),
                  ],
                  Text(title, style: AppTypography.h2),
                ],
              ),
            ),
            if (trailing case final widget?) ...[
              const SizedBox(width: 12),
              widget,
            ],
          ],
        ),
      ),
    );
  }
}

/// Rounded card with a subtle border and an optional gradient or tap action.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.gradient,
    this.borderColor,
    this.radius = 24,
    this.onTap,
    this.elevated = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final content = Padding(padding: padding, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? (gradient == null ? AppColors.surface : null),
        gradient: gradient,
        borderRadius: shape,
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: .13),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
                const BoxShadow(
                  color: Color(0x4D000000),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(onTap: onTap, borderRadius: shape, child: content),
      ),
    );
  }
}

/// Small semantic capsule for counts and status labels.
class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.label,
    this.icon,
    this.tone = AppColors.accentSoft,
    this.filled = false,
  });

  final String label;
  final IconData? icon;
  final Color tone;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: filled ? .18 : .09),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withValues(alpha: filled ? .42 : .24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final glyph?) ...[
            Icon(glyph, size: 14, color: tone),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: tone,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Soft icon tile used to anchor headings and list rows.
class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.accentSoft,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(size * .34),
        border: Border.all(color: color.withValues(alpha: .22)),
      ),
      child: Icon(icon, size: size * .48, color: color),
    );
  }
}

/// Animated progress line that respects the platform's reduce-motion setting.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color = AppColors.accent,
    this.trackColor = AppColors.surfaceVariant,
    this.semanticsLabel,
  });

  final double value;
  final double height;
  final Color color;
  final Color trackColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final target = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (context, animated, _) => LinearProgressIndicator(
          value: animated,
          minHeight: height,
          backgroundColor: trackColor,
          color: color,
          semanticsLabel: semanticsLabel,
        ),
      ),
    );
  }
}

/// Localized state panel for loading, empty and error content.
class AppStatePanel extends StatelessWidget {
  const AppStatePanel({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.hourglass_empty_rounded,
    this.actionLabel,
    this.onAction,
    this.loading = false,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: loading,
      child: AppSurface(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.accentLowOpacity,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: .24),
                  ),
                ),
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(17),
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : Icon(icon, color: AppColors.accentSoft, size: 28),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: AppTypography.h3),
            if (message case final body?) ...[
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Soft informational note used for limitations, privacy and honest-claim copy.
class AppInfoNote extends StatelessWidget {
  const AppInfoNote({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.tone = AppColors.accentSoft,
  });

  final String message;
  final String? title;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: .07),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: tone.withValues(alpha: .2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 19, color: tone),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title case final heading?) ...[
                    Text(
                      heading,
                      style: AppTypography.h3.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    message,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header used at the top of bottom sheets, with an optional trailing action.
class AppSheetHeader extends StatelessWidget {
  const AppSheetHeader({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.tone = AppColors.accentSoft,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color tone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Row(
        children: [
          AppIconBadge(icon: icon, color: tone, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.h2),
                if (subtitle case final info?) ...[
                  const SizedBox(height: 2),
                  Text(info, style: AppTypography.bodyMedium),
                ],
              ],
            ),
          ),
          if (trailing case final action?) ...[
            const SizedBox(width: 8),
            action,
          ],
        ],
      ),
    );
  }
}

/// Compact metric used in report and challenge summaries.
class AppMetric extends StatelessWidget {
  const AppMetric({
    super.key,
    required this.label,
    required this.value,
    this.tone = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metric.copyWith(color: tone),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall,
          ),
        ],
      ),
    );
  }
}
