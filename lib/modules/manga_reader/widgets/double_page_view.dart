import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/gestures.dart';
import 'package:mangayomi/modules/manga_reader/image_view_vertical.dart';
import 'package:mangayomi/modules/manga_reader/managers/panel_reading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_motion.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/widgets/transition_view.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_ground_box.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_states.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/subsampling_scale_image_view.dart';

import 'package:photo_view/photo_view.dart';

/// Two pages side by side, in the paged modes and in a strip.
class DoublePageView extends StatefulWidget {
  final List<UChapDataPreload?> pages;

  final Function(UChapDataPreload data)? onLongPressData;

  final bool doubleTapZoomEnabled;

  final BackgroundColor backgroundColor;

  /// Paged, with its own zoom; else an entry of a strip.
  final bool isPagedMode;

  /// The scroll direction of the parent PageView (for gesture interception).
  final Axis scrollDirection;

  final Function(bool isZoomed)? onZoomChanged;

  /// Called with this view's PhotoViewController and true once it exists,
  /// then with false when the view is disposed.
  final void Function(PhotoViewController controller, bool attached)?
  onControllerChanged;

  final VoidCallback? onWidePageLoaded;

  const DoublePageView.paged({
    super.key,
    required this.pages,
    required this.backgroundColor,
    this.onLongPressData,
    required this.scrollDirection,
    this.onZoomChanged,
    this.onControllerChanged,
    this.onWidePageLoaded,
    this.doubleTapZoomEnabled = true,
  }) : isPagedMode = true;

  const DoublePageView.vertical({
    super.key,
    required this.pages,
    required this.backgroundColor,
    this.onLongPressData,
    this.onWidePageLoaded,
  }) : isPagedMode = false,
       doubleTapZoomEnabled = false,
       scrollDirection = Axis.vertical,
       onZoomChanged = null,
       onControllerChanged = null;

  @override
  State<DoublePageView> createState() => _DoublePageViewState();
}

