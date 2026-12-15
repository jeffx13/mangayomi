import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import 'coordinate_transformer.dart';
import 'page_pan_forwarding.dart';
import 'pinch_translation.dart';
import 'row_pan.dart';
import 'ffi_image_decoder.dart';
import 'subsampling_image_painter.dart';
import 'subsampling_image_resolver.dart';
import 'subsampling_types.dart';
import 'tiling_engine.dart';

import 'package:mangayomi/services/reader/u_chap_data_preload.dart';

import 'package:mangayomi/utils/error_toast.dart';

import '../../utils/reader_motion.dart';

export 'subsampling_types.dart';

part 'subsampling_pan.dart';

// ─── Controller ───────────────────────────────────────────────────────────────

/// Controller for programmatic control of [SubsamplingScaleImageView].
class SubsamplingScaleImageViewController extends ChangeNotifier {
  _SubsamplingScaleImageViewState? _state;

  void _attach(_SubsamplingScaleImageViewState state) {
    _state = state;
  }

  /// Only [state]'s own detach counts: when a page moves to another slot,
  /// its replacement attaches before the old view is disposed, and the old
  /// view must not unhook it.
  void _detach(_SubsamplingScaleImageViewState state) {
    if (identical(_state, state)) _state = null;
  }

  // ── State Getters ──────────────────────────────────────────────────────────

  bool get isReady =>
      _state?._loadState == LoadState.completed &&
      (_state?._isInitialized ?? false);
  double get scale => _state?._scale ?? 1.0;

  /// Whether a double tap's one-finger drag-to-zoom may start or is running:
  /// the surrounding PageView must not take the drag.
  bool get isQuickZooming =>
      (_state?._doubleTapPending ?? false) ||
      (_state?._isQuickScaling ?? false);
  double get minScale => _state?._getMinScale() ?? 1.0;
  ui.Offset get translation => _state?._vTranslate ?? ui.Offset.zero;
  int get sWidth => _state?._sWidth ?? 0;
  int get sHeight => _state?._sHeight ?? 0;

  /// The rotation the page is shown at: 0, 90, 180 or 270 degrees.
  int get rotation => _state?._rotation ?? 0;

  /// Current visible center (in source coordinates)
  ui.Offset? get center {
    final s = _state;
    if (s == null || !s._isInitialized) return null;
    final transformer = CoordinateTransformer(
      scale: s._scale,
      vTranslate: s._vTranslate,
      rotation: s._rotation,
      sWidth: s._sWidth,
      sHeight: s._sHeight,
    );
    return transformer.vCoordToSCoord(
      ui.Offset(s._viewSize.width / 2, s._viewSize.height / 2),
    );
  }

  // ── Commands ───────────────────────────────────────────────────────────────

  /// Resets scale and center to initial state.
  void resetScaleAndCenter() => _state?._reset();

  /// Sets scale and translation directly (without animation).
  void setScaleAndTranslation(double scale, ui.Offset translation) {
    _state?._setScaleAndTranslation(scale, translation);
  }

  /// Sets scale and centers the view on a source point (without animation).
  void setScaleAndCenter(double scale, ui.Offset sCenter) {
    _state?._setScaleAndCenter(scale, sCenter);
  }

  /// Animates to a scale and source center.
  void animateScaleAndCenter(
    double targetScale,
    ui.Offset sCenter, {
    Duration duration = ShioriMotion.enter,
  }) {
    _state?._animateScaleAndCenter(targetScale, sCenter, duration);
  }

  /// Animates to a scale and translation.
  void animateScaleAndTranslation(
    double targetScale,
    ui.Offset targetTranslate, {
    Duration duration = ShioriMotion.enter,
  }) {
    _state?._animateScaleAndTranslation(targetScale, targetTranslate, duration);
  }
}

// ─── Widget ───────────────────────────────────────────────────────────────────

class SubsamplingScaleImageView extends StatefulWidget {
  /// The image to display. Accepts any [ImageProvider]: [FileImage], [NetworkImage],
  /// [AssetImage], [MemoryImage], etc.
  final ImageProvider<Object> image;

  /// Optional pre-resolved local file path of the image.
  /// If provided, the widget will bypass the ImageProvider resolving pipeline
  /// and load directly from this path.
  final String? resolvedFilePath;

  /// Optional preload data for caching resolved file path.
  final UChapDataPreload? preloadData;

  /// Callback called on every loading state change.
  /// Returns a custom widget for [LoadState.loading] and [LoadState.failed] states,
  /// or null to use the default behavior.
  ///
  /// Example :
  /// ```dart
  /// loadStateChanged: (state) {
  ///   if (state.loadState == LoadState.failed) {
  ///     return GestureDetector(
  ///       onTap: state.reLoadImage,
  ///       child: const Icon(Symbols.error_rounded, fill: 1),
  ///     );
  ///   }
  ///   if (state.loadState == LoadState.loading) {
  ///     final progress = state.loadingProgress?.expectedTotalBytes != null
  ///       ? state.loadingProgress!.cumulativeBytesLoaded /
  ///         state.loadingProgress!.expectedTotalBytes!
  ///       : 0.0;
  ///     return CircularProgressIndicator(value: progress > 0 ? progress : null);
  ///   }
  ///   return null; // standard display
  /// }
  /// ```
  final Widget? Function(SubsamplingImageState state)? loadStateChanged;

