import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// How the app's lists move.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  // Voice Access scrolls with pointers of unknown kind.
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.unknown,
  };

  /// Leaves the controller of a list that moves sideways where a hit test finds
  /// it, for the pages around the list to ask whether it moves on.
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final built = super.buildOverscrollIndicator(context, child, details);
    return axisDirectionToAxis(details.direction) == Axis.horizontal
        ? MetaData(metaData: details.controller, child: built)
        : built;
  }
}
