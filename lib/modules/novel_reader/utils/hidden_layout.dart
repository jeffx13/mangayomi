import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays widgets out where nobody sees them, for the height they will have at
/// [width] once they are shown below the context given.
class HiddenLayout {
  HiddenLayout(BuildContext context, {required double width})
    : _media = MediaQuery.of(context),
      _direction = Directionality.of(context),
      _themes = InheritedTheme.capture(from: context, to: null),
      _box = RenderConstrainedBox(
        additionalConstraints: BoxConstraints.tightFor(width: width),
      ) {
    final root = _pipeline.rootNode = _Root(_box);
    root.scheduleInitialLayout();
  }

  final MediaQueryData _media;
  final TextDirection _direction;
  final CapturedThemes _themes;
  final RenderConstrainedBox _box;
  final _pipeline = PipelineOwner();
  final _focus = FocusManager();
  late final _owner = BuildOwner(focusManager: _focus);
  RenderObjectToWidgetElement<RenderBox>? _element;

  double heightOf(Widget widget) {
    final element = _element = RenderObjectToWidgetAdapter<RenderBox>(
      container: _box,
      child: MediaQuery(
        key: UniqueKey(),
        data: _media,
        child: Directionality(
          textDirection: _direction,
          child: _themes.wrap(widget),
        ),
      ),
    ).attachToRenderTree(_owner, _element);
    _owner.buildScope(element);
    _pipeline.flushLayout();
    _owner.finalizeTree();
    return _box.size.height;
  }

  void dispose() {
    heightOf(const SizedBox());
    _pipeline.rootNode = null;
    _focus.dispose();
  }
}

class _Root extends RenderBox with RenderObjectWithChildMixin<RenderBox> {
  _Root(RenderBox box) {
    child = box;
  }

  @override
  BoxConstraints get constraints => const BoxConstraints();

  @override
  void performLayout() {
    child!.layout(constraints);
    size = constraints.smallest;
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  Rect get paintBounds => Rect.zero;

  @override
  void debugAssertDoesMeetConstraints() {}

  @override
  void performResize() {}
}
