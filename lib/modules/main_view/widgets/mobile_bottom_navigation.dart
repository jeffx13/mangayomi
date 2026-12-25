import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/main_view/nav_destinations.dart';
import 'package:mangayomi/modules/main_view/widgets/listening_bar.dart';
import 'package:mangayomi/modules/widgets/docked_nav_bar.dart';
import 'package:mangayomi/modules/widgets/floating_nav_bar.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';

/// What lies along the foot of a tab: the tab bar, and over it the small bar of
/// a book heard with its page closed.
class MainMobileBottomNavigation extends StatelessWidget {
  const MainMobileBottomNavigation({
    super.key,
    required this.isLongPressed,
    required this.location,
    required this.currentIndex,
    required this.destinations,
    required this.onDestinationSelected,
    required this.style,
    this.shrink = 0,
    this.onWake,
  });

  final bool isLongPressed;
  final String? location;
  final int currentIndex;
  final List<NavigationDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final TabBarStyle style;
  final double shrink;
  final VoidCallback? onWake;

  @override
  Widget build(BuildContext context) {
    if (isLongPressed || !NavDestination.isTab(location)) {
      return const SizedBox.shrink();
    }
    // Two capsules of glass blur the page once.
    return BackdropGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListeningBar(),
          style == TabBarStyle.glass
              ? FloatingNavBar(
                  destinations: destinations,
                  currentIndex: currentIndex,
                  onSelected: onDestinationSelected,
                  shrink: shrink,
                  onWake: onWake,
                )
              : DockedNavBar(
                  destinations: destinations,
                  currentIndex: currentIndex,
                  onSelected: onDestinationSelected,
                  named: style == TabBarStyle.plain,
                ),
        ],
      ),
    );
  }
}
