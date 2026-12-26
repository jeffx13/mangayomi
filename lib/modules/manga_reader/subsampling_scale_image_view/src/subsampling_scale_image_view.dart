import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import 'package:mangayomi/modules/manga_reader/managers/panel_reading.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/ffi_image_decoder.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/page_gestures.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/page_viewport.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_controller.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_image_painter.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_image_resolver.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_types.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/tiling_engine.dart';
import 'package:mangayomi/modules/manga_reader/utils/page_sharpen.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_states.dart';
import 'package:mangayomi/modules/manga_reader/words/page_marks.dart';
import 'package:mangayomi/modules/manga_reader/words/picture_view.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/error_toast.dart';

export 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_types.dart';

class SubsamplingScaleImageView extends StatefulWidget {
  final ImageProvider<Object> image;

  /// Loaded from this file at once, past the provider.
  final String? resolvedFilePath;

  final UChapDataPreload? preloadData;

  /// What to show while loading or failed; null for the default.
  final Widget? Function(SubsamplingImageState state)? loadStateChanged;

  /// The rotation of a page wider than tall (0, 90, 180 or 270 degrees),
  /// decided from the page's real size; 0 leaves every page upright.
  final int wideRotation;
  final bool doubleTapZoomEnabled;
  final bool isVisible;

  final bool cropBorders;

  final ScaleType minimumScaleType;

  final Duration doubleTapZoomDuration;

  final Color? color;

  final BlendMode? colorBlendMode;

  final FilterQuality filterQuality;

  final Sharpening? sharpening;

  final SubsamplingScaleImageViewController? controller;

  /// The PageView a drag turns once it leaves the picture's edge.
  final PageController? pageController;

  /// Told the file the picture is decoded from, before it is.
  final ValueChanged<String>? onFile;

  final VoidCallback? onReady;

  final void Function(int width, int height)? onImageLoaded;

  const SubsamplingScaleImageView({
    super.key,
    required this.image,
    this.resolvedFilePath,
    this.preloadData,
    this.loadStateChanged,
    this.wideRotation = 0,
    this.doubleTapZoomEnabled = true,
    this.cropBorders = false,
    this.isVisible = true,
    this.srcRect,
    this.minimumScaleType = ScaleType.centerInside,
    this.doubleTapZoomDuration = ShioriMotion.enter,
    this.color,
    this.colorBlendMode,
    this.filterQuality = FilterQuality.medium,
    this.sharpening,
    this.controller,
    this.pageController,
    this.onFile,
    this.onReady,
    this.onImageLoaded,
  });

  /// The part of the image shown, where a page is cut.
  final Rect? srcRect;

  @override
  State<SubsamplingScaleImageView> createState() =>
      _SubsamplingScaleImageViewState();
}

