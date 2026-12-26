import 'dart:math' as math;

import 'package:mangayomi/utils/measured.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The upper edge of the panel open over a bar, on the screen.
final _panelTop = ValueNotifier<double?>(null);

/// Opens [child] on [glass] just over a bar, with nothing darkened, so that
/// what plays goes on in sight. A tap beside it closes it.
///
/// [bar] is where the bar stands on the screen given, asked again as that turns;
/// [glass] is told how much of itself to show as it comes and goes.
Future<void> showOverBar(
  BuildContext context, {
  required Rect? Function(RenderBox screen) bar,
  required Widget Function(BuildContext context, double shown, Widget child)
  glass,
  required Widget child,
}) async {
  var open = true;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: ShioriMotion.standard,
    transitionBuilder: (context, coming, _, child) => child,
    // The bar may only come up with it: its place is asked for with every step.
    pageBuilder: (context, coming, _) => AnimatedBuilder(
      animation: coming,
      builder: (context, child) {
        final shown = ShioriMotion.standardCurve.transform(coming.value);
        return _OverBar(
          bar: bar,
          onTop: (top) {
            if (open) _panelTop.value = top;
          },
          child: Transform.translate(
            offset: ShioriMotion.reducedOf(context)
                ? Offset.zero
                : Offset(0, ShioriSpace.s16 * (1 - shown)),
            child: glass(context, shown, child!),
          ),
        );
      },
      child: SingleChildScrollView(child: child),
    ),
  );
  open = false;
  _panelTop.value = null;
}

/// Fades [child] away while a panel over a bar reaches up to it, which its
/// shapes would shine through.
class ClearOfPanel extends StatefulWidget {
  const ClearOfPanel({super.key, required this.child});

  final Widget child;

  @override
  State<ClearOfPanel> createState() => _ClearOfPanelState();
}

class _ClearOfPanelState extends State<ClearOfPanel> {
  bool _reached = false;

  @override
  void initState() {
    super.initState();
    _panelTop.addListener(_look);
  }

  @override
  void dispose() {
    _panelTop.removeListener(_look);
    super.dispose();
  }

  void _look() {
    final top = _panelTop.value;
    final box = context.findRenderObject();
    final reached =
        top != null &&
        box is RenderBox &&
        box.hasSize &&
        box.localToGlobal(Offset(0, box.size.height)).dy > top;
    if (reached != _reached) setState(() => _reached = reached);
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: _reached,
    child: AnimatedOpacity(
      opacity: _reached ? 0 : 1,
      duration: ShioriMotion.of(context, ShioriMotion.standard),
      child: widget.child,
    ),
  );
}

class _OverBar extends StatelessWidget {
  const _OverBar({required this.bar, required this.onTop, required this.child});

  final Rect? Function(RenderBox screen) bar;
  final ValueChanged<double> onTop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return LayoutBuilder(
      // Laid out after the page below, whose bar has its new place by then.
      builder: (context, box) {
        final screen =
            Navigator.of(context).context.findRenderObject()! as RenderBox;
        final size = box.biggest;
        final at =
            bar(screen) ??
            Rect.fromLTRB(
              insets.left,
              size.height - insets.bottom,
              size.width - insets.right,
              size.height,
            );
        final foot = math.min(at.top, size.height - keyboard) - ShioriSpace.s4;
        final room = foot - insets.top - ShioriSpace.s8;
        return Stack(
          children: [
            Positioned(
              left: at.left,
              width: at.width,
              bottom: size.height - foot,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: room > 0 ? room : 0),
                child: Measured(
                  onSize: (size) => onTop(foot - size.height),
                  child: Material(
                    type: MaterialType.transparency,
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Where the widget of [key] stands on [screen].
Rect? placeOf(GlobalKey key, RenderBox screen) {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero, ancestor: screen) & box.size;
}
