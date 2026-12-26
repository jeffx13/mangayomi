import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Tells [onSize] after each layout how large its child is.
class Measured extends SingleChildRenderObjectWidget {
  const Measured({super.key, required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasured(onSize);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    // Turned the other way, the same size may take another side.
    (renderObject as _RenderMeasured)
      ..onSize = onSize
      ..markNeedsLayout();
  }
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onSize);

  ValueChanged<Size> onSize;

  @override
  void performLayout() {
    super.performLayout();
    final size = this.size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onSize(size);
    });
  }
}
