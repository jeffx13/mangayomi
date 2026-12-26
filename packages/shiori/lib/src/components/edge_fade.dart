import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Fades out the side of [child], a row that scrolls, where more of it follows.
class EdgeFade extends StatefulWidget {
  const EdgeFade({super.key, required this.child});

  final Widget child;

  @override
  State<EdgeFade> createState() => _EdgeFadeState();
}

class _EdgeFadeState extends State<EdgeFade> {
  bool _moreLeft = false;
  bool _moreRight = false;

  bool _measure(ScrollMetrics metrics) {
    final before = metrics.extentBefore > 0.5;
    final after = metrics.extentAfter > 0.5;
    final reversed = metrics.axisDirection == AxisDirection.left;
    final left = reversed ? after : before;
    final right = reversed ? before : after;
    if (left != _moreLeft || right != _moreRight) {
      setState(() {
        _moreLeft = left;
        _moreRight = right;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _measure(n.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _measure(n.metrics),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) {
              final fade = (ShioriSpace.s32 / bounds.width).clamp(0.0, 0.5);
              // Only the alpha counts: it is what stays of the row.
              final shown = context.shiori.color.fg.withValues(alpha: 1);
              final gone = shown.withValues(alpha: 0);
              return LinearGradient(
                colors: [
                  _moreLeft ? gone : shown,
                  shown,
                  shown,
                  _moreRight ? gone : shown,
                ],
                stops: [0, fade, 1 - fade, 1],
              ).createShader(bounds);
            },
            child: widget.child,
          ),
        ),
      );
}
