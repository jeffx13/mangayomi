import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/nav_item.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// The tab bar across the whole width of the screen, down to its lower edge:
/// with names, or small and without them.
class DockedNavBar extends StatelessWidget {
  const DockedNavBar({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onSelected,
    this.named = true,
  });

  final List<NavigationDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelected;
  final bool named;

  @override
  Widget build(BuildContext context) {
    final height = tabBarHeight(
      context,
      named ? TabBarStyle.plain : TabBarStyle.small,
    );
    final inset = MediaQuery.paddingOf(context).bottom;
    // Where the icons sit: above what the system keeps. An iPhone's home
    // indicator is thin enough for them to come down toward it a little.
    final padding = named
        ? (isIOS && inset >= 4
              ? EdgeInsets.only(top: 6, bottom: inset - 4)
              : EdgeInsets.only(bottom: inset))
        : (isIOS && inset >= 8
              ? EdgeInsets.only(top: 8, bottom: math.max(0, height - 40))
              : EdgeInsets.only(bottom: math.min(inset, 8)));
    return Material(
      color: context.shiori.color.ink1,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: tabNameMaxScale,
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, destination) in destinations.indexed)
                Expanded(
                  child: NavItem(
                    destination: destination,
                    selected: i == currentIndex,
                    index: i,
                    count: destinations.length,
                    named: named,
                    padding: padding,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
