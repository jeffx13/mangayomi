import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/modules/manga_reader/utils/double_page_zoom_pan.dart';
import 'package:mangayomi/modules/manga_reader/widgets/strip_zoom.dart';
import 'package:photo_view/photo_view.dart';

/// The zoom of the pages: of each single page's image view and of each
/// spread's photo view, about the one on show.
class ReaderZoom {
  ReaderZoom(this.at, {required TickerProvider vsync, required this.onChanged})
    : _pan = DoublePagePanAnimator(vsync);

  final ReaderPosition at;

  /// Told that [isZoomed] changed.
  final VoidCallback onChanged;

  /// By the page's place among the pages.
  final pages = <int, ssiv.SubsamplingScaleImageViewController>{};

  /// By the spread's place in the view.
  final spreads = <int, PhotoViewController>{};

  /// The scale a spread had before the keyboard zoomed it, so zooming back out
  /// stops there.
  final _spreadBaseScale = <int, double>{};
  final DoublePagePanAnimator _pan;

  /// The continuous modes' zoom, over the whole strip.
  final strip = StripZoomHandle();

  bool isZoomed = false;

  PhotoViewController? get _spread => spreads[at.currentIndex];

  ssiv.SubsamplingScaleImageViewController? get page =>
      pages[at.math.pageViewToActualIndex(at.currentIndex)];

  /// The controller of the page at [index], made on first asking.
  ssiv.SubsamplingScaleImageViewController pageController(int index) =>
      pages.putIfAbsent(
        index,
        () => ssiv.SubsamplingScaleImageViewController()
          ..addListener(() {
            if (index == at.math.pageViewToActualIndex(at.currentIndex)) {
              update();
            }
          }),
      );

  void spreadController(
    int index,
    PhotoViewController controller,
    bool attached,
  ) {
    if (attached) {
      spreads[index] = controller;
    } else if (identical(spreads[index], controller)) {
      // A spread rebuilt under a new key registers its controller before the
      // old one is disposed: only that one's entry goes.
      spreads.remove(index);
    }
  }

  /// Pans the zoomed spread on show a step towards the next page, or the one
  /// before; false when it is at its edge and the page is to be turned.
  bool panSpread({required bool forward}) {
    final spread = _spread;
    if (spread == null) return true;
    final width = MediaQuery.of(at.context).size.width;
    final target = spreadPanTarget(
      dx: spread.position.dx,
      maxX: width * ((spread.scale ?? 1.0) - 1.0) / 2.0,
      step: width * 0.4,
      // Towards the reading direction: right to left, that is rightwards.
      towardPositive: at.mode.value.isRTL == forward,
    );
    if (target == null) return false;
    _pan.animateTo(controllerLookup: () => _spread, targetDx: target);
    return true;
  }

  /// Zooms the page on show, or the strip, by [factor] from the keyboard,
  /// about its centre.
  void zoomBy(double factor) {
    if (at.mode.value.isContinuous) return strip.zoomBy(factor);
    final index = at.currentIndex;
    final spread = _spread;
    if (at.isDoublePage && spread != null) {
      final current = spread.scale ?? 1.0;
      final base = _spreadBaseScale[index] ??= current;
      final next = (current * factor).clamp(base, base * 8);
      if (next <= base * 1.01) {
        _spreadBaseScale.remove(index);
        spread.reset();
      } else {
        spread.scale = next;
      }
      return;
    }
    final view = page;
    if (view == null || !view.isReady) return;
    final next = (view.scale * factor).clamp(view.minScale, view.minScale * 8);
    view.animateScaleAndCenter(
      next,
      view.center ?? Offset(view.sWidth / 2, view.sHeight / 2),
    );
  }

  /// Fits the page on show again, as it opened.
  void reset() {
    if (at.mode.value.isContinuous) return strip.reset();
    final spread = _spread;
    if (at.isDoublePage && spread != null) {
      _spreadBaseScale.remove(at.currentIndex);
      spread.reset();
      return;
    }
    page?.resetScaleAndCenter();
  }

  /// Takes the zoom of the page on show, also once that is another page.
  void update() {
    if (!at.context.mounted) return;
    final zoomed = _isZoomed(at.currentIndex);
    if (isZoomed == zoomed) return;
    isZoomed = zoomed;
    onChanged();
  }

  bool _isZoomed(int index) {
    if (at.isDoublePage) return (spreads[index]?.scale ?? 1) > 1.01;
    final view = pages[index];
    if (view == null) return false;
    // A double tap's drag-to-zoom counts as zoomed so the PageView leaves the
    // drag to the image.
    return view.scale > view.minScale * 1.01 || view.isQuickZooming;
  }

  /// Fits every page but the one on show to the screen again. For once the
  /// pages are still: a zoomed one is in sight while it is turned.
  void fitPagesLeft() {
    final shown = at.currentIndex;
    for (final MapEntry(key: index, value: view) in pages.entries) {
      if (index != shown && _isZoomed(index)) view.resetScaleAndCenter();
    }
    for (final MapEntry(key: index, value: spread) in spreads.entries) {
      if (index != shown && (spread.scale ?? 1) > 1.01) {
        spread
          ..scale = 1
          ..position = Offset.zero;
      }
    }
  }

  void dispose() {
    _pan.dispose();
    for (final controller in pages.values) {
      controller.dispose();
    }
    pages.clear();
  }
}
