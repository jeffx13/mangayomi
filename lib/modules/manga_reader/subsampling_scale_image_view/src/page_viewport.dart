import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/coordinate_transformer.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_types.dart';

/// Where a page's picture is in its view: its scale and place, their limits,
/// and the moves between them. Listeners are told of every move.
class PageViewport extends ChangeNotifier {
  PageViewport({
    required TickerProvider vsync,
    required this._wideRotation,
    required this._fitType,
  }) {
    _animation = AnimationController(vsync: vsync, duration: ShioriMotion.enter)
      ..addListener(_animationFrame);
  }

  final int Function() _wideRotation;
  final ScaleType Function() _fitType;

  /// Screen pixels per pixel of the picture.
  double scale = 1.0;

  /// The picture's top-left corner in the view.
  ui.Offset translation = ui.Offset.zero;

  /// The view's size.
  ui.Size size = ui.Size.zero;

  /// The picture's size, in the file's pixels.
  int sWidth = 0;
  int sHeight = 0;

  int get rotation => rotationForPage(_wideRotation(), sWidth, sHeight);

  CoordinateTransformer get transformer => _transformerAt(scale, translation);

  CoordinateTransformer _transformerAt(double scale, ui.Offset translation) =>
      CoordinateTransformer(
        scale: scale,
        vTranslate: translation,
        rotation: rotation,
        sWidth: sWidth,
        sHeight: sHeight,
      );

  /// The view's size under [constraints], a side without a bound following the
  /// picture's shape, or [screen]'s side while that isn't known.
  ui.Size sizeFor(BoxConstraints constraints, ui.Size screen) {
    final height = constraints.maxHeight.isFinite
        ? constraints.maxHeight
        : (sHeight > 0 && sWidth > 0 && constraints.maxWidth.isFinite)
        ? (constraints.maxWidth * sHeight / sWidth)
        : (constraints.minHeight > 0 ? constraints.minHeight : screen.height);
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : (sHeight > 0 && sWidth > 0 && height.isFinite)
        ? (height * sWidth / sHeight)
        : (constraints.minWidth > 0 ? constraints.minWidth : screen.width);
    return ui.Size(width, height);
  }

  /// The scale that fits the picture as asked.
  double get minScale {
    final upright = _transformerAt(1, ui.Offset.zero);
    return calculateMinScaleForType(
      effWidth: upright.effectiveSWidth.toDouble(),
      effHeight: upright.effectiveSHeight.toDouble(),
      viewSize: size,
      effectiveScaleType: _fitType(),
    );
  }

  double get maxScale => minScale * 8.0;

  double clampScale(double scale) => max(minScale, min(maxScale, scale));

  ui.Offset clampTranslation(ui.Offset translation, double scale) =>
      clampPanTranslation(
        translate: translation,
        scale: scale,
        rotation: rotation,
        sWidth: sWidth,
        sHeight: sHeight,
        viewSize: size,
      );

  /// The point of the picture in the middle of the view.
  ui.Offset get center =>
      transformer.viewToSource(ui.Offset(size.width / 2, size.height / 2));

  /// Where the picture goes to have [center] in the middle at [scale]; past its
  /// edges only where [withinEdges] is off.
  ui.Offset translationFor(
    double scale,
    ui.Offset center, {
    bool withinEdges = true,
  }) {
    final point = _transformerAt(scale, ui.Offset.zero).sourceToView(center);
    final middle = ui.Offset(
      size.width / 2 - point.dx,
      size.height / 2 - point.dy,
    );
    return withinEdges ? clampTranslation(middle, scale) : middle;
  }

  /// The picture's size on screen, as the view shows it (rotation applied).
  ui.Size get shownSize {
    final transformer = this.transformer;
    return ui.Size(
      transformer.effectiveSWidth * scale,
      transformer.effectiveSHeight * scale,
    );
  }

  /// Fits the picture in the middle of the view. Tells no listener.
  void fit() {
    final upright = _transformerAt(1, ui.Offset.zero);
    scale = minScale;
    translation = ui.Offset(
      (size.width - (upright.effectiveSWidth * scale)) / 2,
      (size.height - (upright.effectiveSHeight * scale)) / 2,
    );
  }

  void moveTo(double scale, ui.Offset translation) {
    this.scale = scale;
    this.translation = translation;
    notifyListeners();
  }

  late final AnimationController _animation;
  Animation<double>? _scaleAnimation;
  Animation<ui.Offset>? _translationAnimation;

  bool get isAnimating => _animation.isAnimating;

  void stop() => _animation.stop();

  void animateTo(
    double toScale,
    ui.Offset toTranslation,
    Duration duration, {
    Curve curve = Curves.easeOutCubic,
  }) {
    final curved = CurvedAnimation(parent: _animation, curve: curve);
    _scaleAnimation = Tween(begin: scale, end: toScale).animate(curved);
    _translationAnimation = Tween(
      begin: translation,
      end: toTranslation,
    ).animate(curved);
    _animation.duration = duration;
    _animation.reset();
    _animation.forward();
  }

  void _animationFrame() {
    final toScale = _scaleAnimation, toTranslation = _translationAnimation;
    if (toScale == null || toTranslation == null) return;
    moveTo(toScale.value, toTranslation.value);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}
