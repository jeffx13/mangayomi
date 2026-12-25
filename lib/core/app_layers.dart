import 'package:flutter/widgets.dart';

/// The app keeps its place in one [Stack] whether covered or not: moved, the
/// router is rebuilt and every page loses its state.
class AppLayers extends StatelessWidget {
  const AppLayers({
    super.key,
    required this.app,
    this.outOfSight = const SizedBox.shrink(),
    this.covers = const [],
    this.appInert = false,
  });

  final Widget app;

  /// What goes on whatever page the app shows, and draws nothing.
  final Widget outOfSight;

  /// Keeps focus and screen readers out of the app under a cover.
  final bool appInert;

  /// Bottom to top, each keyed: the lock screen keeps its state as the secure
  /// cover comes over it while the user authenticates.
  final List<Widget> covers;

  @override
  Widget build(BuildContext context) {
    assert(
      covers.every((cover) => cover.key != null),
      'Every cover needs a key',
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        outOfSight,
        KeyedSubtree(
          key: const ValueKey(AppLayers),
          child: ExcludeFocus(
            excluding: appInert,
            child: ExcludeSemantics(excluding: appInert, child: app),
          ),
        ),
        ...covers,
      ],
    );
  }
}
