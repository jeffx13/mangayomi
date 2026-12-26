import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/page_pan_forwarding.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/page_viewport.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/pinch_translation.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/quick_scale.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_motion.dart';

/// What fingers do to a page's picture: pinch, drag and fling, double tap and
/// its drag to zoom, and turning the page from the picture's edge.
class PageGestures {
  PageGestures(
    this.viewport, {
    required this.isLaidOut,
    required this.onGesture,
  });

  final PageViewport viewport;
  final bool Function() isLaidOut;

  /// A gesture began or ended without moving the picture. It may come after the
  /// view is gone.
  final VoidCallback onGesture;

  double _scaleStart = 1.0;
  ui.Offset _translationStart = ui.Offset.zero;
  ui.Offset _focalStart = ui.Offset.zero;
  ui.Offset _lastGlobalFocal = ui.Offset.zero;

  // One-finger drags
  ui.Offset _fingerDown = ui.Offset.zero;

  /// Where the drag found the picture, or where the fling it caught was
  /// taking it.
  ui.Offset _panFrom = ui.Offset.zero;
  ui.Offset? _flingTo;

  /// Whether the drag goes the way the pages turn. One across them, over a
  /// page taller than the screen, would turn one by drifting sideways.
  bool _alongPages = false;

  /// A finger left on the page after a pinch pans it, and turns no page.
  bool _afterPinch = false;

  final _turn = PageTurnDrag();

  // Quick scale (1-finger zoom)
  bool _isQuickScaling = false;
  // A double-tap's second finger is down: a drag now becomes quick scaling.
  bool _doubleTapPending = false;
  final _quickScale = QuickScale();
  ui.Offset? _quickScaleCenter;

  /// Whether a double tap's drag-to-zoom may start or is running.
  bool get isQuickZooming => _doubleTapPending || _isQuickScaling;

  /// The surrounding PageView, if any.
  PageController? _pages;

  /// [child] under the fingers. A drag that leaves the picture's edge turns
  /// [pages]; a double tap zooms in [doubleTapDuration], null where it doesn't.
  Widget around(
    Widget child, {
    required PageController? pages,
    required Duration? doubleTapDuration,
    bool Function(ui.Offset global, VoidCallback zoom)? takeDoubleTap,
  }) {
    _pages = pages;
    final doubleTap = doubleTapDuration != null;
    return Listener(
      onPointerDown: (event) => _fingerDown = event.position,
      child: GestureDetector(
        onScaleStart: _scaleStarted,
        onScaleUpdate: _scaleUpdated,
        onScaleEnd: _scaleEnded,
        onDoubleTapDown: doubleTap
            ? (details) =>
                  _doubleTapDown(details, doubleTapDuration, takeDoubleTap)
            : null,
        onDoubleTap: doubleTap ? _endDoubleTapPending : null,
        // A scale start follows the cancel in the same turn; clearing later
        // keeps it.
        onDoubleTapCancel: doubleTap
            ? () => scheduleMicrotask(_endDoubleTapPending)
            : null,
        child: child,
      ),
    );
  }

  void _scaleStarted(ScaleStartDetails details) {
    final bool quick = _doubleTapPending;
    _doubleTapPending = false;
    if (details.pointerCount > 1) _afterPinch = true;
    final travelled = details.focalPoint - _fingerDown;
    _alongPages = switch (_pages) {
      final pages? when pages.hasClients =>
        pages.position.axis == Axis.horizontal
            ? travelled.dx.abs() > travelled.dy.abs()
            : travelled.dy.abs() > travelled.dx.abs(),
      _ => false,
    };
    _panFrom = (viewport.isAnimating ? _flingTo : null) ?? viewport.translation;
    _flingTo = null;
    // The double-tap zoom keeps running into a quick scale until the drag
    // takes over, so a drag too small to scale still ends at the tap's zoom.
    if (!quick && viewport.isAnimating) viewport.stop();
    _scaleStart = viewport.scale;
    _translationStart = viewport.translation;
    _focalStart = details.localFocalPoint;
    _lastGlobalFocal = details.focalPoint;
    _isQuickScaling = quick;
    if (!quick) _quickScaleCenter = null;
  }

