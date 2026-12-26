import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:shiori/shiori.dart';

import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/page_viewport.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/row_pan.dart';

/// The view a [SubsamplingScaleImageViewController] drives.
abstract interface class SubsamplingPageView {
  PageViewport get viewport;

  /// Whether the picture is laid out, so that it can be moved.
  bool get isLaidOut;

  /// Laid out, with something of it drawn.
  bool get isReady;

  bool get isQuickZooming;

  /// Fits the picture again, as it opened.
  void reset();
}

/// Controller for programmatic control of a page's picture.
class SubsamplingScaleImageViewController extends ChangeNotifier {
  SubsamplingPageView? _view;

  void attach(SubsamplingPageView view) => _view = view;

  /// Only [view]'s own detach counts: when a page moves to another slot, its
  /// replacement attaches before the old view is disposed.
  void detach(SubsamplingPageView view) {
    if (identical(_view, view)) _view = null;
  }

  /// The view moved its picture.
  void viewChanged() => notifyListeners();

  bool get isReady => _view?.isReady ?? false;
  double get scale => _view?.viewport.scale ?? 1.0;

  /// Whether a double tap's one-finger drag-to-zoom may start or is running:
  /// the surrounding PageView must not take the drag.
  bool get isQuickZooming => _view?.isQuickZooming ?? false;
  double get minScale => _view?.viewport.minScale ?? 1.0;
  int get sWidth => _view?.viewport.sWidth ?? 0;
  int get sHeight => _view?.viewport.sHeight ?? 0;

  /// The view's size on screen.
  ui.Size get viewSize => _view?.viewport.size ?? ui.Size.zero;

  /// The rotation the page is shown at: 0, 90, 180 or 270 degrees.
  int get rotation => _view?.viewport.rotation ?? 0;

  PageViewport? get _laidOut {
    final view = _view;
    return view != null && view.isLaidOut ? view.viewport : null;
  }

  /// The point of the picture in the middle of the view.
  ui.Offset? get center => _laidOut?.center;

  void resetScaleAndCenter() => _view?.reset();

  /// Animates to a scale and a point of the picture in the middle.
  void animateScaleAndCenter(
    double scale,
    ui.Offset center, {
    Duration duration = ShioriMotion.enter,
    bool withinEdges = true,
  }) {
    final viewport = _laidOut;
    if (viewport == null) return;
    final to = viewport.clampScale(scale);
    viewport.animateTo(
      to,
      viewport.translationFor(to, center, withinEdges: withinEdges),
      duration,
    );
  }

  bool canPanLeft() {
    final viewport = _laidOut;
    return viewport != null && max(0.0, -viewport.translation.dx) > 1.0;
  }

  bool canPanRight() {
    final viewport = _laidOut;
    if (viewport == null) return false;
    final right =
        viewport.shownSize.width +
        viewport.translation.dx -
        viewport.size.width;
    return right > 1.0;
  }

  bool canPanUp() {
    final viewport = _laidOut;
    return viewport != null && -viewport.translation.dy > 1.0;
  }

  bool canPanDown() {
    final viewport = _laidOut;
    if (viewport == null) return false;
    final below =
        viewport.shownSize.height +
        viewport.translation.dy -
        viewport.size.height;
    return below > 1.0;
  }

  void panLeft() => _panAcross(-1);

  void panRight() => _panAcross(1);

  void _panAcross(int screens) {
    final viewport = _laidOut;
    if (viewport == null) return;
    animateScaleAndCenter(
      viewport.scale,
      viewport.center.translate(
        screens * viewport.size.width / viewport.scale,
        0,
      ),
      duration: ShioriMotion.standard,
    );
  }

  /// Pans to the next row of the page, or the row above ([rowPanTarget]), so a
  /// page taller than the screen is read row by row.
  void panToRow({required bool down, required bool rightToLeft}) {
    final viewport = _laidOut;
    if (viewport == null) return;
    final scale = viewport.clampScale(viewport.scale);
    final target = rowPanTarget(
      translation: viewport.translation,
      shown: viewport.shownSize,
      view: viewport.size,
      down: down,
      rightToLeft: rightToLeft,
    );
    viewport.animateTo(
      scale,
      viewport.clampTranslation(target, scale),
      ShioriMotion.standard,
    );
  }

  /// Moves the picture by [delta] on screen, as a mouse wheel scrolls it; kept
  /// within its edges.
  void panBy(ui.Offset delta) {
    final viewport = _laidOut;
    if (viewport == null) return;
    final scale = viewport.clampScale(viewport.scale);
    viewport.moveTo(
      scale,
      viewport.clampTranslation(viewport.translation - delta, scale),
    );
  }
}
