import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/manga/reader/utils/reader_motion.dart';
import 'package:mangayomi/modules/manga/reader/utils/webtoon_scroll_physics.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga/reader/widgets/double_page_view.dart';
import 'package:mangayomi/modules/manga/reader/image_view_vertical.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga/reader/widgets/place_keeping_list_view.dart';
import 'package:mangayomi/modules/manga/reader/widgets/transition_view_vertical.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/manga/reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// A specialized [ScaleGestureRecognizer] for the webtoon reader.
///
/// When unzoomed ([canPanCallback] returns false), single-pointer pans are
/// rejected from the gesture arena so that normal 1-finger vertical scrolls
/// pass directly to the underlying scrollable widget without competition,
/// delay, or stutter.
///
/// Two-finger pinches (and 1-finger panning when already zoomed) are accepted
/// as normal scale gestures.
class WebtoonScaleGestureRecognizer extends ScaleGestureRecognizer {
  WebtoonScaleGestureRecognizer({
    super.debugOwner,
    super.supportedDevices,
    super.allowedButtonsFilter,
    this.canPanCallback,
  });

  bool Function()? canPanCallback;

  @visibleForTesting
  GestureDisposition resolveDisposition(GestureDisposition disposition) {
    if (disposition == GestureDisposition.accepted) {
      final canPan = canPanCallback?.call() ?? false;
      if (!canPan && pointerCount < 2) {
        return GestureDisposition.rejected;
      }
    }
    return disposition;
  }

  @override
  void resolve(GestureDisposition disposition) {
    super.resolve(resolveDisposition(disposition));
  }

  /// How far a pointer must move, while zoomed, before the pan claims the
  /// gesture. Under the list's own drag slop, so a zoomed page pans instead
  /// of the list scrolling, but above the jitter of a tap, so a double tap
  /// can still reset the zoom.
  static const double zoomedPanSlop = kTouchSlop / 2;

  final Map<int, Offset> _pointerDownAt = {};

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _pointerDownAt[event.pointer] = event.position;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent && canPanCallback?.call() == true) {
      final downAt = _pointerDownAt[event.pointer];
      if (downAt != null &&
          (event.position - downAt).distance > zoomedPanSlop) {
        resolve(GestureDisposition.accepted);
      }
    }
    super.handleEvent(event);
  }

  @override
  void stopTrackingPointer(int pointer) {
    _pointerDownAt.remove(pointer);
    super.stopTrackingPointer(pointer);
  }
}

/// The pages as one strip, read by scrolling.
class ImageViewWebtoon extends ConsumerStatefulWidget {
  final List<UChapDataPreload> pages;
  final ListController listController;
  final ScrollController scrollController;
  final Axis scrollDirection;
  final double minCacheExtent;
  final int initialScrollIndex;
  final ScrollPhysics physics;
  final Function(UChapDataPreload data) onLongPressData;
  final BackgroundColor backgroundColor;
  final bool isDoublePageMode;
  final bool isHorizontalContinuous;
  final ReaderMode readerMode;
  final int webtoonSidePadding;
  final bool showPageGaps;
  final bool reverse;
  final bool zoomOutDisabled;
  final bool doubleTapZoomEnabled;

  /// Told the size of a page in pixels, from its file or once it is decoded;
  /// true when the page was cut in parts and is gone.
  final bool Function(UChapDataPreload page, double width, double height)
  onPageSize;
  final VoidCallback onPageImageLoaded;

  /// A page of a spread loaded wider than tall.
  final VoidCallback onWidePageLoaded;

  /// The strip was scrolled by dragging the zoomed page past its edge.
  final VoidCallback onUserScroll;

