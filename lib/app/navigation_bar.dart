import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'theme/app_colors.dart';
import 'theme/app_typography.dart';

/// Floating pill bottom navigation for the four main tabs.
class AppNavigationBar extends StatelessWidget {
  final StatefulNavigationShell shell;

  const AppNavigationBar({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      _NavSpec(Icons.home_outlined, Icons.home_rounded, l10n.tabHome),
      _NavSpec(Icons.camera_alt_outlined, Icons.camera_alt_rounded, l10n.scan),
      _NavSpec(
        Icons.trending_up_rounded,
        Icons.trending_up_rounded,
        l10n.progress,
      ),
      _NavSpec(
        Icons.person_outline_rounded,
        Icons.person_rounded,
        l10n.tabProfile,
      ),
    ];
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: .16),
              blurRadius: 28,
              offset: const Offset(0, -6),
            ),
            const BoxShadow(
              color: Color(0x99000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: AppColors.surface.withValues(alpha: .97),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavItem(
                      spec: items[i],
                      selected: i == shell.currentIndex,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        FocusManager.instance.primaryFocus?.unfocus();
                        shell.goBranch(
                          i,
                          initialLocation: i == shell.currentIndex,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavSpec {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _NavSpec(this.icon, this.selectedIcon, this.label);
}

class _NavItem extends StatelessWidget {
  final _NavSpec spec;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final labelStyle = DefaultTextStyle.of(context).style
        .merge(AppTypography.labelSmall);
    return Semantics(
      button: true,
      selected: selected,
      label: spec.label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Center(
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      width: 44,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: selected ? AppGradients.accent : null,
                        color: selected ? null : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppColors.accent.withValues(alpha: .4),
                                  blurRadius: 16,
                                  offset: const Offset(0, 5),
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        selected ? spec.selectedIcon : spec.icon,
                        size: 23,
                        color: selected
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: Curves.easeOut,
                      style: labelStyle.copyWith(
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.accentSoft
                            : AppColors.textSecondary,
                      ),
                      child: Text(
                        spec.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
