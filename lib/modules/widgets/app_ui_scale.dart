import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// TVs report wildly different densities, so the TV is laid out
/// [referenceWidth] wide and scaled to fit; [scale] is the user's zoom.
class AppUiScale extends StatelessWidget {
  const AppUiScale({super.key, required this.child, this.scale = 1.0});

  final Widget child;
  final double scale;

  /// Logical width the TV UI is designed against. 1280 == what Android density
  /// 240 gives on a 1080p panel, the comfortable 10-foot reference.
  static const double referenceWidth = 1280.0;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final s = scale <= 0 ? 1.0 : scale;
    // Off-TV at 1.0 there is nothing to do; on TV we always normalize to the
    // reference width, so keep going.
    if (!isTv && s == 1.0) return child;

    // MediaQuery.size can differ from the real constraints on desktop.
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) return child;

        final double designWidth = isTv ? referenceWidth / s : w / s;
        // Convert real insets into design space so safe-area padding stays right.
        final ratio = designWidth / w;
        // Same aspect ratio as the box so the uniform fit never distorts.
        final designSize = Size(designWidth, h * ratio);

        // Under loose constraints the FittedBox shrinks to its child and leaves
        // the window's edges blank.
        return SizedBox(
          width: w,
          height: h,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox.fromSize(
              size: designSize,
              child: MediaQuery(
                data: mq.copyWith(
                  size: designSize,
                  padding: mq.padding * ratio,
                  viewPadding: mq.viewPadding * ratio,
                  viewInsets: mq.viewInsets * ratio,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