  const ImageViewWebtoon({
    super.key,
    required this.pages,
    required this.listController,
    required this.scrollController,
    required this.scrollDirection,
    required this.minCacheExtent,
    required this.initialScrollIndex,
    required this.physics,
    required this.onLongPressData,
    required this.backgroundColor,
    required this.isDoublePageMode,
    required this.isHorizontalContinuous,
    required this.readerMode,
    this.webtoonSidePadding = 0,
    this.showPageGaps = true,
    this.reverse = false,
    this.zoomOutDisabled = false,
    this.doubleTapZoomEnabled = true,
    required this.onPageSize,
    required this.onPageImageLoaded,
    required this.onWidePageLoaded,
    required this.onUserScroll,
  });

  @override
  ConsumerState<ImageViewWebtoon> createState() => _ImageViewWebtoonState();
}

class _ImageViewWebtoonState extends ConsumerState<ImageViewWebtoon>
    with TickerProviderStateMixin {
  double _scale = 1.0;
  double _baseScale = 1.0;
  Offset _offset = Offset.zero;
  Offset _baseOffset = Offset.zero;
  Offset _pinchStartFocalPoint = Offset.zero;
  Offset _lastGlobalFocalPoint = Offset.zero;
  int _previousPointerCount = 0;

  // QuickScale (one-finger double-tap and drag zoom)
  bool _isQuickScaling = false;
  double _quickScaleLastY = 0.0;
  double _quickScaleLastDistance = -1.0;
  Offset? _quickScaleCenter;

  late final ValueNotifier<Matrix4> _transformNotifier;
  late final AnimationController _zoomAnimationController;

  double _animStartScale = 1.0;
  double _animTargetScale = 1.0;
  Offset _animStartOffset = Offset.zero;
  Offset _animTargetOffset = Offset.zero;
  Curve _animCurve = Curves.decelerate;

  Offset _doubleTapPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    if (widget.initialScrollIndex > 0) {
      void jump([int attempt = 0]) {
        if (!mounted) return;
        if (widget.listController.isAttached &&
            widget.scrollController.hasClients) {
          // Keep restoration index-based, like ScrollablePositionedList. The
          // controller accounts for reverse/RTL and estimated item extents.
          widget.listController.jumpToItem(
            index: widget.initialScrollIndex,
            scrollController: widget.scrollController,
            alignment: 0.0,
          );
          if (attempt < 5) {
            final range = widget.listController.visibleRange;
            if (range == null ||
                widget.initialScrollIndex < range.$1 ||
                widget.initialScrollIndex > range.$2) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                jump(attempt + 1);
              });
            }
          }
        } else if (attempt < 5) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            jump(attempt + 1);
          });
        }
      }

      WidgetsBinding.instance.addPostFrameCallback((_) => jump());
    }
    _transformNotifier = ValueNotifier(Matrix4.identity());
    final doubleTapAnimationValue = ref.read(
      doubleTapAnimationSpeedStateProvider,
    );
    _zoomAnimationController = AnimationController(
      vsync: this,
      duration: ReaderMotion.stripDoubleTapZoom(doubleTapAnimationValue),
    );
    _zoomAnimationController.addListener(() {
      final t = _zoomAnimationController.value;
      final curveVal = _animCurve.transform(t);
      _scale =
          _animStartScale + (_animTargetScale - _animStartScale) * curveVal;
      _offset =
          Offset.lerp(_animStartOffset, _animTargetOffset, curveVal) ?? _offset;
      _updateMatrix();
    });
  }

  void _updateMatrix() {
    _transformNotifier.value = Matrix4.diagonal3Values(_scale, _scale, 1.0)
      ..setTranslationRaw(_offset.dx, _offset.dy, 0.0);
  }

  Duration _doubleTapAnimationDuration() => ReaderMotion.stripDoubleTapZoom(
    ref.read(doubleTapAnimationSpeedStateProvider),
  );

  /// Decelerating by default, as a double tap and a fling do: the strip
  /// leaves at the speed it was given.
  void _animateTo(
    double targetScale,
    Offset targetOffset, {
    Duration? duration,
    Curve curve = Curves.decelerate,
  }) {
    if (_zoomAnimationController.isAnimating) {
      _zoomAnimationController.stop();
    }
    _animStartScale = _scale;
    _animTargetScale = targetScale;
    _animStartOffset = _offset;
    _animTargetOffset = targetOffset;
    _animCurve = curve;

    _zoomAnimationController.duration =
        duration ?? _doubleTapAnimationDuration();
    _zoomAnimationController.forward(from: 0.0);
  }

  void _animateZoomToFocalPoint(double targetScale, Offset localFocalPoint) {
    final Size(width: screenWidth, height: screenHeight) = context.size!;

    final focalX = localFocalPoint.dx - screenWidth / 2;
    final focalY = localFocalPoint.dy - screenHeight / 2;

    double targetDx;
    double targetDy;

    if (targetScale <= 1.0) {
      targetDx = 0.0;
      targetDy = 0.0;
    } else {
      targetDx = focalX - (focalX - _offset.dx) * (targetScale / _scale);
      targetDy = focalY - (focalY - _offset.dy) * (targetScale / _scale);

      final maxDx = (screenWidth * (targetScale - 1)) / 2;
      final maxDy = (screenHeight * (targetScale - 1)) / 2;

      targetDx = targetDx.clamp(-maxDx, maxDx);
      targetDy = targetDy.clamp(-maxDy, maxDy);
    }

    _animateTo(targetScale, Offset(targetDx, targetDy));
  }

  void _handleScaleStart(ScaleStartDetails details) {
    if (_zoomAnimationController.isAnimating) {
      _zoomAnimationController.stop();
    }
    _baseScale = _scale;
    _baseOffset = _offset;
    _pinchStartFocalPoint = details.localFocalPoint;
    _lastGlobalFocalPoint = details.focalPoint;
    _previousPointerCount = details.pointerCount;
    if (details.pointerCount > 1) {
      _isQuickScaling = false;
    }
    _quickScaleLastDistance = -1.0;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (_zoomAnimationController.isAnimating) return;

    // If unzoomed and only 1 pointer is touching, ignore scale updates so
    // that normal scrolling remains 100% native without matrix recalculation.
    if (_scale <= 1.01 && details.pointerCount <= 1 && !_isQuickScaling) {
      return;
    }

    if (details.pointerCount != _previousPointerCount) {
      _baseScale = _scale;
      _baseOffset = _offset;
      _pinchStartFocalPoint = details.localFocalPoint;
      _lastGlobalFocalPoint = details.focalPoint;
      _previousPointerCount = details.pointerCount;
    }

    final Size(width: screenWidth, height: screenHeight) = context.size!;
    final isVertical = widget.scrollDirection == Axis.vertical;

    double newScale = _scale;
    double newDx = _offset.dx;
    double newDy = _offset.dy;

    if (_isQuickScaling && _quickScaleCenter != null) {
      final double dy = details.localFocalPoint.dy;
      final double dist = (dy - _pinchStartFocalPoint.dy).abs() * 2 + 20;

      if (_quickScaleLastDistance < 0) _quickScaleLastDistance = dist;
      final bool isUpwards = dy < _quickScaleLastY;
      _quickScaleLastY = dy;

      final double spanDiff =
          (1 - (dist / _quickScaleLastDistance)).abs() * 0.5;
      if (spanDiff > 0.02) {
        final double multiplier = isUpwards ? (1 + spanDiff) : (1 - spanDiff);
        newScale = (_scale * multiplier).clamp(
          widget.zoomOutDisabled ? 1.0 : 0.5,
          5.0,
        );

        final focalX = _quickScaleCenter!.dx - screenWidth / 2;
        final focalY = _quickScaleCenter!.dy - screenHeight / 2;
        newDx = focalX - (focalX - _baseOffset.dx) * (newScale / _baseScale);
        newDy = focalY - (focalY - _baseOffset.dy) * (newScale / _baseScale);
      }
      _quickScaleLastDistance = dist;
    } else if (details.pointerCount > 1 && details.scale != 1.0) {
      newScale = (_baseScale * details.scale).clamp(
        widget.zoomOutDisabled ? 1.0 : 0.5,
        5.0,
      );

      final focalX = details.localFocalPoint.dx - screenWidth / 2;
      final focalY = details.localFocalPoint.dy - screenHeight / 2;
      newDx = focalX - (focalX - _baseOffset.dx) * (newScale / _baseScale);
      newDy = focalY - (focalY - _baseOffset.dy) * (newScale / _baseScale);
    } else if (details.pointerCount == 1 && !_isQuickScaling) {
      final globalDelta = details.focalPoint - _lastGlobalFocalPoint;
      _lastGlobalFocalPoint = details.focalPoint;
      final proposedOffset = _offset + globalDelta;

      final maxDx =
          (screenWidth * (_scale - 1).clamp(0.0, double.infinity)) / 2;
      final maxDy =
          (screenHeight * (_scale - 1).clamp(0.0, double.infinity)) / 2;

      final clampedOffset = Offset(
        proposedOffset.dx.clamp(-maxDx, maxDx),
        proposedOffset.dy.clamp(-maxDy, maxDy),
      );
      final overflow = proposedOffset - clampedOffset;
      newDx = clampedOffset.dx;
      newDy = clampedOffset.dy;

      final parentOverflow = isVertical ? overflow.dy : overflow.dx;
      if (parentOverflow != 0 && widget.scrollController.hasClients) {
        final target = (widget.scrollController.offset - parentOverflow).clamp(
          0.0,
          widget.scrollController.position.maxScrollExtent,
        );
        widget.scrollController.jumpTo(target);
        widget.onUserScroll();
      }
    }

    final maxDx = (screenWidth * (newScale - 1)) / 2;
    final maxDy = (screenHeight * (newScale - 1)) / 2;

    final clampedDx = newScale > 1.0 ? newDx.clamp(-maxDx, maxDx) : 0.0;
    final clampedDy = newScale > 1.0 ? newDy.clamp(-maxDy, maxDy) : 0.0;

    _scale = newScale;
    _offset = Offset(clampedDx, clampedDy);
    _updateMatrix();
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    // A one-finger pan, not the end of a pinch or a double-tap-drag zoom.
    final wasPanning = _previousPointerCount == 1 && !_isQuickScaling;
    _isQuickScaling = false;

    // 1. Rebound spring if zoomed out below 1.0
    if (_scale < 1.0) {
      _animateTo(
        1.0,
        Offset.zero,
        duration: ShioriMotion.standard,
        curve: Curves.easeOutCubic,
      );
      return;
    }

    // 2. Fling inertia momentum if panning while zoomed
    if (_scale > 1.0) {
      final velocity = details.velocity.pixelsPerSecond;
      if (velocity.distance > 400) {
        final Size(width: screenWidth, height: screenHeight) = context.size!;
        final maxDx =
            (screenWidth * (_scale - 1).clamp(0.0, double.infinity)) / 2;
        final maxDy =
            (screenHeight * (_scale - 1).clamp(0.0, double.infinity)) / 2;

        final targetDx = (_offset.dx + velocity.dx * ReaderMotion.flingTravel)
            .clamp(-maxDx, maxDx);
        final targetDy = (_offset.dy + velocity.dy * ReaderMotion.flingTravel)
            .clamp(-maxDy, maxDy);

        if ((Offset(targetDx, targetDy) - _offset).distance > 8) {
          _animateTo(
            _scale,
            Offset(targetDx, targetDy),
            duration: ReaderMotion.flingDuration,
          );
        }

        // The drag scrolled the strip once the page met its edge; the
        // fling carries on the same way instead of stopping there.
        if (wasPanning) {
          final isVertical = widget.scrollDirection == Axis.vertical;
          final stripVelocity = stripFlingVelocity(
            offset: isVertical ? _offset.dy : _offset.dx,
            maxOffset: isVertical ? maxDy : maxDx,
            velocity: isVertical ? velocity.dy : velocity.dx,
          );
          if (stripVelocity != 0) {
            glideStrip(widget.scrollController, stripVelocity);
            widget.onUserScroll();
          }
        }
      }
    }
  }

  void _handleDoubleTapDown(TapDownDetails details) {
    _doubleTapPosition = details.localPosition;
    _isQuickScaling = true;
    _quickScaleLastY = details.localPosition.dy;
    _quickScaleLastDistance = -1.0;
    _quickScaleCenter = details.localPosition;
  }

  void _toggleScale(Offset localFocalPoint) {
    if (!widget.doubleTapZoomEnabled || !mounted) return;
    if (_zoomAnimationController.isAnimating) return;

    _isQuickScaling = false;

    if (_scale <= 1.05) {
      _animateZoomToFocalPoint(2.5, localFocalPoint);
    } else {
      _animateZoomToFocalPoint(1.0, localFocalPoint);
    }
  }

  @override
  void dispose() {
    _zoomAnimationController.dispose();
    _transformNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final singleFirst = ref.watch(doublePageSingleFirstPageStateProvider);
    final dualPageRotateToFit = ref.watch(dualPageRotateToFitStateProvider);
    final dualPageRotateToFitInvert = ref.watch(
      dualPageRotateToFitInvertStateProvider,
    );
    final spreads = widget.isDoublePageMode
        ? ReaderPageIndexMath.buildSpreads(
            widget.pages,
            singleFirst: singleFirst,
          )
        : null;
    final itemCount = spreads?.length ?? widget.pages.length;
    String keyOf(int index) {
      if (spreads == null) return widget.pages[index].widgetKey;
      final DoublePageSpread(:firstIndex, :secondIndex) = spreads[index];
      return [
        widget.pages[firstIndex].widgetKey,
        if (secondIndex != null) widget.pages[secondIndex].widgetKey,
      ].join('+');
    }

    late final places = {for (var i = 0; i < itemCount; i++) keyOf(i): i};

    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: <Type, GestureRecognizerFactory>{
        WebtoonScaleGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<WebtoonScaleGestureRecognizer>(
              () => WebtoonScaleGestureRecognizer(),
              (instance) {
                instance.canPanCallback = () => _scale > 1.01;
                instance
                  ..onStart = _handleScaleStart
                  ..onUpdate = _handleScaleUpdate
                  ..onEnd = _handleScaleEnd;
              },
            ),
        if (widget.doubleTapZoomEnabled)
          DoubleTapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<DoubleTapGestureRecognizer>(
                () => DoubleTapGestureRecognizer(),
                (instance) {
                  instance
                    ..onDoubleTapDown = _handleDoubleTapDown
                    ..onDoubleTap = () {
                      _toggleScale(_doubleTapPosition);
                    }
                    ..onDoubleTapCancel = () {
                      _isQuickScaling = false;
                    };
                },
              ),
      },
      child: ValueListenableBuilder<Matrix4>(
        valueListenable: _transformNotifier,
        child: PlaceKeepingListView.builder(
          scrollDirection: widget.scrollDirection,
          reverse: widget.reverse,
          cacheExtent: widget.minCacheExtent,
          itemCount: itemCount,
          physics: widget.physics,
          controller: widget.scrollController,
          listController: widget.listController,
          extentEstimation: _estimateExtent,
          findChildIndexCallback: (key) =>
              places[(key as ValueKey<String>).value],
          itemBuilder: (context, index) => KeyedSubtree(
            key: ValueKey(keyOf(index)),
            child: _withGap(
              last: index == itemCount - 1,
              child: spreads == null
                  ? _buildSinglePageItem(
                      context,
                      widget.pages[index],
                      dualPageRotateToFit,
                      dualPageRotateToFitInvert,
                    )
                  : _buildDoublePageItem(spreads[index]),
            ),
          ),
        ),
        builder: (context, matrix, child) {
          return Transform(
            transform: matrix,
            alignment: Alignment.center,
            child: child,
          );
        },
      ),
    );
  }

  double _estimateExtent(int? index, double crossAxisExtent) {
    if (index != null && index >= 0 && index < widget.pages.length) {
      final page = widget.pages[index];
      if (page.loadedWidth != null &&
          page.loadedHeight != null &&
          page.loadedWidth! > 0) {
        if (widget.isHorizontalContinuous) {
          return crossAxisExtent * (page.loadedWidth! / page.loadedHeight!);
        } else {
          return crossAxisExtent * (page.loadedHeight! / page.loadedWidth!);
        }
      }
    }

    // Look for any loaded page in the chapter to use as aspect ratio heuristic
    double? sampleAspect;
    for (final p in widget.pages) {
      if (p.loadedWidth != null &&
          p.loadedHeight != null &&
          p.loadedWidth! > 0) {
        sampleAspect = p.loadedHeight! / p.loadedWidth!;
        break;
      }
    }

    if (widget.isHorizontalContinuous) {
      return crossAxisExtent *
          (sampleAspect != null ? (1.0 / sampleAspect) : 0.7);
    } else {
      if (sampleAspect != null) {
        return crossAxisExtent * sampleAspect;
      }
      return widget.readerMode == ReaderMode.webtoon
          ? crossAxisExtent * 2.5
          : crossAxisExtent * 1.4;
    }
  }

  /// [child] with the gap that sets pages apart, where the mode has one.
  Widget _withGap({required bool last, required Widget child}) {
    if (last ||
        !widget.showPageGaps ||
        widget.readerMode == ReaderMode.webtoon) {
      return child;
    }
    return Padding(
      padding: widget.isHorizontalContinuous
          ? const EdgeInsets.only(right: ShioriSpace.s8)
          : const EdgeInsets.only(bottom: ShioriSpace.s8),
      child: child,
    );
  }

  Widget _buildSinglePageItem(
    BuildContext context,
    UChapDataPreload currentPage,
    bool dualPageRotateToFit,
    bool dualPageRotateToFitInvert,
  ) {
    final double sidePad = widget.webtoonSidePadding > 0
        ? MediaQuery.of(context).size.width * widget.webtoonSidePadding / 100
        : 0;

    if (currentPage.isTransitionPage) {
      return TransitionViewVertical(data: currentPage);
    }

    int rotation = 0;
    if (dualPageRotateToFit &&
        currentPage.loadedWidth != null &&
        currentPage.loadedHeight != null &&
        currentPage.loadedWidth! > currentPage.loadedHeight!) {
      rotation = dualPageRotateToFitInvert ? 270 : 90;
    }

    return Padding(
      padding: widget.isHorizontalContinuous
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: sidePad),
      child: ImageViewVertical(
        data: currentPage,
        onLongPressData: widget.onLongPressData,
        isHorizontal: widget.isHorizontalContinuous,
        rotation: rotation,
        onImageLoaded: (width, height) {
          widget.onPageSize(currentPage, width, height);
          widget.onPageImageLoaded();
        },
        onImageSize: (width, height) =>
            widget.onPageSize(currentPage, width, height),
      ),
    );
  }

  Widget _buildDoublePageItem(DoublePageSpread spread) {
    final second = spread.secondIndex;
    return DoublePageView.vertical(
      pages: [
        widget.pages[spread.firstIndex],
        if (second != null) widget.pages[second] else null,
      ],
      backgroundColor: widget.backgroundColor,
      onLongPressData: widget.onLongPressData,
      onWidePageLoaded: widget.onWidePageLoaded,
    );
  }
}
