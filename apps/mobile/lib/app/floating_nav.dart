import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';

class FloatingNavItem {
  const FloatingNavItem(this.icon, this.selectedIcon, this.label);
  final TablerIcon icon;
  final TablerIcon selectedIcon;
  final String label;
}

/// A floating, centered pill of destinations (phones). The selected item sits in a soft
/// indicator pill that morphs in; every item is at least 48 dp tall.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Center(
        heightFactor: 1,
        child: Material(
          color: scheme.surfaceContainerLow,
          elevation: 3,
          shadowColor: Colors.black.withValues(alpha: 0.25),
          shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, item) in items.indexed)
                  _NavItem(
                    item: item,
                    selected: i == selectedIndex,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelected(i);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.item, required this.selected, required this.onTap});
  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
          curve: const Cubic(0.2, 0.8, 0.2, 1),
          constraints: const BoxConstraints(minHeight: 52, minWidth: 56),
          padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 12, vertical: 8),
          decoration: ShapeDecoration(
            color: selected ? scheme.primaryContainer : Colors.transparent,
            shape: selected
                ? const StadiumBorder()
                : RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(selected ? item.selectedIcon : item.icon, size: 24, color: color),
              if (selected) ...[
                const SizedBox(width: 8),
                // The pill must fit four tabs on a phone at any text size. The icon and the
                // semantics label carry the meaning, so this visible label scales at most 1.3×.
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Text(
                    item.label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
