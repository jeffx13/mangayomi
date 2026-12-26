import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/manga_reader/utils/page_sharpen.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_motion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/widgets/color_filter_widget.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/modules/manga_reader/widgets/page_ground_box.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_states.dart';
import 'package:mangayomi/modules/manga_reader/words/page_marks.dart';
import 'package:mangayomi/modules/manga_reader/words/page_texts.dart';
import 'package:mangayomi/modules/manga_reader/words/picture_view.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/extensions/others.dart';

class ImageViewPaged extends ConsumerStatefulWidget {
  final UChapDataPreload data;
  final Function(UChapDataPreload data) onLongPressData;
  final Widget? Function(ssiv.SubsamplingImageState state) loadStateChanged;
  final bool doubleTapZoomEnabled;
  final void Function(int width, int height)? onImageLoaded;
  final PageController? pageController;
  final ssiv.SubsamplingScaleImageViewController? controller;
  final bool isVisible;

  const ImageViewPaged({
    super.key,
    required this.data,
    required this.onLongPressData,
    required this.loadStateChanged,
    this.doubleTapZoomEnabled = true,
    this.onImageLoaded,
    this.pageController,
    this.controller,
    this.isVisible = true,
  });

  @override
  ConsumerState<ImageViewPaged> createState() => _ImageViewPagedState();
}

class _ImageViewPagedState extends ConsumerState<ImageViewPaged> {
  bool _hasLandscapeZoomed = false;