  // ── Rotation and gestures ───────────────────────────────────────────────────────

  /// The rotation of a page wider than tall (0, 90, 180 or 270 degrees),
  /// decided from the page's real size; 0 leaves every page upright.
  final int wideRotation;
  final bool panEnabled;
  final bool zoomEnabled;
  final bool quickScaleEnabled;
  final bool isVisible;

  // ── Image processing ───────────────────────────────────────────────────────

  /// Automatically crops white/black/transparent borders.
  final bool cropBorders;

  // ── Layout ──────────────────────────────────────────────────────────────

  /// How to fit the image into the view. Maps to [ScaleType] if provided.
  /// If null, [minimumScaleType] is used.
  final BoxFit? fit;

  /// Fit mode for the initial minimum scale (alternative to [fit]).
  final ScaleType minimumScaleType;

  /// Mode for limiting panning to the edges.
  final PanLimit panLimit;

  // ── Zoom limits ────────────────────────────────────────────────────────

  /// Minimum scale (used only if [minimumScaleType] == [ScaleType.custom]).
  final double? minScale;

  // ── Double tap ────────────────────────────────────────────────────────────────

  final Duration doubleTapZoomDuration;

  // ── Visual rendering ─────────────────────────────────────────────────────────────

  /// If non-null, this color is blended with each pixel via [colorBlendMode].
  final Color? color;

  /// Blend mode for [color] with the image. Default: [BlendMode.srcIn].
  final BlendMode? colorBlendMode;

  /// Filtering quality when rendering. Default: [FilterQuality.medium].
  final FilterQuality filterQuality;

  // ── Controller and callbacks ────────────────────────────────────────────────

  final SubsamplingScaleImageViewController? controller;

  /// Optional. Allows coordinating image panning with page scrolling of the parent PageView.
  final PageController? pageController;

  /// Called when the image is ready to be displayed.
  final VoidCallback? onReady;

  /// Called when the image is successfully loaded, provides real dimensions of the image.
  final void Function(int width, int height)? onImageLoaded;

  /// Called when the scale changes.
  final ValueChanged<double>? onScaleChanged;

  /// Called when the visible center changes (source coordinates).
  final ValueChanged<ui.Offset>? onCenterChanged;

  /// Called in case of error loading the image.
  final ValueChanged<String>? onError;

  const SubsamplingScaleImageView({
    super.key,
    required this.image,
    this.resolvedFilePath,
    this.preloadData,
    this.loadStateChanged,
    this.wideRotation = 0,
    this.panEnabled = true,
    this.zoomEnabled = true,
    this.quickScaleEnabled = true,
    this.cropBorders = false,
    this.isVisible = true,
    this.srcRect,
    this.fit,
    this.minimumScaleType = ScaleType.centerInside,
    this.panLimit = PanLimit.inside,
    this.minScale,
    this.doubleTapZoomDuration = ShioriMotion.enter,
    this.color,
    this.colorBlendMode,
    this.filterQuality = FilterQuality.medium,
    this.controller,
    this.pageController,
    this.onReady,
    this.onImageLoaded,
    this.onScaleChanged,
    this.onCenterChanged,
    this.onError,
  });

  /// A source sub-region (srcRect) to display.
  /// If provided, the viewer will display only this sub-region and adapt all scales and translations.
  final Rect? srcRect;

  @override
  State<SubsamplingScaleImageView> createState() =>
      _SubsamplingScaleImageViewState();
}

// ─── State ────────────────────────────────────────────────────────────────────

