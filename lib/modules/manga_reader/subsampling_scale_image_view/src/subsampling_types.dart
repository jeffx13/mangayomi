import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/coordinate_transformer.dart';

enum LoadState { loading, completed, failed }

/// What [loadStateChanged] is told, as extended_image tells it.
class SubsamplingImageState {
  const SubsamplingImageState({
    required this.loadState,
    this.loadingProgress,
    required this._reLoadCallback,
  });

  final LoadState loadState;

  final ImageChunkEvent? loadingProgress;

  final VoidCallback _reLoadCallback;

  void reLoadImage() => _reLoadCallback();
}

enum ScaleType {
  /// Fits the entire image to be visible (default behavior)
  centerInside,

  /// Fits to fill the view, cropping the edges
  centerCrop,

  fitWidth,

  fitHeight,

  /// Displays the image at its original size (1:1 pixels)
  originalSize,

  /// fitWidth if portrait, fitHeight if landscape
  smartFit,
}

double calculateMinScaleForType({
  required double effWidth,
  required double effHeight,
  required ui.Size viewSize,
  required ScaleType effectiveScaleType,
}) {
  final double scaleX = viewSize.width / effWidth;
  final double scaleY = viewSize.height / effHeight;

  switch (effectiveScaleType) {
    case ScaleType.centerInside:
      return min(scaleX, scaleY);
    case ScaleType.centerCrop:
      return max(scaleX, scaleY);
    case ScaleType.fitWidth:
      return scaleX;
    case ScaleType.fitHeight:
      return scaleY;
    case ScaleType.originalSize:
      return 1.0;
    case ScaleType.smartFit:
      return effHeight > effWidth ? scaleX : scaleY;
  }
}

ui.Offset clampPanTranslation({
  required ui.Offset translate,
  required double scale,
  required int rotation,
  required int sWidth,
  required int sHeight,
  required ui.Size viewSize,
}) {
  final transformer = CoordinateTransformer(
    scale: scale,
    vTranslate: translate,
    rotation: rotation,
    sWidth: sWidth,
    sHeight: sHeight,
  );

  final double imageWidth = transformer.effectiveSWidth * scale;
  final double imageHeight = transformer.effectiveSHeight * scale;

  double tx = translate.dx;
  double ty = translate.dy;

  if (imageWidth <= viewSize.width) {
    tx = (viewSize.width - imageWidth) / 2;
  } else {
    tx = max(viewSize.width - imageWidth, min(0.0, tx));
  }
  if (imageHeight <= viewSize.height) {
    ty = (viewSize.height - imageHeight) / 2;
  } else {
    ty = max(viewSize.height - imageHeight, min(0.0, ty));
  }

  return ui.Offset(tx, ty);
}
