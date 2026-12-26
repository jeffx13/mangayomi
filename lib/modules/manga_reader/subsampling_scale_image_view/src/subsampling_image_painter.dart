import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/tiling_engine.dart';
import 'package:mangayomi/modules/manga_reader/utils/page_sharpen.dart';

// A render object of its own: CustomPaint allocates a painter at every frame.
class SubsamplingImageRenderWidget extends LeafRenderObjectWidget {
  final TilingEngine tilingEngine;
  final double scale;
  final ui.Offset vTranslate;
  final int rotation;
  final int sWidth;
  final int sHeight;
  final Color? color;
  final BlendMode? colorBlendMode;
  final FilterQuality filterQuality;
  final Sharpening? sharpening;
  final Size preferredSize;

  const SubsamplingImageRenderWidget({
    super.key,
    required this.tilingEngine,
    required this.scale,
    required this.vTranslate,
    required this.rotation,
    required this.sWidth,
    required this.sHeight,
    this.color,
    this.colorBlendMode,
    required this.filterQuality,
    this.sharpening,
    required this.preferredSize,
  });

  @override
  RenderSubsamplingImage createRenderObject(BuildContext context) {
    return RenderSubsamplingImage(
      tilingEngine: tilingEngine,
      scale: scale,
      vTranslate: vTranslate,
      rotation: rotation,
      sWidth: sWidth,
      sHeight: sHeight,
      color: color,
      colorBlendMode: colorBlendMode,
      filterQuality: filterQuality,
      sharpening: sharpening,
      preferredSize: preferredSize,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSubsamplingImage renderObject,
  ) {
    renderObject
      ..tilingEngine = tilingEngine
      ..scale = scale
      ..vTranslate = vTranslate
      ..rotation = rotation
      ..sWidth = sWidth
      ..sHeight = sHeight
      ..color = color
      ..colorBlendMode = colorBlendMode
      ..filterQuality = filterQuality
      ..sharpening = sharpening
      ..preferredSize = preferredSize;
  }
}

class RenderSubsamplingImage extends RenderBox {
  RenderSubsamplingImage({
    required this._tilingEngine,
    required this._scale,
    required this._vTranslate,
    required this._rotation,
    required this._sWidth,
    required this._sHeight,
    this._color,
    this._colorBlendMode,
    required this._filterQuality,
    this._sharpening,
    required this._preferredSize,
  });

  TilingEngine _tilingEngine;
  TilingEngine get tilingEngine => _tilingEngine;
  set tilingEngine(TilingEngine value) {
    if (_tilingEngine == value) return;
    _tilingEngine = value;
    markNeedsPaint();
  }

  double _scale;
  double get scale => _scale;
  set scale(double value) {
    if (_scale == value) return;
    _scale = value;
    markNeedsPaint();
  }

  ui.Offset _vTranslate;
  ui.Offset get vTranslate => _vTranslate;
  set vTranslate(ui.Offset value) {
    if (_vTranslate == value) return;
    _vTranslate = value;
    markNeedsPaint();
  }

  int _rotation;
  int get rotation => _rotation;
  set rotation(int value) {
    if (_rotation == value) return;
    _rotation = value;
    markNeedsPaint();
  }

  int _sWidth;
  int get sWidth => _sWidth;
  set sWidth(int value) {
    if (_sWidth == value) return;
    _sWidth = value;
    markNeedsLayout();
  }

  int _sHeight;
  int get sHeight => _sHeight;
  set sHeight(int value) {
    if (_sHeight == value) return;
    _sHeight = value;
    markNeedsLayout();
  }

  Color? _color;
  Color? get color => _color;
  set color(Color? value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  BlendMode? _colorBlendMode;
  BlendMode? get colorBlendMode => _colorBlendMode;
  set colorBlendMode(BlendMode? value) {
    if (_colorBlendMode == value) return;
    _colorBlendMode = value;
    markNeedsPaint();
  }

  FilterQuality _filterQuality;
  FilterQuality get filterQuality => _filterQuality;
  set filterQuality(FilterQuality value) {
    if (_filterQuality == value) return;
    _filterQuality = value;
    markNeedsPaint();
  }

  Sharpening? _sharpening;
  Sharpening? get sharpening => _sharpening;
  set sharpening(Sharpening? value) {
    if (_sharpening == value) return;
    _sharpening = value;
    markNeedsPaint();
  }

  Size _preferredSize;
  Size get preferredSize => _preferredSize;
  set preferredSize(Size value) {
    if (_preferredSize == value) return;
    _preferredSize = value;
    markNeedsLayout();
  }

  // Smoothed edges would leave a faint seam between neighbouring tiles.
  final Paint _paint = Paint()..isAntiAlias = false;

  @override
  void performLayout() {
    size = constraints.constrain(_preferredSize);
  }

  @override
  bool hitTestSelf(ui.Offset position) => true;

  @override
  void paint(PaintingContext context, ui.Offset offset) {
    if (_sWidth == 0 || _sHeight == 0) return;

    final canvas = context.canvas;
    canvas.save();

    canvas.translate(offset.dx, offset.dy);

    canvas.translate(_vTranslate.dx, _vTranslate.dy);
    canvas.scale(_scale, _scale);

    if (_rotation == 90) {
      canvas.rotate(pi / 2);
      canvas.translate(0.0, -_sHeight.toDouble());
    } else if (_rotation == 180) {
      canvas.rotate(pi);
      canvas.translate(-_sWidth.toDouble(), -_sHeight.toDouble());
    } else if (_rotation == 270) {
      canvas.rotate(-pi / 2);
      canvas.translate(-_sWidth.toDouble(), 0.0);
    }

    _paint.filterQuality = _filterQuality;

    if (_color != null) {
      _paint.colorFilter = ColorFilter.mode(
        _color!,
        _colorBlendMode ?? BlendMode.srcIn,
      );
    } else {
      _paint.colorFilter = null;
    }

    final sortedKeys = _tilingEngine.sortedKeys;

    for (final sampleSize in sortedKeys) {
      final tiles = _tilingEngine.tileMap[sampleSize] ?? [];
      for (final tile in tiles) {
        if (tile.visible && tile.image != null) {
          final srcRect = ui.Rect.fromLTWH(
            0.0,
            0.0,
            tile.image!.width.toDouble(),
            tile.image!.height.toDouble(),
          );

          drawPageImage(
            canvas,
            tile.image!,
            srcRect,
            tile.sRect,
            _paint,
            how: _sharpening,
            shown: _scale,
          );
        }
      }
    }

    canvas.restore();
  }
}