  void _scaleUpdated(ScaleUpdateDetails details) {
    if (!isLaidOut()) return;

    final move = details.focalPoint - _lastGlobalFocal;
    _lastGlobalFocal = details.focalPoint;

    var scale = viewport.scale;
    var translation = viewport.translation;

    if (details.scale != 1.0) {
      _isQuickScaling = false;
      scale = viewport.clampScale(_scaleStart * details.scale);
    } else if (_isQuickScaling) {
      final multiplier = _quickScale.step(
        details.localFocalPoint.dy,
        from: _focalStart.dy,
      );
      if (multiplier != null) {
        viewport.stop();
        scale = viewport.clampScale(viewport.scale * multiplier);
        if (_quickScaleCenter case final center?) {
          translation = viewport.translationFor(scale, center);
        }
      }
    }

    if (!_isQuickScaling) {
      if (details.pointerCount == 1) {
        translation = _panOrTurn(move, scale, details.focalPoint);
      } else if (details.pointerCount > 1) {
        translation = viewport.clampTranslation(
          pinchTranslation(
            translateStart: _translationStart,
            focalStart: _focalStart,
            focal: details.localFocalPoint,
            scaleRatio: scale / _scaleStart,
          ),
          scale,
        );
      }
    }

    viewport.moveTo(scale, translation);
  }

  /// Pans the picture by [move] at [scale], turning the page with what is left
  /// over, and returns where the picture is then.
  ui.Offset _panOrTurn(ui.Offset move, double scale, ui.Offset finger) {
    ui.Offset clamp(ui.Offset t) => viewport.clampTranslation(t, scale);
    final pages = _pages;
    if (pages == null ||
        !pages.hasClients ||
        _afterPinch ||
        (!_alongPages && !_turn.isTurning)) {
      return clamp(viewport.translation + move);
    }
    return _turn.pan(
      pages,
      translation: viewport.translation,
      from: _panFrom,
      move: move,
      always: viewport.scale <= viewport.minScale * 1.01,
      clamp: clamp,
      finger: finger,
    );
  }

  void _scaleEnded(ScaleEndDetails details) {
    if (details.pointerCount == 0) _afterPinch = false;
    final turning = _turn.isTurning;
    if (!turning && isLaidOut() && !_isQuickScaling) {
      _fling(details.velocity.pixelsPerSecond);
    }
    _isQuickScaling = false;
    onGesture();
    if (turning) _turn.settle(_pages!, details.velocity.pixelsPerSecond);
  }

  void _fling(ui.Offset velocity) {
    if (velocity.distance <= 400) return;
    final target = viewport.clampTranslation(
      viewport.translation + velocity * ReaderMotion.flingTravel,
      viewport.scale,
    );
    if ((target - viewport.translation).distance <= 10) return;
    _flingTo = target;
    viewport.animateTo(
      viewport.scale,
      target,
      ReaderMotion.flingDuration,
      curve: Curves.decelerate,
    );
  }

  void _endDoubleTapPending() {
    if (!_doubleTapPending) return;
    _doubleTapPending = false;
    onGesture();
  }

  void _doubleTapDown(
    TapDownDetails details,
    Duration duration,
    bool Function(ui.Offset global, VoidCallback zoom)? take,
  ) {
    if (!isLaidOut()) return;
    final tap = details.localPosition;
    void zoom() => _zoomAbout(tap, duration);
    if (take?.call(details.globalPosition, zoom) ?? false) return;

    _doubleTapPending = true;
    onGesture();
    _quickScale.start(tap.dy);
    _quickScaleCenter = viewport.transformer.viewToSource(tap);
    zoom();
  }

  /// Zooms in on [tap], or back out from well in.
  void _zoomAbout(ui.Offset tap, Duration duration) {
    final minScale = viewport.minScale;
    final scale = viewport.scale;
    final target = scale > minScale * 1.5
        ? minScale
        : min(viewport.maxScale, minScale * 2.5);

    viewport.animateTo(
      target,
      viewport.clampTranslation(
        tap - (tap - viewport.translation) * (target / scale),
        target,
      ),
      duration,
      curve: Curves.easeInOutQuad,
    );
  }
}