  String? _resolvedFilePath;
  bool _isAnimated = false;
  int _animatedRetry = 0;
  bool _animatedFailed = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerChanged);
    widget.data.reload.addListener(_onReload);
    _resolvedFilePath = widget.data.resolvedFilePath;
    _resolveFilePath();
    _checkIfAnimated();
  }

  @override
  void didUpdateWidget(covariant ImageViewPaged oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
    final bool dataChanged = widget.data != oldWidget.data;
    if (dataChanged) {
      oldWidget.data.reload.removeListener(_onReload);
      widget.data.reload.addListener(_onReload);
      _animatedFailed = false;
    }
    final bool pathResolved = _resolvedFilePath != widget.data.resolvedFilePath;
    if (dataChanged || pathResolved) {
      _hasLandscapeZoomed = false;
      _resolvedFilePath = widget.data.resolvedFilePath;
      _resolveFilePath();
      _checkIfAnimated();
    }
    if (widget.isVisible && !oldWidget.isVisible) {
      _checkLandscapeZoom();
    } else if (!widget.isVisible) {
      // Zoomed again when it is turned back to.
      _hasLandscapeZoomed = false;
    }
  }

  Future<void> _checkIfAnimated() async {
    final data = widget.data;
    var isAnimated =
        data.animated ||
        (data.pageUrl?.url.trim().toLowerCase().contains('.gif') ?? false);
    if (!isAnimated) {
      // The file itself says, whatever its name: pages downloaded as .jpg
      // may be a GIF.
      final path = await data.getLocalFilePath;
      isAnimated = path != null && isAnimatedFile(path);
    }
    // Drawn without the decoder, which else says how large a page is.
    if (isAnimated && data.imageSize == null) {
      final path = await data.getLocalFilePath;
      try {
        if (path != null) {
          data.imageSize = await pictureSize(path, crop: false);
        }
      } catch (_) {
        // Not a picture: its view says so.
      }
    }

    if (mounted && _isAnimated != isAnimated) {
      setState(() {
        _isAnimated = isAnimated;
      });
    }
  }

  Future<void> _resolveFilePath() async {
    if (widget.data.resolvedFilePath != null) {
      if (mounted) {
        setState(() {
          _resolvedFilePath = widget.data.resolvedFilePath;
        });
      }
      return;
    }
    final path = await widget.data.getLocalFilePath;
    if (path != null) {
      widget.data.resolvedFilePath = path;
      if (mounted) {
        setState(() {
          _resolvedFilePath = path;
        });
      }
    }
  }

  @override
  void dispose() {
    widget.data.reload.removeListener(_onReload);
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onReload() {
    // The other pages are loaded again by their own view.
    if (_animatedFailed) _loadAnimatedAgain();
  }

  void _loadAnimatedAgain() => setState(() {
    _animatedFailed = false;
    _animatedRetry++;
  });

  Future<void> _animatedError(Object error, String? url) async {
    if (!mounted || _animatedFailed) return;
    final data = widget.data;
    final failure = PageLoadError.from(error);
    final again = await ReaderPageRecovery.maybeOf(context)
        ?.recover(data, failure, url);
    if (!mounted || !identical(data, widget.data)) return;
    if (again ?? false) return _loadAnimatedAgain();
    data.fail(failure);
    setState(() => _animatedFailed = true);
  }

  void _onControllerChanged() {
    if (widget.isVisible) {
      _checkLandscapeZoom();
    }
  }

  void _checkLandscapeZoom() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _performLandscapeZoom();
    });
  }

  void _performLandscapeZoom() {
    final controller = widget.controller;
    if (controller == null ||
        !controller.isReady ||
        !widget.isVisible ||
        !mounted) {
      return;
    }
    if (_hasLandscapeZoomed) return;

    final landscapeZoom = ref.read(landscapeZoomStateProvider);
    if (!landscapeZoom) return;

    final scaleType = ref.read(scaleTypeStateProvider);
    if (scaleType != ScaleType.fitScreen) return;

    final sWidth = controller.sWidth;
    final sHeight = controller.sHeight;
    if (sWidth <= sHeight || controller.rotation != 0) return;

    final currentScale = controller.scale;
    final minScale = controller.minScale;
    if (minScale <= 0.0) return;
    if ((currentScale - minScale).abs() > 0.01) return;

    final viewHeight =
        context.size?.height ?? MediaQuery.of(context).size.height;
    final targetScale = viewHeight / sHeight;

    final zoomStart = ref.read(zoomStartPositionStateProvider);
    Offset targetPoint;
    if (zoomStart == 0) {
      targetPoint = const Offset(0, 0);
    } else if (zoomStart == 1) {
      targetPoint = Offset(sWidth.toDouble(), 0);
    } else {
      targetPoint = Offset(sWidth / 2, sHeight / 2);
    }

    _hasLandscapeZoomed = true;
    Future.delayed(Duration(milliseconds: 200), () {
      // The PageView keeps the previous page mounted, so mounted alone would
      // still zoom a page the reader has already swiped away from.
      if (!mounted || !widget.isVisible || !controller.isReady) {
        _hasLandscapeZoomed = false;
        return;
      }
      if ((controller.scale - controller.minScale).abs() <= 0.01) {
        controller.animateScaleAndCenter(
          targetScale,
          targetPoint,
          // shiori: the double-tap zoom, tuned to feel physical rather than to the motion scale
          duration: const Duration(milliseconds: 800),
        );
      }
    });
  }

  Duration _doubleTapAnimationDuration() => ReaderMotion.doubleTapZoom(
    ref.read(doubleTapAnimationSpeedStateProvider),
  );

  @override
  Widget build(BuildContext context) {
    final scaleType = ref.watch(scaleTypeStateProvider);
    final image = widget.data.getImageProvider(ref, true);
    final (colorBlendMode, color) = chapterColorFIlterValues(context, ref);
    final cropBorders = ref.watch(cropBordersStateProvider);
    final dualPageRotateToFit = ref.watch(dualPageRotateToFitStateProvider);
    final dualPageRotateToFitInvert = ref.watch(
      dualPageRotateToFitInvertStateProvider,
    );

    final wideRotation = dualPageRotateToFit
        ? (dualPageRotateToFitInvert ? 270 : 90)
        : 0;

    final effectiveFit = switch (scaleType) {
      ScaleType.fitWidth => BoxFit.fitWidth,
      ScaleType.fitHeight => BoxFit.fitHeight,
      ScaleType.stretch => BoxFit.cover,
      _ => BoxFit.contain,
    };

    if (_resolvedFilePath != widget.data.resolvedFilePath &&
        widget.data.resolvedFilePath != null) {
      _resolvedFilePath = widget.data.resolvedFilePath;
    }

    final bool isAnimated = _isAnimated;

    final ssivScaleType = switch (scaleType) {
      ScaleType.fitScreen => ssiv.ScaleType.centerInside,
      ScaleType.stretch => ssiv.ScaleType.centerCrop,
      ScaleType.fitWidth => ssiv.ScaleType.fitWidth,
      ScaleType.fitHeight => ssiv.ScaleType.fitHeight,
      ScaleType.originalSize => ssiv.ScaleType.originalSize,
      ScaleType.smartFit => ssiv.ScaleType.smartFit,
    };

    Widget content;
    if (isAnimated) {
      final url = widget.data.pageUrl?.url;
      final Widget moving = Image(
        key: ValueKey(_animatedRetry),
        image: image,
        fit: effectiveFit,
        color: color,
        colorBlendMode: colorBlendMode,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (frame == null && !wasSynchronouslyLoaded) {
            return SizedBox(
              height: context.height(0.8),
              child: const ReaderPageLoading(progress: 0),
            );
          }
          return child;
        },
        errorBuilder: (context, error, stackTrace) {
          if (!_animatedFailed) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _animatedError(error, url),
            );
          }
          return SizedBox(
            height: context.height(0.8),
            child: _animatedFailed
                ? ReaderPageError(
                    page: widget.data,
                    onRetry: _loadAnimatedAgain,
                  )
                : const ReaderPageLoading(progress: 0),
          );
        },
      );
      content = PageMarks(
        page: widget.data,
        view: (box) {
          final size = widget.data.imageSize;
          return size == null
              ? null
              : PictureView.fitted(
                  effectiveFit,
                  box: box,
                  region: Offset.zero & size,
                );
        },
        child: moving,
      );
    } else {
      content = ssiv.SubsamplingScaleImageView(
        image: image,
        resolvedFilePath: _resolvedFilePath,
        preloadData: widget.data,
        colorBlendMode: colorBlendMode,
        color: color,
        minimumScaleType: ssivScaleType,
        filterQuality: FilterQuality.medium,
        sharpening: sharpeningOf(context, ref),
        doubleTapZoomEnabled: widget.doubleTapZoomEnabled,
        cropBorders: cropBorders,
        srcRect: widget.data.srcRect,
        onImageLoaded: widget.onImageLoaded,
        loadStateChanged: widget.loadStateChanged,
        pageController: widget.pageController,
        wideRotation: wideRotation,
        controller: widget.controller,
        isVisible: widget.isVisible,
        doubleTapZoomDuration: _doubleTapAnimationDuration(),
        onReady: _checkLandscapeZoom,
        onFile: (path) {
          // A page not on disk until now: before it is cut, or drawn still.
          if (isAnimatedFile(path)) {
            widget.data.animated = true;
            if (mounted) setState(() => _isAnimated = true);
          }
          if (ref.read(backgroundColorStateProvider) ==
              BackgroundColor.automatic) {
            askForGround(widget.data, path: path, cropBorders: cropBorders);
          }
        },
      );
    }

    return applyReaderColorFilter(
      GestureDetector(
        onLongPress: () => widget.onLongPressData.call(widget.data),
        onSecondaryTap: () => widget.onLongPressData.call(widget.data),
        child: content,
      ),
      ref,
    );
  }
}