class _DoublePageViewState extends State<DoublePageView>
    with TickerProviderStateMixin {
  late AnimationController _scaleAnimationController;
  late Animation<double> _animation;
  double _fromScale = 1, _toScale = 1;
  Offset _fromPosition = Offset.zero, _toPosition = Offset.zero;
  final PhotoViewController _photoViewController = PhotoViewController();
  final PhotoViewScaleStateController _photoViewScaleStateController =
      PhotoViewScaleStateController();
  StreamSubscription? _zoomSubscription;

  /// A double tap's second finger is down, which zooms if it moves.
  bool _secondTap = false;
  final _quickScale = QuickScale();

  /// Where it came down on the screen, and on the pages from their middle.
  Offset _tapAt = Offset.zero, _tapped = Offset.zero;

  Duration _doubleTapAnimationDuration() => ReaderMotion.doubleTapZoom(
    settingsRepository.current.doubleTapAnimationSpeed,
  );

  void _onScaleEnd(
    BuildContext context,
    ScaleEndDetails details,
    PhotoViewControllerValue controllerValue,
  ) {
    if (controllerValue.scale! < 1) {
      _photoViewScaleStateController.reset();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.isPagedMode) {
      _scaleAnimationController = AnimationController(
        duration: _doubleTapAnimationDuration(),
        vsync: this,
      );
      _animation = CurvedAnimation(
        curve: Curves.easeInOutQuad,
        parent: _scaleAnimationController,
      )..addListener(_zoomFrame);

      _zoomSubscription = _photoViewController.outputStateStream.listen((
        value,
      ) {
        final isZoomed = value.scale! > 1.01;
        widget.onZoomChanged?.call(isZoomed);
      });

      widget.onControllerChanged?.call(_photoViewController, true);
    }
  }

  @override
  void dispose() {
    if (widget.isPagedMode) {
      widget.onControllerChanged?.call(_photoViewController, false);
      _scaleAnimationController.dispose();
      _zoomSubscription?.cancel();
      _photoViewController.dispose();
      _photoViewScaleStateController.dispose();
    }
    super.dispose();
  }

  void _zoomFrame() {
    final t = _animation.value;
    _photoViewController.updateMultiple(
      scale: _fromScale + (_toScale - _fromScale) * t,
      position: Offset.lerp(_fromPosition, _toPosition, t),
    );
    if (t == 1 && _toScale == 1) {
      _photoViewScaleStateController.setInvisibly(PhotoViewScaleState.initial);
    }
  }

  /// Zooms in on [tap], a point of the pages, which stays under the finger, or
  /// back out, scale and place moving together.
  void _toggleScale(Offset tap) {
    if (!widget.isPagedMode || !mounted) return;
    final size = context.size!;
    _fromScale = _photoViewController.scale ?? 1;
    _fromPosition = _photoViewController.position;
    if (_fromScale > 1.01) {
      _toScale = 1;
      _toPosition = Offset.zero;
    } else {
      _toScale = 2;
      _toPosition = _withinEdges(
        _fromPosition +
            (tap - size.center(Offset.zero)) * (_fromScale - _toScale),
        _toScale,
      );
    }
    _scaleAnimationController.forward(from: 0);
  }

  /// [position] as far as the pages' edges at [scale], no further.
  Offset _withinEdges(Offset position, double scale) {
    final room = context.size!.center(Offset.zero) * (scale - 1);
    return Offset(
      position.dx.clamp(-room.dx, room.dx),
      position.dy.clamp(-room.dy, room.dy),
    );
  }

  void _doubleTapDown(TapDownDetails details) {
    if (!widget.doubleTapZoomEnabled) return;
    final tap = details.localPosition;
    final panels = PanelScope.of(context);
    if (panels?.take(details.globalPosition, () => _toggleScale(tap)) ??
        false) {
      return;
    }
    _secondTap = true;
    _tapAt = details.globalPosition;
    _tapped = details.localPosition - context.size!.center(Offset.zero);
    _quickScale.start(_tapAt.dy);
    _toggleScale(details.localPosition);
  }

  /// Zooms with the finger, about the spot it came down on.
  void _dragZoom(DragUpdateDetails details) {
    final factor = _quickScale.step(details.globalPosition.dy, from: _tapAt.dy);
    if (factor == null) return;
    _scaleAnimationController.stop();
    final scale = _photoViewController.scale ?? 1;
    final next = max(1.0, scale * factor);
    _photoViewController.updateMultiple(
      scale: next,
      position: _withinEdges(
        _photoViewController.position + _tapped * (scale - next),
        next,
      ),
    );
  }

  void _endDragZoom() {
    // All but out: a hair of zoom left would keep the pages from turning.
    if (!_quickScale.zooming || (_photoViewController.scale ?? 1) > 1.01) {
      return;
    }
    _photoViewController.updateMultiple(scale: 1, position: Offset.zero);
    _photoViewScaleStateController.setInvisibly(PhotoViewScaleState.initial);
  }

  @override
  Widget build(BuildContext context) {
    if (_isTransitionPage()) {
      return _buildTransitionPage();
    }

    return widget.isPagedMode ? _buildPagedMode() : _buildVerticalMode();
  }

  bool _isTransitionPage() {
    return widget.pages.any((p) => p?.isTransitionPage ?? false);
  }

  Widget _buildTransitionPage() {
    final transitionPage = widget.pages.firstWhereOrNull(
      (p) => p?.isTransitionPage ?? false,
    );

    if (transitionPage == null) return const SizedBox.shrink();

    return TransitionView(data: transitionPage, inStrip: !widget.isPagedMode);
  }

  Widget _buildPagedMode() {
    return PhotoViewGestureDetectorScope(
      axis: widget.scrollDirection,
      child: PhotoView.customChild(
        // The reader's ground shows round the pages.
        backgroundDecoration: const BoxDecoration(color: Colors.transparent),
        controller: _photoViewController,
        scaleStateController: _photoViewScaleStateController,
        onScaleEnd: _onScaleEnd,
        // Around the detector, so that the finger is offered here once the
        // detector knows it for a double tap's.
        child: RawGestureDetector(
          behavior: HitTestBehavior.translucent,
          gestures: <Type, GestureRecognizerFactory>{
            _DoubleTapDrag:
                GestureRecognizerFactoryWithHandlers<_DoubleTapDrag>(
                  () => _DoubleTapDrag(
                    armed: () => _secondTap,
                    zoomed: () => (_photoViewController.scale ?? 1) > 1,
                  ),
                  (drag) => drag
                    ..gestureSettings = MediaQuery.maybeGestureSettingsOf(
                      context,
                    )
                    ..onUpdate = _dragZoom
                    ..onEnd = ((_) => _endDragZoom())
                    ..onCancel = _endDragZoom,
                ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onDoubleTapDown: _doubleTapDown,
            onDoubleTap: () => _secondTap = false,
            onDoubleTapCancel: () => _secondTap = false,
            // A finger on the pages takes over from the zoom under way. Inside
            // the detector, so as to hear of the finger before it does.
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _scaleAnimationController.stop(),
              child: _buildPageRow(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalMode() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.pages.isNotEmpty && widget.pages[0]?.index == 0)
          SizedBox(height: MediaQuery.of(context).padding.top),
        _buildPageRow(),
      ],
    );
  }

  Widget _buildPageRow() {
    return Row(
      // [DoublePageView.pages] are in the order of the mode already.
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final page in widget.pages)
          if (page != null)
            Flexible(
              key: ValueKey('dp_page_${page.widgetKey}_${page.pageUrl?.url}'),
              child: _buildPageImage(page),
            ),
      ],
    );
  }

  Widget _buildPageImage(UChapDataPreload pageData) {
    final onLongPress = widget.onLongPressData ?? (_) {};

    return ImageViewVertical(
      data: pageData,
      onLongPressData: onLongPress,
      isHorizontal: true,
      onImageLoaded: (width, height) {
        pageData.loadedWidth = width;
        pageData.loadedHeight = height;
        if (width > height) widget.onWidePageLoaded?.call();
        if (widget.isPagedMode &&
            widget.backgroundColor == BackgroundColor.automatic) {
          askForGround(
            pageData,
            cropBorders: settingsRepository.current.cropBorders ?? false,
          );
        }
      },
      loadStateChanged: (state) {
        switch (state.loadState) {
          case LoadState.loading:
            return _buildLoadingState(state);
          case LoadState.completed:
            return null;
          case LoadState.failed:
            return _buildFailedState(state, pageData);
        }
      },
    );
  }

  Widget _buildLoadingState(SubsamplingImageState state) {
    final loadingProgress = state.loadingProgress;
    final progress = loadingProgress?.expectedTotalBytes != null
        ? loadingProgress!.cumulativeBytesLoaded /
              loadingProgress.expectedTotalBytes!
        : 0.0;

    return SizedBox(
      height: context.height(0.8),
      child: ReaderPageLoading(progress: progress),
    );
  }

  Widget _buildFailedState(SubsamplingImageState state, UChapDataPreload page) {
    return SizedBox(
      height: context.height(0.8),
      child: ReaderPageError(page: page, onRetry: state.reLoadImage),
    );
  }
}

/// The finger of a double tap that stays down and moves. Only one that comes
/// down while [armed] is taken.
class _DoubleTapDrag extends PanGestureRecognizer {
  _DoubleTapDrag({required this.armed, required this.zoomed});

  final bool Function() armed, zoomed;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      armed() && super.isPointerAllowed(event);

  // Zoomed in, PhotoView takes a finger at its first move: before it, then.
  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      zoomed() ||
      globalDistanceMoved > computeHitSlop(pointerDeviceKind, gestureSettings);
}
