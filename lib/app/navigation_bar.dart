import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Floating pill bottom navigation for the five main tabs.
class AppNavigationBar extends StatelessWidget {
  final StatefulNavigationShell shell;

  const AppNavigationBar({super.key, required this.shell});

  static const _items = <_NavSpec>[
    _NavSpec(Icons.today_outlined, Icons.today, 'Today'),
    _NavSpec(Icons.camera_alt_outlined, Icons.camera_alt, 'Scan'),
    _NavSpec(Icons.chat_bubble_outline, Icons.chat_bubble, 'Coach'),
    _NavSpec(Icons.trending_up, Icons.trending_up, 'Progress'),
    _NavSpec(Icons.person_outline, Icons.person, 'Me'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          boxShadow: const [
            BoxShadow(
              color: Color(0xAA000000),
              blurRadius: 30,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: _NavItem(
                  spec: _items[i],
                  selected: i == shell.currentIndex,
                  onTap: () => shell.goBranch(
                    i,
                    initialLocation: i == shell.currentIndex,
                  ),
                ),
              ),
          ],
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
    final scheme = Theme.of(context).colorScheme;
    final color = selected
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: 0.6);
    return Semantics(
      button: true,
      selected: selected,
      label: spec.label,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(selected ? spec.selectedIcon : spec.icon, color: color),
                const SizedBox(height: 2),
                Text(
                  spec.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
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