class _SubsamplingScaleImageViewState extends State<SubsamplingScaleImageView>
    with SingleTickerProviderStateMixin
    implements SubsamplingPageView {
  TilingEngine _tilingEngine = TilingEngine();
  bool _isInitialized = false;
  bool _rebuildScheduled = false;

  @override
  late final viewport = PageViewport(
    vsync: this,
    wideRotation: () => widget.wideRotation,
    fitType: () => widget.minimumScaleType,
  );
  late final _gestures = PageGestures(
    viewport,
    isLaidOut: () => _isInitialized,
    onGesture: _onGesture,
  );

  double _pixelRatio = 1.0;

  LoadState _loadState = LoadState.loading;
  ImageChunkEvent? _loadingProgress;
  String? _resolvedFilePath;
  final _file = PageFileLoad();

  Timer? _resizeTimer;

  @override
  bool get isLaidOut => _isInitialized;

  @override
  bool get isReady => _loadState == LoadState.completed && _isInitialized;

  @override
  bool get isQuickZooming => _gestures.isQuickZooming;

  @override
  void initState() {
    super.initState();
    viewport.addListener(_onMoved);
    widget.controller?.attach(this);
    widget.preloadData?.reload.addListener(_onReload);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadFromProvider();
    });
  }

  @override
  void dispose() {
    _resizeTimer?.cancel();
    _file.cancel();
    widget.preloadData?.reload.removeListener(_onReload);
    widget.controller?.detach(this);
    viewport.dispose();
    _tilingEngine.dispose();
    super.dispose();
  }

  void _onMoved() {
    if (!mounted) return;
    setState(() {});
    widget.controller?.viewChanged();
    _refreshTiles();
  }

  void _onGesture() {
    if (!mounted) return;
    widget.controller?.viewChanged();
    _refreshTiles();
  }

  @override
  void didUpdateWidget(covariant SubsamplingScaleImageView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(this);
    }
    if (oldWidget.preloadData != widget.preloadData) {
      oldWidget.preloadData?.reload.removeListener(_onReload);
      widget.preloadData?.reload.addListener(_onReload);
    }

    final imageChanged =
        widget.resolvedFilePath != oldWidget.resolvedFilePath ||
        (widget.resolvedFilePath == null && widget.image != oldWidget.image);
    final cropChanged = widget.cropBorders != oldWidget.cropBorders;
    final scaleTypeChanged =
        widget.minimumScaleType != oldWidget.minimumScaleType ||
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
        for (final grid in _tilingEngine.tileMap.values) {
          for (final tile in grid) {
            tile.cancelLoad();
          }
        }
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _refreshTiles();
          }
        });
      }
    }
  }

  void _onReload() {
    if (_loadState == LoadState.failed) _loadFromProvider(retry: true);
  }

  /// Shows the card for [error], unless the reader has a new link to try in
  /// place of the one that failed: [url], loaded by [provider].
  Future<void> _fail(
    PageLoadError error, [
    String? url,
    ImageProvider? provider,
  ]) async {
    if (!mounted) return;
    final data = widget.preloadData;
    if (data != null) {
      final again = await ReaderPageRecovery.maybeOf(context)
          ?.recover(data, error, url ?? data.pageUrl?.url);
      if (!mounted || !identical(data, widget.preloadData)) return;
      if (again ?? false) {
        // Rebuilt with the new link, it is loading already.
        if (provider == null || widget.image == provider) {
          await _loadFromProvider();
        }
        return;
      }
      data.fail(error);
    }
    setState(() => _loadState = LoadState.failed);
  }

  Future<void> _loadFromProvider({bool retry = false}) async {
    _file.cancel();
    widget.preloadData?.failure = null;

    if (mounted) {
      setState(() {
        _loadState = LoadState.loading;
        _loadingProgress = null;
        _isInitialized = false;
      });
    }

    var resolvedFilePath = widget.resolvedFilePath;
    if (retry) {
      resolvedFilePath = await pathForRetry(
        widget.image,
        widget.preloadData?.resolvedFilePath ?? resolvedFilePath,
      );
      if (!mounted) return;
      widget.preloadData?.resolvedFilePath = resolvedFilePath;
    }
    if (resolvedFilePath != null) {
      _resolvedFilePath = resolvedFilePath;
      await _initImage();
      return;
    }

    final provider = widget.image;
    final url = widget.preloadData?.pageUrl?.url;
    final (fastPath, networkUrl, cacheFolderName) =
        await tryResolveFastPathProvider(provider);
    if (fastPath != null) {
      _resolvedFilePath = fastPath;
      await _initImage();
      return;
    }

    try {
      final file = await _file.load(
        provider,
        url: networkUrl,
        folder: cacheFolderName,
        onChunk: (chunk) {
          if (mounted) setState(() => _loadingProgress = chunk);
        },
        wanted: () => mounted,
      );
      if (file == null) return;
      _resolvedFilePath = file;
      if (mounted) await _initImage();
    } catch (e, st) {
      _recordPageError(e, st);
      _file.cancel();
      await _fail(PageLoadError.from(e), url, provider);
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
    reLoadCallback: () => _loadFromProvider(retry: true),
  );

  @override
  void reset() {
    if (!mounted || !_isInitialized) return;
    setState(() => _setupInitialViewState());
    _refreshTiles();
  }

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
        // What the native decoder cannot read on this system, decoded by
        // Flutter.
        final convertedPath = await convertWithFlutterToBmp(path);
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
      await _fail(PageLoadError(PageFailure.other, cause: msg));
      return;
    }

    viewport.sWidth = widget.srcRect != null
        ? widget.srcRect!.width.toInt()
        : outSize[0];
    viewport.sHeight = widget.srcRect != null
        ? widget.srcRect!.height.toInt()
        : outSize[1];

    if (widget.preloadData != null) {
      widget.preloadData!.resolvedFilePath = path;
    }
    widget.onFile?.call(_resolvedFilePath!);

    if (mounted && viewport.size.width > 0 && viewport.size.height > 0) {
      _setupInitialViewState();
    }
  }

  /// Fits the page to the view. [keepTiles] leaves the decoded tiles alone
  /// when the view's size does not change which layers they are cut for.
  void _setupInitialViewState({bool keepTiles = false}) {
    viewport.fit();
    final baseSampleSize = _sampleSizeAt(viewport.scale);
    if (!(keepTiles &&
        _isInitialized &&
        baseSampleSize == _tilingEngine.baseSampleSize)) {
      _tilingEngine.initialiseTileMap(
        sWidth: viewport.sWidth,
        sHeight: viewport.sHeight,
        maxTile: 2048,
        baseSampleSize: baseSampleSize,
      );
    }

    _isInitialized = true;
    _refreshTiles();
  }

  /// The sample size that gives each screen pixel a decoded pixel at [scale].
  int _sampleSizeAt(double scale) => sampleSizeForScale(
    scale * _pixelRatio,
    min(viewport.sWidth, viewport.sHeight),
  );

  void _refreshTiles() {
    if (!_isInitialized || _resolvedFilePath == null) return;
    _tilingEngine.refreshRequiredTiles(
      visible: viewport.transformer.viewToFileRect(
        ui.Offset.zero & viewport.size,
      ),
      targetSampleSize: min(
        _sampleSizeAt(viewport.scale),
        _tilingEngine.baseSampleSize,
      ),
      loadTile: _loadTile,
    );
  }

  Future<void> _loadTile(Tile tile) async {
    final file = _resolvedFilePath;
    if (file == null) return;
    final error = await decodeTile(
      tile,
      file: file,
      region: widget.srcRect,
      cropBorders: widget.cropBorders,
    );
    if (error != null) return _tileFailed(tile, error);
    if (tile.image == null || !mounted) return;
    if (_loadState != LoadState.completed) {
      _loadState = LoadState.completed;
      widget.controller?.viewChanged();
      widget.onReady?.call();
      widget.onImageLoaded?.call(viewport.sWidth, viewport.sHeight);
    }
    _scheduleBatchRebuild();
  }

  /// A tile that cannot be decoded is not asked again; a page with no tile at
  /// all shows its error and Retry.
  void _tileFailed(Tile tile, String message) {
    tile.failed = true;
    if (!mounted || _loadState == LoadState.completed) return;
    _recordPageError(message);
    widget.preloadData?.fail(PageLoadError(PageFailure.other, cause: message));
    setState(() => _loadState = LoadState.failed);
  }

  // One rebuild for the tiles that finish in the same turn of the event loop.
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _pixelRatio = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 1.0;
        final newSize = viewport.sizeFor(
          constraints,
          MediaQuery.maybeOf(context)?.size ?? const ui.Size(300, 300),
        );

        if (viewport.size != newSize) {
          final bool isFirstLayout = viewport.size == ui.Size.zero;
          viewport.size = newSize;
          if (isFirstLayout) {
            if (viewport.sWidth > 0 && viewport.sHeight > 0) {
              _setupInitialViewState();
            } else if (_resolvedFilePath != null) {
              _initImage();
            }
          } else {
            _resizeTimer?.cancel();
            _resizeTimer = Timer(const Duration(milliseconds: 150), () {
              if (!mounted) return;
              if (viewport.sWidth > 0 && viewport.sHeight > 0) {
                setState(() => _setupInitialViewState(keepTiles: true));
              } else if (_resolvedFilePath != null) {
                _initImage();
              }
            });
          }
        }

        if (_loadState != LoadState.completed || !_isInitialized) {
          final stateWidget = widget.loadStateChanged?.call(_makeImageState());
          if (stateWidget != null) return stateWidget;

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
                onTap: () => _loadFromProvider(retry: true),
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

        return _gestures.around(
          pages: widget.pageController,
          doubleTapDuration: widget.doubleTapZoomEnabled
              ? widget.doubleTapZoomDuration
              : null,
          takeDoubleTap: (global, zoom) =>
              PanelScope.of(context)?.take(global, zoom) ?? false,
          ClipRect(
            child: PageMarks(
              page: widget.preloadData,
              view: (_) => PictureView(
                drawn: viewport.translation & viewport.shownSize,
                region:
                    (widget.srcRect?.topLeft ?? ui.Offset.zero) &
                    ui.Size(
                      viewport.sWidth.toDouble(),
                      viewport.sHeight.toDouble(),
                    ),
                rotation: viewport.rotation,
              ),
              child: SubsamplingImageRenderWidget(
                tilingEngine: _tilingEngine,
                scale: viewport.scale,
                vTranslate: viewport.translation,
                rotation: viewport.rotation,
                sWidth: viewport.sWidth,
                sHeight: viewport.sHeight,
                color: widget.color,
                colorBlendMode: widget.colorBlendMode,
                filterQuality: widget.filterQuality,
                sharpening: widget.sharpening,
                preferredSize: viewport.size,
              ),
            ),
          ),
        );
      },
    );
  }
}
