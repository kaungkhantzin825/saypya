import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants.dart';

/// One destination in a [GlassBottomNav].
class NavDestination {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavDestination({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// The floating pill navigation bar.
///
/// Extracted from `home_screen.dart` and `guest_home_screen.dart`, which held
/// near-identical copies of this markup — and identical light-theme bugs: a
/// dark blur-20 shadow and a translucent fill that both vanished against the
/// near-white scaffold.
///
/// The active colour defaults to [AppConstants.tealDeep] rather than cyan,
/// because cyan on white is only about 2:1 contrast and the 11px labels were
/// effectively unreadable.
///
/// Follows the Material 3 navigation-bar pattern: a tonal "pill" indicator
/// behind the selected icon, a label for every destination, and a light haptic
/// on tap. Each destination is a >=48dp target and exposes a `selected`
/// semantic so screen readers announce the current tab.
class GlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavDestination> destinations;
  final Color activeColor;

  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.destinations,
    this.activeColor = AppConstants.tealDeep,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 68,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
          color: AppConstants.cardDark,
          borderRadius: BorderRadius.circular(AppConstants.radiusXl),
          border: Border.all(color: AppConstants.outlineVariant),
          boxShadow: AppConstants.navShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: List.generate(
              destinations.length,
              (index) => Expanded(child: _item(context, index)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index) {
    final destination = destinations[index];
    final isSelected = currentIndex == index;

    return Semantics(
      button: true,
      selected: isSelected,
      label: destination.label,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(index);
        },
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppConstants.motionMedium,
              curve: AppConstants.motionEmphasized,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                // M3 indicator: a tonal container, not a tinted wash.
                color: isSelected
                    ? AppConstants.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              ),
              child: Icon(
                isSelected ? destination.activeIcon : destination.icon,
                color: isSelected ? activeColor : AppConstants.textSecondary,
                size: 23,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : AppConstants.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
