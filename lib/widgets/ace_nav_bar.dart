import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_theme.dart';

/// One tab in [AceNavBar].
class AceNavItem {
  const AceNavItem({required this.label, required this.icon, required this.selectedIcon, this.badge = 0});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badge; // small number on the icon (0 = hidden)
}

/// CUSTOM COMPONENT: floating, animated bottom navigation bar.
///
/// The selected tab grows into a green gradient "pill" that shows its label,
/// the icon pops with a small bounce, and the other tabs show icons only.
/// Widths are worked out from the screen width, so it fits small phones.
class AceNavBar extends StatelessWidget {
  const AceNavBar({super.key, required this.items, required this.selectedIndex, required this.onSelected});

  final List<AceNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _duration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF131C2E) : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: (dark ? Colors.black : AppTheme.navy).withValues(alpha: dark ? 0.5 : 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            // The selected tab gets 2.4 shares of the width, the others 1 each.
            final unit = (c.maxWidth - 1) / (items.length - 1 + 2.4); // -1 avoids rounding overflow
            return Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  _NavButton(
                    item: items[i],
                    selected: i == selectedIndex,
                    width: i == selectedIndex ? unit * 2.4 : unit,
                    duration: _duration,
                    onTap: () {
                      if (i != selectedIndex) HapticFeedback.selectionClick();
                      onSelected(i);
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.width,
    required this.duration,
    required this.onTap,
  });

  final AceNavItem item;
  final bool selected;
  final double width;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = selected ? Colors.white : scheme.onSurfaceVariant;

    Widget icon = AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: Icon(
        selected ? item.selectedIcon : item.icon,
        key: ValueKey(selected),
        color: iconColor,
        size: 24,
      ),
    );
    // Small bounce each time the tab becomes selected.
    icon = TweenAnimationBuilder<double>(
      key: ValueKey('bounce-$selected'),
      tween: Tween(begin: selected ? 0.7 : 1, end: 1),
      duration: duration,
      curve: Curves.elasticOut,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: icon,
    );
    if (item.badge > 0) {
      icon = Badge(
        label: Text('${item.badge}'),
        backgroundColor: AppTheme.ballYellow,
        textColor: AppTheme.navy,
        child: icon,
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: item.badge > 0 ? '${item.label}, ${item.badge} to do' : item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            width: width,
            height: 68,
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              height: 46,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: selected
                    ? const LinearGradient(colors: [AppTheme.emerald, Color(0xFF10B981), AppTheme.emeraldBright])
                    : null,
                boxShadow: selected
                    ? [BoxShadow(color: AppTheme.emerald.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))]
                    : const [],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  // The label slides out next to the icon when selected.
                  Flexible(
                    child: AnimatedSize(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      child: selected
                          ? Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
