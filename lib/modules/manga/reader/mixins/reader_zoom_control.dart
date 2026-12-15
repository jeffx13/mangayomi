import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/modules/manga/reader/utils/double_page_zoom_pan.dart';
import 'package:photo_view/photo_view.dart';

/// Manages single-page and double-page zoom state, keyboard zoom steps,
/// and pan navigation across zoomed double-page spreads.
mixin ReaderZoomControl<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, TickerProviderStateMixin<T> {
  final Map<int, ssiv.SubsamplingScaleImageViewController> pageControllers = {};
  final Map<int, PhotoViewController> doublePageControllers = {};

  /// The scale a double spread had before the keyboard zoomed it, so
  /// zooming back out stops there.
  final Map<int, double> _doublePageBaseScale = {};

  late final DoublePagePanAnimator panAnimator = DoublePagePanAnimator(this);
  static const DoublePageZoomNavigation _zoomNav = DoublePageZoomNavigation();

  bool isCurrentPageZoomed = false;

  int? get currentZoomPageViewIndex;
  bool get isReverseHorizontalForZoom;
  bool get isDoublePageActiveForZoom;
  int pageViewToActualIndexForZoom(int pageViewIndex);
  void handlePageNavigationFromZoom({required bool forward});

  void disposeZoomControl() {
    panAnimator.dispose();
    for (final controller in pageControllers.values) {
      controller.dispose();
    }
    pageControllers.clear();
  }

  void handleNextPageZoomed() {
    final controller = doublePageControllers[currentZoomPageViewIndex];
    if (controller == null) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final scale = controller.scale ?? 1.0;
    final maxX = screenWidth * (scale - 1.0) / 2.0;

    final targetDx = _zoomNav.nextPanTarget(
      dx: controller.position.dx,
      maxX: maxX,
      step: screenWidth * 0.4,
      isReverseHorizontal: isReverseHorizontalForZoom,
    );
    if (targetDx == null) {
      handlePageNavigationFromZoom(forward: true);
    } else {
      panAnimator.animateTo(
        controllerLookup: () => doublePageControllers[currentZoomPageViewIndex],
        targetDx: targetDx,
      );
    }
  }

  void handlePreviousPageZoomed() {
    final controller = doublePageControllers[currentZoomPageViewIndex];
    if (controller == null) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final scale = controller.scale ?? 1.0;
    final maxX = screenWidth * (scale - 1.0) / 2.0;

    final targetDx = _zoomNav.previousPanTarget(
      dx: controller.position.dx,
      maxX: maxX,
      step: screenWidth * 0.4,
      isReverseHorizontal: isReverseHorizontalForZoom,
    );
    if (targetDx == null) {
      handlePageNavigationFromZoom(forward: false);
    } else {
      panAnimator.animateTo(
        controllerLookup: () => doublePageControllers[currentZoomPageViewIndex],
        targetDx: targetDx,
      );
    }
  }

  /// Zooms the page on show by [factor] from the keyboard, about its centre:
  /// the single page through its image view, a double spread through its
  /// photo view. The continuous modes zoom with the pointer only.
  void zoomBy(double factor) {
    final index = currentZoomPageViewIndex ?? 0;
    final spread = doublePageControllers[index];
    if (isDoublePageActiveForZoom && spread != null) {
      final current = spread.scale ?? 1.0;
      final base = _doublePageBaseScale[index] ??= current;
      final next = (current * factor).clamp(base, base * 8);
      if (next <= base * 1.01) {
        _doublePageBaseScale.remove(index);
        spread.reset();
      } else {
        spread.scale = next;
      }
      return;
    }
    final page = pageControllers[pageViewToActualIndexForZoom(index)];
    if (page == null || !page.isReady) return;
    final next = (page.scale * factor).clamp(page.minScale, page.minScale * 8);
    page.animateScaleAndCenter(
      next,
      page.center ?? Offset(page.sWidth / 2, page.sHeight / 2),
    );
  }

  /// Fits the page on show again, as it opened.
  void zoomReset() {
    final index = currentZoomPageViewIndex ?? 0;
    final spread = doublePageControllers[index];
    if (isDoublePageActiveForZoom && spread != null) {
      _doublePageBaseScale.remove(index);
      spread.reset();
      return;
    }
    pageControllers[pageViewToActualIndexForZoom(index)]?.resetScaleAndCenter();
  }

  void updateZoomStateForIndex(int index) {
    if (index == pageViewToActualIndexForZoom(currentZoomPageViewIndex ?? 0)) {
      updateZoomState();
    }
  }

  /// Takes the zoom of the page on show, also once that is another page.
  void updateZoomState() {
    if (!mounted) return;
    final zoomed = _isZoomed(currentZoomPageViewIndex ?? 0);
    if (isCurrentPageZoomed != zoomed) {
      setState(() => isCurrentPageZoomed = zoomed);
    }
  }

  bool _isZoomed(int pageViewIndex) {
    if (isDoublePageActiveForZoom) {
      return (doublePageControllers[pageViewIndex]?.scale ?? 1) > 1.01;
    }
    final page = pageControllers[pageViewIndex];
    if (page == null) return false;
    // A double tap's drag-to-zoom counts as zoomed so the PageView leaves
    // the drag to the image.
    return page.scale > page.minScale * 1.01 || page.isQuickZooming;
  }

  /// Fits every page but the one on show to the screen again. For once the
  /// pages are still: a zoomed one is in sight while it is turned.
  void fitPagesLeft() {
    final shown = currentZoomPageViewIndex;
    for (final index in pageControllers.keys) {
      if (index != shown && _isZoomed(index)) {
        pageControllers[index]!.resetScaleAndCenter();
      }
    }
    for (final MapEntry(key: index, value: spread)
        in doublePageControllers.entries) {
      if (index != shown && (spread.scale ?? 1) > 1.01) {
        spread
          ..scale = 1
          ..position = Offset.zero;
      }
    }
  }
}
