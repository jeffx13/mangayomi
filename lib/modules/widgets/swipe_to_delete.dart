import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/widgets/finger_drag.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A line that one finger draws aside to show Delete at its end, which a tap
/// then does, as the Delete key and a screen reader's action do at once. A
/// finger the other way, or from the screen's end, is left to the page.
class SwipeToDelete extends StatefulWidget {
  const SwipeToDelete({
    super.key,
    required this.onDelete,
    required this.child,
    this.enabled = true,
  });

  final VoidCallback onDelete;
  final bool enabled;
  final Widget child;

  @override
  State<SwipeToDelete> createState() => _SwipeToDeleteState();
}

/// The line that shows its Delete; a touch anywhere else puts it back.
final _shown = ValueNotifier<State?>(null);

class _SwipeToDeleteState extends State<SwipeToDelete>
    with TickerProviderStateMixin {
  static const _button = Size(60, 44);
  static const _width = ShioriSpace.s8 + 60 + ShioriSpace.s16;

  /// How far the line is drawn aside: 1 shows the whole button.
  late final _aside = AnimationController(
    vsync: this,
    duration: ShioriMotion.standard,
  );

  /// The line's height, 0 once it is deleted.
  late final _height = AnimationController(
    vsync: this,
    duration: ShioriMotion.standard,
    value: 1,
  );

  bool get _open => _shown.value == this;

  @override
  void didUpdateWidget(SwipeToDelete oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _open) _settle(open: false);
  }

  @override
  void dispose() {
    if (_open) {
      // The other lines hear of it, which can't be told while one goes.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_shown.value == this) _shown.value = null;
      });
    }
    _aside.dispose();
    _height.dispose();
    super.dispose();
  }

  void _settle({required bool open}) {
    if (open) {
      _shown.value = this;
    } else if (_open) {
      _shown.value = null;
    }
    _aside.animateTo(
      open ? 1 : 0,
      duration: ShioriMotion.of(context, ShioriMotion.standard),
      curve: ShioriMotion.standardCurve,
    );
  }

  void _drag(DragUpdateDetails details, int way) {
    final before = _aside.value;
    _aside.value += details.primaryDelta! * way / _width;
    if ((before < 0.5) != (_aside.value < 0.5)) selectionHaptic();
  }

  void _letGo(DragEndDetails details, int way) {
    final speed = (details.primaryVelocity ?? 0) * way;
    _settle(open: speed == 0 ? _aside.value >= 0.5 : speed > 0);
  }

  Future<void> _delete() async {
    _shown.value = null;
    final delete = widget.onDelete;
    if (!ShioriMotion.reducedOf(context)) {
      // Ended early where the line scrolls away meanwhile.
      await _height.reverse().orCancel.onError((_, _) {});
    }
    delete();
  }

  @override
  Widget build(BuildContext context) {
    final way = Directionality.of(context) == TextDirection.rtl ? 1 : -1;
    final width = MediaQuery.widthOf(context);
    final line = RawGestureDetector(
      gestures: !widget.enabled
          ? const {}
          : {
              _DrawAside: GestureRecognizerFactoryWithHandlers<_DrawAside>(
                () => _DrawAside(debugOwner: this),
                (recognizer) => recognizer
                  ..way = way
                  ..back = (() => _aside.value > 0)
                  ..left = ((x) =>
                      way < 0 ? x > width - pageEdge : x < pageEdge)
                  ..onStart = ((_) => _aside.stop())
                  ..onUpdate = ((details) => _drag(details, way))
                  ..onEnd = ((details) => _letGo(details, way))
                  ..onCancel = (() => _settle(open: _open))
                  ..gestureSettings = MediaQuery.maybeGestureSettingsOf(
                    context,
                  ),
              ),
            },
      child: ValueListenableBuilder(
        valueListenable: _shown,
        child: widget.child,
        builder: (context, shown, child) => TapRegion(
          enabled: _open,
          onTapOutside: (_) => _settle(open: false),
          child: SizeTransition(
            sizeFactor: _height,
            child: AnimatedBuilder(
              animation: _aside,
              child: AbsorbPointer(
                // A tap on another line only puts this one back.
                absorbing: shown != null,
                child: child,
              ),
              builder: (context, child) => Stack(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _open ? () => _settle(open: false) : null,
                    child: Transform.translate(
                      offset: Offset(way * _aside.value * _width, 0),
                      child: child,
                    ),
                  ),
                  if (_aside.value > 0)
                    PositionedDirectional(
                      top: 0,
                      bottom: 0,
                      end: 0,
                      width: _width,
                      child: Transform.translate(
                        offset: Offset(way * (_aside.value - 1) * _width, 0),
                        child: _bin(context),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      customSemanticsActions: widget.enabled
          ? {CustomSemanticsAction(label: context.l10n.remove): widget.onDelete}
          : null,
      child: CallbackShortcuts(
        bindings: {
          if (widget.enabled)
            const SingleActivator(LogicalKeyboardKey.delete): widget.onDelete,
        },
        child: line,
      ),
    );
  }

  Widget _bin(BuildContext context) {
    final tone = context.shiori.color.error;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: ShioriSpace.s8,
        end: ShioriSpace.s16,
      ),
      child: Center(
        child: Tooltip(
          message: context.l10n.remove,
          child: Material(
            color: tone.background,
            borderRadius: BorderRadius.circular(ShioriShape.card),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _delete,
              child: SizedBox.fromSize(
                size: _button,
                child: Icon(Symbols.delete_rounded, color: tone.foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawAside extends FingerDrag {
  _DrawAside({super.debugOwner});

  /// Which way the finger goes that draws the line aside.
  int way = -1;

  /// Whether the line is aside, so that a finger may put it back.
  bool Function() back = () => false;

  /// Whether what begins at [x] is left to the page.
  bool Function(double x) left = (_) => false;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      (back() || !left(event.position.dx)) && super.isPointerAllowed(event);

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      fingers < 2 &&
      (back() || globalDistanceMoved * way > 0) &&
      super.hasSufficientGlobalDistanceToAccept(
        pointerDeviceKind,
        deviceTouchSlop,
      );
}