class _SubsamplingScaleImageViewState extends State<SubsamplingScaleImageView>
    with SingleTickerProviderStateMixin {
  // Tiling
  late TilingEngine _tilingEngine;
  bool _isInitialized = false;
  bool _rebuildScheduled = false;
  int _sWidth = 0;
  int _sHeight = 0;
  int get _rotation => rotationForPage(widget.wideRotation, _sWidth, _sHeight);

  // View
  double _scale = 1.0;
  ui.Offset _vTranslate = ui.Offset.zero;
  ui.Size _viewSize = ui.Size.zero;
  double _pixelRatio = 1.0;

  // ImageProvider loading
  LoadState _loadState = LoadState.loading;
  ImageChunkEvent? _loadingProgress;
  String? _resolvedFilePath;
  ImageStream? _activeImageStream;
  ImageStreamListener? _activeImageStreamListener;

  // Gestures
  double _scaleStart = 1.0;
  ui.Offset _vTranslateStart = ui.Offset.zero;
  ui.Offset _focalPointStart = ui.Offset.zero;
  ui.Offset _lastGlobalFocalPoint = ui.Offset.zero;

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

  /// The surrounding PageView while this page's drag turns it, and where it
  /// rested before.
  Drag? _pageDrag;
  double _pageRest = 0;

  // Quick scale (1-finger zoom)
  bool _isQuickScaling = false;
  // A double-tap's second finger is down: a drag now becomes quick scaling.
  bool _doubleTapPending = false;
  bool _quickScaleMoved = false;
  double _quickScaleLastY = 0;
  double _quickScaleLastDistance = -1;
  ui.Offset? _quickScaleSCenter;

  // Animation
  late AnimationController _animationController;
  Animation<double>? _scaleAnimation;
  Animation<ui.Offset>? _translateAnimation;

  // Previous state for callbacks
  double _lastNotifiedScale = 0;
  ui.Offset _lastNotifiedCenter = ui.Offset.zero;
  Timer? _resizeTimer;

  @override
  void initState() {
    super.initState();
    _tilingEngine = TilingEngine();
    _animationController = AnimationController(
      vsync: this,
      duration: ShioriMotion.enter,
    );
    _animationController.addListener(() {
      if (_scaleAnimation != null && _translateAnimation != null) {
        setState(() {
          _scale = _scaleAnimation!.value;
          _vTranslate = _translateAnimation!.value;
        });
        _notifyStateChanged();
        _refreshTiles();
      }
    });
    widget.controller?._attach(this);

    // Starts loading after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadFromProvider();
    });
  }

  @override
  void dispose() {
    _resizeTimer?.cancel();
    _cancelImageStream();
    widget.controller?._detach(this);
    _animationController.dispose();
    _tilingEngine.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SubsamplingScaleImageView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }

    // Reloads if the provider or critical options change
    final imageChanged =
        widget.resolvedFilePath != oldWidget.resolvedFilePath ||
        (widget.resolvedFilePath == null && widget.image != oldWidget.image);
    final cropChanged = widget.cropBorders != oldWidget.cropBorders;
    final scaleTypeChanged =
        widget.minimumScaleType != oldWidget.minimumScaleType ||
        widget.fit != oldWidget.fit ||
        widget.wideRotation != oldWidget.wideRotation;

    if (imageChanged || cropChanged) {
      _isInitialized = false;
      _tilingEngine.dispose();
      _tilingEngine = TilingEngine();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadFromProvider();
      });
    } else if (scaleTypeChanged && _isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _setupInitialViewState());
      });
    }

    final visibilityChanged = widget.isVisible != oldWidget.isVisible;
    if (visibilityChanged) {
      if (!widget.isVisible) {
        // Cancel all pending decodes for this page
        for (final grid in _tilingEngine.tileMap.values) {
          for (final tile in grid) {
            tile.cancelLoad();
          }
        }
      } else {
        // Trigger tile refresh when it becomes visible
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _refreshTiles();
          }
        });
      }
    }
  }

  // ── ImageProvider Resolution ──────────────────────────────────────────

  void _cancelImageStream() {
    if (_activeImageStream != null && _activeImageStreamListener != null) {
      _activeImageStream!.removeListener(_activeImageStreamListener!);
      _activeImageStream = null;
      _activeImageStreamListener = null;
    }
  }

  Future<void> _loadFromProvider({bool evictCache = false}) async {
    _cancelImageStream();

    if (mounted) {
      setState(() {
        _loadState = LoadState.loading;
        _loadingProgress = null;
        _isInitialized = false;
      });
    }

    if (evictCache) {
      final provider = widget.image;
      try {
        await provider.evict();
      } catch (_) {}
    }

    // A retry fetches the page again: the path resolved before it is the file
    // just deleted.
    final resolvedFilePath = evictCache ? null : widget.resolvedFilePath;
    if (evictCache) widget.preloadData?.resolvedFilePath = null;
    if (resolvedFilePath != null) {
      _resolvedFilePath = resolvedFilePath;
      await _initImage();
      return;
    }

    final provider = widget.image;
    final (fastPath, networkUrl, cacheFolderName) =
        await tryResolveFastPathProvider(provider);
    if (fastPath != null) {
      _resolvedFilePath = fastPath;
      await _initImage();
      return;
    }

    // 4. General path: resolution via ImageStream
    final completer = Completer<ui.Image>();

    final stream = provider.resolve(ImageConfiguration.empty);
    _activeImageStream = stream;

    final listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        if (!completer.isCompleted) {
          completer.complete(info.image);
        }
      },
      onError: (Object e, StackTrace? st) {
        if (!completer.isCompleted) {
          completer.completeError(e, st ?? StackTrace.empty);
        }
      },
      onChunk: (ImageChunkEvent chunk) {
        if (mounted) {
          setState(() => _loadingProgress = chunk);
        }
      },
    );

    _activeImageStreamListener = listener;
    stream.addListener(listener);

    try {
      final ui.Image loadedImage = await completer.future;
      _cancelImageStream();

      if (!mounted) return;

      // If it was a network provider, it probably wrote the image to disk during loading.
      // We re-check the cache before doing the heavy re-encoding fallback.
      if (networkUrl != null) {
        final cachedFile = await findCachedImageFile(
          networkUrl,
          cacheFolderName,
        );
        if (cachedFile != null) {
          _resolvedFilePath = cachedFile.path;
          await _initImage();
          return;
        }
      }

      // Fallback: Encode the image to PNG to save it to disk
      // (we control the encode, so the .png extension is exact)
      final tempFile = await encodeLoadedUiImageToTempFile(
        loadedImage,
        provider.hashCode.abs(),
      );

      _resolvedFilePath = tempFile.path;

      if (mounted) {
        await _initImage();
      }
    } catch (e, st) {
      _recordPageError(e, st);
      _cancelImageStream();
      if (mounted) {
        setState(() => _loadState = LoadState.failed);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onError?.call(e.toString());
        });
      }
    }
  }

  void _recordPageError(Object error, [StackTrace? stack]) => recordError(
    error,
    stack: stack,
    source: 'reader_page',
    detail: widget.preloadData?.pageUrl?.url ?? _resolvedFilePath,
  );

  SubsamplingImageState _makeImageState() => SubsamplingImageState(
    loadState: _loadState,
    loadingProgress: _loadingProgress,
    reLoadCallback: () => _loadFromProvider(evictCache: true),
  );

  // ── Internal Controller ───────────────────────────────────────────────────────

  void _reset() {
    if (!mounted || !_isInitialized) return;
    setState(() => _setupInitialViewState());
    _refreshTiles();
  }

  void _setScaleAndTranslation(double scale, ui.Offset translation) {
    if (!mounted || !_isInitialized) return;
    setState(() {
      _scale = _clampScale(scale);
      _vTranslate = _clampTranslate(translation, _scale);
    });
    _notifyStateChanged();
    _refreshTiles();
  }

  void _setScaleAndCenter(double scale, ui.Offset sCenter) {
    if (!mounted || !_isInitialized) return;
    final clampedScale = _clampScale(scale);
    final targetTranslate = _translationForScaleAndCenter(
      clampedScale,
      sCenter,
    );
    setState(() {
      _scale = clampedScale;
      _vTranslate = targetTranslate;
    });
    _notifyStateChanged();
    _refreshTiles();
  }

  ui.Offset _translationForScaleAndCenter(
    double targetScale,
    ui.Offset sCenter,
  ) {
    final transformer = CoordinateTransformer(
      scale: targetScale,
      vTranslate: ui.Offset.zero,
      rotation: _rotation,
      sWidth: _sWidth,
      sHeight: _sHeight,
    );
    final vPoint = transformer.sCoordToVCoord(sCenter);
    return _clampTranslate(
      ui.Offset(
        _viewSize.width / 2 - vPoint.dx,
        _viewSize.height / 2 - vPoint.dy,
      ),
      targetScale,
    );
  }

  void _animateScaleAndCenter(
    double targetScale,
    ui.Offset sCenter,
    Duration duration,
  ) {
    if (!mounted || !_isInitialized) return;
    final clampedScale = _clampScale(targetScale);
    final targetTranslate = _translationForScaleAndCenter(
      clampedScale,
      sCenter,
    );
    _startAnimation(
      _scale,
      clampedScale,
      _vTranslate,
      targetTranslate,
      duration,
    );
  }

  void _animateScaleAndTranslation(
    double targetScale,
    ui.Offset targetTranslate,
    Duration duration,
  ) {
    if (!mounted || !_isInitialized) return;
    final clampedScale = _clampScale(targetScale);
    _startAnimation(
      _scale,
      clampedScale,
      _vTranslate,
      _clampTranslate(targetTranslate, clampedScale),
      duration,
    );
  }

  void _startAnimation(
    double fromScale,
    double toScale,
    ui.Offset fromTranslate,
    ui.Offset toTranslate,
    Duration duration, {
    Curve curve = Curves.easeOutCubic,
  }) {
    _scaleAnimation = Tween<double>(
      begin: fromScale,
      end: toScale,
    ).animate(CurvedAnimation(parent: _animationController, curve: curve));
    _translateAnimation = Tween<ui.Offset>(
      begin: fromTranslate,
      end: toTranslate,
    ).animate(CurvedAnimation(parent: _animationController, curve: curve));
    _animationController.duration = duration;
    _animationController.reset();
    _animationController.forward();
  }

  // ── State Callbacks ────────────────────────────────────────────────────────

  void _notifyStateChanged() {
    if (!mounted) return;
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    widget.controller?.notifyListeners();
    if (widget.onScaleChanged != null && _scale != _lastNotifiedScale) {
      _lastNotifiedScale = _scale;
      widget.onScaleChanged!(_scale);
    }
    if (widget.onCenterChanged != null) {
      final transformer = CoordinateTransformer(
        scale: _scale,
        vTranslate: _vTranslate,
        rotation: _rotation,
        sWidth: _sWidth,
        sHeight: _sHeight,
      );
      final currentCenter = transformer.vCoordToSCoord(
        ui.Offset(_viewSize.width / 2, _viewSize.height / 2),
      );
      if (currentCenter != _lastNotifiedCenter) {
        _lastNotifiedCenter = currentCenter;
        widget.onCenterChanged!(currentCenter);
      }
    }
  }

  // ── Initialization ──────────────────────────────────────────────────────────

  Future<void> _initImage() async {
    var path = _resolvedFilePath;
    if (path == null) return;

    Future<List<int>?> probe(String file) async {
      try {
        return await ffiImageDecoder.getImageDimensionsAsync(
          file,
          cropBorders: widget.cropBorders,
        );
      } catch (_) {
        return null;
      }
    }

    var outSize = await probe(path);

    if (!mounted || _resolvedFilePath != path) return;

    if (outSize == null || outSize[0] == 0 || outSize[1] == 0) {
      try {
        // What the native decoder cannot read on this system, as a PNG
        // decoded by Flutter.
        final convertedPath =
            await convertLegacyIosAvifToPng(path) ??
            await convertWithFlutterToPng(path);
        if (!mounted || _resolvedFilePath != path) return;
        if (convertedPath != null) {
          path = convertedPath;
          _resolvedFilePath = path;
          outSize = await probe(path);
        }
      } catch (e, st) {
        recordError(e, stack: st, source: 'reader image conversion');
      }
    }

    if (!mounted || _resolvedFilePath != path) return;

    if (outSize == null || outSize[0] == 0 || outSize[1] == 0) {
      final msg = 'Failed to analyze image: $path';
      _recordPageError(msg);
      if (mounted) {
        setState(() => _loadState = LoadState.failed);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onError?.call(msg);
        });
      }
      return;
    }

    _sWidth = widget.srcRect != null
        ? widget.srcRect!.width.toInt()
        : outSize[0];
    _sHeight = widget.srcRect != null
        ? widget.srcRect!.height.toInt()
        : outSize[1];

    if (widget.preloadData != null) {
      widget.preloadData!.resolvedFilePath = path;
    }

    if (mounted && _viewSize.width > 0 && _viewSize.height > 0) {
      _setupInitialViewState();
    }
  }

  /// Fits the page to the view. [keepTiles] leaves the decoded tiles alone
  /// when the view's size does not change which layers they are cut for.
  void _setupInitialViewState({bool keepTiles = false}) {
    final transformer = CoordinateTransformer(
      scale: 1.0,
      vTranslate: ui.Offset.zero,
      rotation: _rotation,
      sWidth: _sWidth,
      sHeight: _sHeight,
    );

    final effWidth = transformer.effectiveSWidth.toDouble();
    final effHeight = transformer.effectiveSHeight.toDouble();

    _scale = _calcMinScaleForType(effWidth, effHeight);

    final double tx = (_viewSize.width - (effWidth * _scale)) / 2;
    final double ty = (_viewSize.height - (effHeight * _scale)) / 2;
    _vTranslate = ui.Offset(tx, ty);

    final baseSampleSize = _sampleSizeAt(_scale);
    if (!(keepTiles &&
        _isInitialized &&
        baseSampleSize == _tilingEngine.baseSampleSize)) {
      _tilingEngine.initialiseTileMap(
        sWidth: _sWidth,
        sHeight: _sHeight,
        maxTile: 2048,
        baseSampleSize: baseSampleSize,
      );
    }

    _isInitialized = true;
    _refreshTiles();
  }

  // ── Scale and Type Calculations ────────────────────────────────────────────

  ScaleType get _effectiveScaleType =>
      resolveEffectiveScaleType(widget.fit, widget.minimumScaleType);

  double _calcMinScaleForType(double effWidth, double effHeight) =>
      calculateMinScaleForType(
        effWidth: effWidth,
        effHeight: effHeight,
        viewSize: _viewSize,
        effectiveScaleType: _effectiveScaleType,
        customMinScale: widget.minScale,
      );

  double _getMinScale() {
    final transformer = CoordinateTransformer(
      scale: 1.0,
      vTranslate: ui.Offset.zero,
      rotation: _rotation,
      sWidth: _sWidth,
      sHeight: _sHeight,
    );
    return _calcMinScaleForType(
      transformer.effectiveSWidth.toDouble(),
      transformer.effectiveSHeight.toDouble(),
    );
  }

  double _getMaxScale() => _getMinScale() * 8.0;

  double _clampScale(double scale) =>
      max(_getMinScale(), min(_getMaxScale(), scale));

  // ── Pan clamping ─────────────────────────────────────────────────────────────

  ui.Offset _clampTranslate(ui.Offset translate, double scale) =>
      clampPanTranslation(
        translate: translate,
        scale: scale,
        rotation: _rotation,
        sWidth: _sWidth,
        sHeight: _sHeight,
        viewSize: _viewSize,
        panLimit: widget.panLimit,
      );

  // ── Tile loading ─────────────────────────────────────────────────────────────

  /// The sample size that gives each screen pixel a decoded pixel at [scale].
  int _sampleSizeAt(double scale) =>
      sampleSizeForScale(scale * _pixelRatio, min(_sWidth, _sHeight));

  void _refreshTiles() {
    if (!_isInitialized || _resolvedFilePath == null) return;

    final transformer = CoordinateTransformer(
      scale: _scale,
      vTranslate: _vTranslate,
      rotation: _rotation,
      sWidth: _sWidth,
      sHeight: _sHeight,
    );

    _tilingEngine.refreshRequiredTiles(
      visible: transformer.viewToFileRect(ui.Offset.zero & _viewSize),
      targetSampleSize: min(
        _sampleSizeAt(_scale),
        _tilingEngine.baseSampleSize,
      ),
      loadTile: _loadTile,
    );
  }

  void _loadTile(Tile tile) {
    if (_resolvedFilePath == null) return;
    tile.loading = true;
    final generation = tile.generation;

    var fileRect = tile.sRect;
    if (widget.srcRect != null) {
      fileRect = fileRect.translate(widget.srcRect!.left, widget.srcRect!.top);
    }

    final params = DecodeParams(
      filePath: _resolvedFilePath!,
      left: fileRect.left.toInt(),
      top: fileRect.top.toInt(),
      right: fileRect.right.toInt(),
      bottom: fileRect.bottom.toInt(),
      sampleSize: tile.sampleSize,
      cropBorders: widget.cropBorders,
    );
    ffiImageDecoder.decodeRegionAsync(params, cancelToken: tile).then((
      result,
    ) async {
      // The tile was released while it decoded.
      if (tile.generation != generation) {
        if (result.pointerAddress != null) {
          freeNativePixels(result.pointerAddress!);
        }
        return;
      }
      if (result.pointerAddress == null) {
        tile.loading = false;
        final msg = result.error ?? 'Unknown error';
        if (msg != 'Cancelled') _tileFailed(tile, msg);
        return;
      }
      final destWidth =
          (fileRect.right.toInt() - fileRect.left.toInt()) ~/ tile.sampleSize;
      final destHeight =
          (fileRect.bottom.toInt() - fileRect.top.toInt()) ~/ tile.sampleSize;
      final ui.Image img;
      try {
        img = await imageFromNativePixels(
          result.pointerAddress!,
          destWidth,
          destHeight,
        );
      } catch (e) {
        if (tile.generation != generation) return;
        tile.loading = false;
        if (mounted) _tileFailed(tile, e.toString());
        return;
      }
      if (!mounted || tile.generation != generation) {
        img.dispose();
        return;
      }
      tile.image = img;
      tile.loading = false;
      if (_loadState != LoadState.completed) {
        _loadState = LoadState.completed;
        _notifyStateChanged();
        widget.onReady?.call();
        widget.onImageLoaded?.call(_sWidth, _sHeight);
      }
      _scheduleBatchRebuild();
    });
  }

  /// A tile that cannot be decoded is not asked again; a page with no tile at
  /// all shows its error and Retry.
  void _tileFailed(Tile tile, String message) {
    tile.failed = true;
    if (!mounted || _loadState == LoadState.completed) return;
    _recordPageError(message);
    setState(() => _loadState = LoadState.failed);
    widget.onError?.call(message);
  }

  // ── Batch Rebuild ──────────────────────────────────────────────────────────

  /// Coalesces multiple tile-completion setState calls into a single rebuild
  /// per microtask frame. Prevents cascading rebuilds when several tiles
  /// finish decoding within the same event loop iteration.
  void _scheduleBatchRebuild() {
    if (!_rebuildScheduled) {
      _rebuildScheduled = true;
      Future.microtask(() {
        if (!mounted) return;
        _rebuildScheduled = false;
        setState(() {});
        _refreshTiles();
      });
    }
  }

  // ── Gesture handlers ─────────────────────────────────────────────────────────

  void _handleScaleStart(ScaleStartDetails details) {
    final bool quick = _doubleTapPending && widget.quickScaleEnabled;
    _doubleTapPending = false;
    if (details.pointerCount > 1) _afterPinch = true;
    final travelled = details.focalPoint - _fingerDown;
    _alongPages = switch (widget.pageController) {
      final pages? when pages.hasClients =>
        pages.position.axis == Axis.horizontal
            ? travelled.dx.abs() > travelled.dy.abs()
            : travelled.dy.abs() > travelled.dx.abs(),
      _ => false,
    };
    _panFrom =
        (_animationController.isAnimating ? _flingTo : null) ?? _vTranslate;
    _flingTo = null;
    // The double-tap zoom keeps running into a quick scale until the drag
    // takes over, so a drag too small to scale still ends at the tap's zoom.
    if (!quick && _animationController.isAnimating) {
      _animationController.stop();
    }
    _scaleStart = _scale;
    _vTranslateStart = _vTranslate;
    _focalPointStart = details.localFocalPoint;
    _lastGlobalFocalPoint = details.focalPoint;
    _isQuickScaling = quick;
    _quickScaleMoved = false;
    if (!quick) {
      _quickScaleLastDistance = -1;
      _quickScaleSCenter = null;
    }
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (!_isInitialized) return;

    final ui.Offset currentGlobalFocal = details.focalPoint;
    final ui.Offset globalDelta = currentGlobalFocal - _lastGlobalFocalPoint;
    _lastGlobalFocalPoint = currentGlobalFocal;

    double newScale = _scale;
    ui.Offset newTranslate = _vTranslate;

    if (widget.zoomEnabled && details.scale != 1.0) {
      _isQuickScaling = false;
      newScale = _clampScale(_scaleStart * details.scale);
    } else if (widget.quickScaleEnabled && _isQuickScaling) {
      final double dy = details.localFocalPoint.dy;
      final double dist = (dy - _focalPointStart.dy).abs() * 2 + 20;

      if (_quickScaleLastDistance < 0) _quickScaleLastDistance = dist;
      final bool isUpwards = dy < _quickScaleLastY;
      _quickScaleLastY = dy;

      final double spanDiff =
          (1 - (dist / _quickScaleLastDistance)).abs() * 0.5;
      if (spanDiff > 0.03 || _quickScaleMoved) {
        _quickScaleMoved = true;
        _animationController.stop();
        final double multiplier = isUpwards ? (1 + spanDiff) : (1 - spanDiff);
        newScale = _clampScale(_scale * multiplier);
        if (_quickScaleSCenter != null) {
          newTranslate = _translationForScaleAndCenter(
            newScale,
            _quickScaleSCenter!,
          );
        }
      }
      _quickScaleLastDistance = dist;
    }

    if (widget.panEnabled && !_isQuickScaling) {
      if (details.pointerCount == 1) {
        newTranslate = _panOrTurn(globalDelta, newScale, details.focalPoint);
      } else if (details.pointerCount > 1) {
        newTranslate = _clampTranslate(
          pinchTranslation(
            translateStart: _vTranslateStart,
            focalStart: _focalPointStart,
            focal: details.localFocalPoint,
            scaleRatio: newScale / _scaleStart,
          ),
          newScale,
        );
      }
    }

    setState(() {
      _scale = newScale;
      _vTranslate = newTranslate;
    });
    _notifyStateChanged();
    _refreshTiles();
  }

  /// Pans the picture by [move] at [scale], turning the page with what is
  /// left over, and returns where the picture is then. [finger] is where the
  /// finger is, in global coordinates: the page moves under it.
  ui.Offset _panOrTurn(ui.Offset move, double scale, ui.Offset finger) {
    final pages = widget.pageController;
    if (pages == null ||
        !pages.hasClients ||
        _afterPinch ||
        (!_alongPages && _pageDrag == null)) {
      return _clampTranslate(_vTranslate + move, scale);
    }
    final position = pages.position;
    final horizontal = position.axis == Axis.horizontal;
    final reversed = axisDirectionIsReversed(position.axisDirection);
    final (:translate, :page) = sharePan(
      axis: position.axis,
      translate: _vTranslate,
      from: _panFrom,
      move: move,
      turned: _pageDrag == null
          ? 0
          : (position.pixels - _pageRest) * (reversed ? 1 : -1),
      always: _scale <= _getMinScale() * 1.01,
      clamp: (t) => _clampTranslate(t, scale),
    );
    if (page != 0) {
      if (_pageDrag == null) {
        _pageRest = pages.page!.round() * position.viewportDimension;
        _pageDrag = position.drag(
          DragStartDetails(globalPosition: finger),
          () => _pageDrag = null,
        );
      }
      _pageDrag!.update(
        DragUpdateDetails(
          globalPosition: finger,
          delta: horizontal ? ui.Offset(page, 0) : ui.Offset(0, page),
          primaryDelta: page,
        ),
      );
    }
    return translate;
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    if (details.pointerCount == 0) _afterPinch = false;
    final pageDrag = _pageDrag;
    if (pageDrag == null &&
        widget.panEnabled &&
        _isInitialized &&
        !_isQuickScaling) {
      final velocity = details.velocity.pixelsPerSecond;
      if (velocity.distance > 400) {
        final targetTranslate = _clampTranslate(
          _vTranslate + velocity * ReaderMotion.flingTravel,
          _scale,
        );
        if ((targetTranslate - _vTranslate).distance > 10) {
          _flingTo = targetTranslate;
          _startAnimation(
            _scale,
            _scale,
            _vTranslate,
            targetTranslate,
            ReaderMotion.flingDuration,
            curve: Curves.decelerate,
          );
        }
      }
    }
    _isQuickScaling = false;
    _notifyStateChanged();
    _refreshTiles();

    if (pageDrag == null) return;
    final pages = widget.pageController!;
    final position = pages.position;
    final double currentPageValue = pages.page ?? 0.0;
    final int targetPage = settlePage(
      currentPageValue,
      position.axisDirection,
      details.velocity.pixelsPerSecond,
    );
    // Settled in the time the release speed takes, so the page carries on
    // at the finger's pace rather than speeding up or braking.
    final extent = position.viewportDimension;
    final duration = ReaderMotion.settle(
      distance: (targetPage - currentPageValue) * extent,
      extent: extent,
      velocity: pageScrollDeltaForPan(
        position.axisDirection,
        details.velocity.pixelsPerSecond,
      ),
    );
    if (duration == Duration.zero) {
      pageDrag.cancel();
      return;
    }
    pages.animateToPage(
      targetPage,
      duration: duration,
      curve: ReaderMotion.quinticOut,
    );
  }

  void _endDoubleTapPending() {
    if (!_doubleTapPending) return;
    _doubleTapPending = false;
    _notifyStateChanged();
  }

  void _handleDoubleTapDown(TapDownDetails details) {
    if (!_isInitialized) return;

    final double minScale = _getMinScale();
    final double dtScale = minScale * 2.5;
    final double clampedDtScale = min(_getMaxScale(), dtScale);
    final double targetScale = (_scale > minScale * 1.5)
        ? minScale
        : clampedDtScale;

    if (widget.quickScaleEnabled) {
      _doubleTapPending = true;
      _notifyStateChanged();
      _quickScaleLastY = details.localPosition.dy;
      _quickScaleLastDistance = -1;
      final transformer = CoordinateTransformer(
        scale: _scale,
        vTranslate: _vTranslate,
        rotation: _rotation,
        sWidth: _sWidth,
        sHeight: _sHeight,
      );
      _quickScaleSCenter = transformer.vCoordToSCoord(details.localPosition);
    }

    final ui.Offset tapPosition = details.localPosition;
    final ui.Offset relativeTap = tapPosition - _vTranslate;
    final ui.Offset targetTranslate = _clampTranslate(
      tapPosition - relativeTap * (targetScale / _scale),
      targetScale,
    );

    _scaleAnimation = Tween<double>(begin: _scale, end: targetScale).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutQuad,
      ),
    );
    _translateAnimation =
        Tween<ui.Offset>(begin: _vTranslate, end: targetTranslate).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOutQuad,
          ),
        );
    _animationController.duration = widget.doubleTapZoomDuration;
    _animationController.forward(from: 0.0);
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _pixelRatio = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 1.0;
        final double screenWidth =
            MediaQuery.maybeOf(context)?.size.width ?? 300.0;
        final double screenHeight =
            MediaQuery.maybeOf(context)?.size.height ?? 300.0;

        final double newHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : (_sHeight > 0 && _sWidth > 0 && constraints.maxWidth.isFinite)
            ? (constraints.maxWidth * _sHeight / _sWidth)
            : (constraints.minHeight > 0
                  ? constraints.minHeight
                  : screenHeight);

        final double newWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : (_sHeight > 0 && _sWidth > 0 && newHeight.isFinite)
            ? (newHeight * _sWidth / _sHeight)
            : (constraints.minWidth > 0 ? constraints.minWidth : screenWidth);

        if (_viewSize.width != newWidth || _viewSize.height != newHeight) {
          final bool isFirstLayout = _viewSize == ui.Size.zero;
          _viewSize = ui.Size(newWidth, newHeight);
          if (isFirstLayout) {
            // No debounce for initial layout — start loading immediately
            if (_sWidth > 0 && _sHeight > 0) {
              _setupInitialViewState();
            } else if (_resolvedFilePath != null) {
              _initImage();
            }
          } else {
            _resizeTimer?.cancel();
            _resizeTimer = Timer(const Duration(milliseconds: 150), () {
              if (!mounted) return;
              if (_sWidth > 0 && _sHeight > 0) {
                setState(() => _setupInitialViewState(keepTiles: true));
              } else if (_resolvedFilePath != null) {
                _initImage();
              }
            });
          }
        }

        // Displays custom state widget if image is not ready
        if (_loadState != LoadState.completed || !_isInitialized) {
          final stateWidget = widget.loadStateChanged?.call(_makeImageState());
          if (stateWidget != null) return stateWidget;

          // Default UI
          return switch (_loadState) {
            LoadState.loading => Center(
              child: _loadingProgress?.expectedTotalBytes != null
                  ? CircularProgressIndicator(
                      value:
                          _loadingProgress!.cumulativeBytesLoaded /
                          _loadingProgress!.expectedTotalBytes!,
                    )
                  : const CircularProgressIndicator(),
            ),
            LoadState.failed => Center(
              child: GestureDetector(
                onTap: () => _loadFromProvider(evictCache: true),
                child: Icon(
                  Symbols.broken_image_rounded,
                  color: context.shiori.color.fgMuted,
                  size: 48,
                ),
              ),
            ),
            LoadState.completed => const SizedBox.shrink(),
          };
        }

        return Listener(
          onPointerDown: (event) => _fingerDown = event.position,
          child: GestureDetector(
            onScaleStart: widget.zoomEnabled || widget.panEnabled
                ? _handleScaleStart
                : null,
            onScaleUpdate: widget.zoomEnabled || widget.panEnabled
                ? _handleScaleUpdate
                : null,
            onScaleEnd: widget.zoomEnabled || widget.panEnabled
                ? _handleScaleEnd
                : null,
            onDoubleTapDown: widget.zoomEnabled ? _handleDoubleTapDown : null,
            onDoubleTap: widget.zoomEnabled ? _endDoubleTapPending : null,
            // A scale start follows the cancel in the same turn; clearing later keeps it.
            onDoubleTapCancel: widget.zoomEnabled
                ? () => scheduleMicrotask(_endDoubleTapPending)
                : null,
            child: ClipRect(
              child: SubsamplingImageRenderWidget(
                tilingEngine: _tilingEngine,
                scale: _scale,
                vTranslate: _vTranslate,
                rotation: _rotation,
                sWidth: _sWidth,
                sHeight: _sHeight,
                color: widget.color,
                colorBlendMode: widget.colorBlendMode,
                filterQuality: widget.filterQuality,
                preferredSize: _viewSize,
              ),
            ),
          ),
        );
      },
    );
  }
}
