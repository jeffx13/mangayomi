import 'package:flutter/widgets.dart';

/// Calls [onPulled] once a drag has pulled the scroll view in [child] back
/// past its start by [distance]. Only a drag begun at the start counts: one
/// that scrolls there from further on stops there.
class PullPastStart extends StatefulWidget {
  const PullPastStart({
    super.key,
    required this.distance,
    required this.onPulled,
    required this.child,
  });

  final double distance;
  final VoidCallback onPulled;
  final Widget child;

  @override
  State<PullPastStart> createState() => _PullPastStartState();
}

class _PullPastStartState extends State<PullPastStart> {
  /// How far the drag under way has pulled; null when it does not count.
  double? _pulled;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    switch (notification) {
      case ScrollStartNotification(:final metrics):
        _pulled = metrics.extentBefore == 0 ? 0 : null;
      case ScrollUpdateNotification() when _pulled != null:
        _pulled = 0;
      case OverscrollNotification(dragDetails: _?, :final overscroll):
        if (_pulled case final pulled? when overscroll < 0) {
          _pulled = pulled - overscroll;
          if (pulled - overscroll < widget.distance) break;
          _pulled = null;
          widget.onPulled();
        }
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.child,
      );
}
