import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/utils/page_sharpen.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_states.dart';
import 'package:mangayomi/modules/manga_reader/words/page_marks.dart';
import 'package:mangayomi/modules/manga_reader/words/picture_view.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/subsampling_scale_image_view.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/ffi_image_decoder.dart'
    show imageFromNativePixels;
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_image_resolver.dart';

class MinSubsamplingImage extends ConsumerStatefulWidget {
  final UChapDataPreload data;
  final BoxFit fit;
  final Color? color;
  final BlendMode? colorBlendMode;
  final bool cropBorders;
  final bool isHorizontal;

  final Widget? Function(SubsamplingImageState)? loadStateChanged;
  final int rotation;
  final Function(double width, double height)? onImageLoaded;

  /// Told the size of a page from its file before the page is decoded.
  /// Returns true when the page is being replaced, so it is not decoded.
  final bool Function(double width, double height)? onImageSize;

  const MinSubsamplingImage({
    super.key,
    required this.data,
    required this.fit,
    this.color,
    this.colorBlendMode,
    required this.cropBorders,
    required this.isHorizontal,
    this.loadStateChanged,
    this.rotation = 0,
    this.onImageLoaded,
    this.onImageSize,
  });

  @override
  ConsumerState<MinSubsamplingImage> createState() =>
      _MinSubsamplingImageState();
}

class _MinSubsamplingImageState extends ConsumerState<MinSubsamplingImage> {
  ui.Image? _uiImage;
  bool _isLoading = true;
  bool _hasError = false;
  ImageStreamListener? _streamListener;
  ImageStream? _imageStream;
  ImageChunkEvent? _loadingProgress;

  @override
  void initState() {
    super.initState();
    widget.data.reload.addListener(_onReload);
    if (widget.data.decodedImage != null) {
      _uiImage = widget.data.decodedImage!.clone();
      _isLoading = false;
      _hasError = false;
    } else {
      _loadImage();
    }
  }

  @override
  void didUpdateWidget(MinSubsamplingImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool dataChanged = widget.data != oldWidget.data;
    if (dataChanged) {
      oldWidget.data.reload.removeListener(_onReload);
      widget.data.reload.addListener(_onReload);
      _cleanStream();
      ffiImageDecoder.cancel(this);
      _uiImage?.dispose();
      _uiImage = null;
      if (widget.data.decodedImage != null) {
        _uiImage = widget.data.decodedImage!.clone();
        _isLoading = false;
        _hasError = false;
        return;
      }
      _loadImage(refresh: false);
      return;
    }
    if (widget.cropBorders != oldWidget.cropBorders) {
      _loadImage(refresh: true);
      return;
    }
    final bool imageLoaded =
        _uiImage == null && widget.data.decodedImage != null;
    if (imageLoaded) {
      _uiImage?.dispose();
      _uiImage = widget.data.decodedImage!.clone();
      _isLoading = false;
      _hasError = false;
      return;
    }
  }

  @override
  void dispose() {
    widget.data.reload.removeListener(_onReload);
    _cleanStream();
    ffiImageDecoder.cancel(this);
    _uiImage?.dispose();
    super.dispose();
  }

  void _cleanStream() {
    if (_streamListener != null && _imageStream != null) {
      _imageStream!.removeListener(_streamListener!);
    }
    _streamListener = null;
    _imageStream = null;
  }

  void _onReload() {
    if (_hasError) _loadImage(refresh: true, retry: true);
  }

  Future<void> _loadImage({bool refresh = false, bool retry = false}) async {
    _cleanStream();
    ffiImageDecoder.cancel(this);
    widget.data.failure = null;

    if (retry) {
      _hasError = false;
      _uiImage?.dispose();
      _uiImage = null;
    }
    if (refresh) {
      widget.data.decodedImage?.dispose();
      widget.data.decodedImage = null;
    }

    if (widget.data.decodedImage != null && !refresh) {
      _uiImage ??= widget.data.decodedImage!.clone();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = false;
          _loadingProgress = null;
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
        _loadingProgress = null;
      });
    }

    if (retry && mounted) {
      widget.data.resolvedFilePath = await pathForRetry(
        widget.data.getImageProvider(ref, true),
        widget.data.resolvedFilePath,
      );
      if (!mounted) return;
    }
    final String? path =
        widget.data.resolvedFilePath ?? await widget.data.getLocalFilePath;
    if (path != null) {
      widget.data.resolvedFilePath = path;
      if (isAnimatedFile(path)) widget.data.animated = true;
    }
    // A slice of a page is decoded on its own, from the file; a moving one is
    // neither cropped nor cut.
    final whole = widget.data.animated;
    if (path != null &&
        !whole &&
        (widget.cropBorders || widget.data.srcRect != null)) {
      await _loadFromPath(path);
    } else {
      if (path != null && !whole && widget.onImageSize != null) {
        final size = await _headerSize(path);
        if (!mounted) return;
        if (size != null && widget.onImageSize!(size.$1, size.$2)) return;
      }
      final provider = widget.data.getImageProvider(ref, true);
      final url = widget.data.pageUrl?.url;
      _imageStream = provider.resolve(ImageConfiguration.empty);
      _streamListener = ImageStreamListener(
        (info, syncCall) async {
          _cleanStream();
          try {
            final cachedPath =
                widget.data.resolvedFilePath ??
                await widget.data.getLocalFilePath;
            if (cachedPath != null) {
              widget.data.resolvedFilePath = cachedPath;
              if (isAnimatedFile(cachedPath)) widget.data.animated = true;
            }
            if (!widget.data.animated &&
                (widget.cropBorders || widget.data.srcRect != null)) {
              if (cachedPath != null) {
                await _loadFromPath(cachedPath);
                return;
              }
            }
            // A file that was not here before: Flutter clamps a page taller
            // than a texture, so it is cut by the file's own size.
            if (cachedPath != null &&
                !widget.data.animated &&
                widget.onImageSize != null) {
              final size = await _headerSize(cachedPath);
              if (!mounted) return;
              if (size != null && widget.onImageSize!(size.$1, size.$2)) return;
            }
            if (mounted) {
              widget.data.loadedWidth = info.image.width.toDouble();
              widget.data.loadedHeight = info.image.height.toDouble();
              widget.data.decodedImage?.dispose();
              widget.data.decodedImage = info.image.clone();
              final old = _uiImage;
              setState(() {
                _uiImage = info.image.clone();
                _isLoading = false;
                _loadingProgress = null;
              });
              old?.dispose();
              widget.onImageLoaded?.call(
                info.image.width.toDouble(),
                info.image.height.toDouble(),
              );
            }
          } finally {
            info.dispose();
          }
        },
        onChunk: (ImageChunkEvent event) {
          if (mounted) {
            setState(() {
              _loadingProgress = event;
            });
          }
        },
        onError: (err, stack) {
          _cleanStream();
          _recordPageError(err, stack);
          _fail(PageLoadError.from(err), url);
        },
      );
      _imageStream!.addListener(_streamListener!);
    }
  }

  /// Shows the card for [error], unless the reader has a new link to try in
  /// place of [url], the one that failed.
  Future<void> _fail(PageLoadError error, String? url) async {
    if (!mounted) return;
    final data = widget.data;
    final again = await ReaderPageRecovery.maybeOf(context)
        ?.recover(data, error, url);
    if (!mounted || !identical(data, widget.data)) return;
    if (again ?? false) {
      _loadImage(refresh: true);
      return;
    }
    data.fail(error);
    setState(() {
      _hasError = true;
      _isLoading = false;
      _loadingProgress = null;
    });
  }

  void _recordPageError(Object error, StackTrace? stack) => recordError(
    error,
    stack: stack,
    source: 'reader_page',
    detail: widget.data.pageUrl?.url ?? widget.data.localImagePath,
  );

  /// The size of the image at [path] from its header, without decoding it.
  Future<(double, double)?> _headerSize(String path) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromFilePath(path);
      try {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        final size = (
          descriptor.width.toDouble(),
          descriptor.height.toDouble(),
        );
        descriptor.dispose();
        return size;
      } finally {
        buffer.dispose();
      }
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadFromPath(String path) async {
    if (!mounted) return;

    try {
      // A part of a page was cut from the image as it is shown: without its
      // borders while they are cropped.
      final region = widget.data.srcRect;
      final cropBorders = widget.cropBorders;
      Future<List<int>?> probe(String file) =>
          ffiImageDecoder.getImageDimensionsAsync(
            file,
            cropBorders: cropBorders,
            cancelToken: this,
          );
      var readPath = path;
      List<int>? size;
      try {
        size = await probe(path);
      } catch (_) {
        // What the platform's decoder cannot read, decoded by Flutter.
        final converted = await convertWithFlutterToBmp(path);
        if (converted == null || !mounted) rethrow;
        readPath = converted;
        size = await probe(converted);
      }
      // Cancelled by a quick toggle: the next load answers.
      if (size == null || size.length < 2) return;
      // With the size the borders leave, a tall page is cut before its pixels.
      if (region == null &&
          mounted &&
          (widget.onImageSize?.call(size[0].toDouble(), size[1].toDouble()) ??
              false)) {
        return;
      }
      final dims = region != null
          ? [region.width.round(), region.height.round()]
          : size;

      final int croppedWidth = dims[0];
      final int croppedHeight = dims[1];
      final int left = region?.left.round() ?? 0;
      final int top = region?.top.round() ?? 0;

      if (!mounted) return;

      final bool isRotated = widget.rotation == 90 || widget.rotation == 270;
      final double aspect = isRotated
          ? (croppedHeight / croppedWidth)
          : (croppedWidth / croppedHeight);
      double targetWidth;
      double targetHeight;

      if (widget.isHorizontal) {
        final screenHeight =
            MediaQuery.of(context).size.height -
            MediaQuery.of(context).padding.top -
            MediaQuery.of(context).padding.bottom;
        targetHeight = screenHeight;
        targetWidth = screenHeight * aspect;
      } else {
        final screenWidth = MediaQuery.of(context).size.width;
        targetWidth = screenWidth;
        targetHeight = screenWidth / aspect;
      }

      widget.data.loadedWidth = targetWidth;
      widget.data.loadedHeight = targetHeight;

      const int sampleSize = 1;

      final result = await ffiImageDecoder.decodeRegionAsync(
        DecodeParams(
          filePath: readPath,
          left: left,
          top: top,
          right: left + croppedWidth,
          bottom: top + croppedHeight,
          sampleSize: sampleSize,
          cropBorders: cropBorders,
        ),
        cancelToken: this,
      );

      if (result.error == 'Cancelled') return;

      if (result.pointerAddress == null || result.error != null) {
        throw Exception(result.error ?? "Failed to decode region");
      }

      final ui.Image img = await imageFromNativePixels(
        result.pointerAddress!,
        croppedWidth ~/ sampleSize,
        croppedHeight ~/ sampleSize,
      );

      if (mounted) {
        widget.data.resolvedFilePath = path;
        widget.data.decodedImage?.dispose();
        widget.data.decodedImage = img.clone();
        final old = _uiImage;
        setState(() {
          _uiImage = img;
          _isLoading = false;
          _hasError = false;
        });
        old?.dispose();
        widget.onImageLoaded?.call(
          croppedWidth.toDouble(),
          croppedHeight.toDouble(),
        );
      } else {
        img.dispose();
      }
    } catch (e, st) {
      if (e.toString().contains('Cancelled')) return;
      _recordPageError(e, st);
      await _fail(PageLoadError.from(e), widget.data.pageUrl?.url);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_uiImage == null && widget.data.decodedImage != null) {
      _uiImage?.dispose();
      _uiImage = widget.data.decodedImage!.clone();
      _isLoading = false;
      _hasError = false;
    }

    final backgroundColor = ref.watch(backgroundColorStateProvider);
    final subsamplingState = SubsamplingImageState(
      loadState: _isLoading
          ? LoadState.loading
          : _hasError
          ? LoadState.failed
          : LoadState.completed,
      loadingProgress: _loadingProgress,
      reLoadCallback: () {
        _loadImage(refresh: true, retry: true);
      },
    );

    if (widget.loadStateChanged != null) {
      final customWidget = widget.loadStateChanged!(subsamplingState);
      if (customWidget != null) return customWidget;
    }

    final hasDimensions =
        widget.data.loadedHeight != null &&
        widget.data.loadedWidth != null &&
        widget.data.loadedWidth! > 0 &&
        widget.data.loadedHeight! > 0;

    final placeholderHeight = hasDimensions
        ? (widget.isHorizontal
              ? context.height(0.8)
              : MediaQuery.of(context).size.width *
                    (widget.data.loadedHeight! / widget.data.loadedWidth!))
        : context.height(0.8);
    final placeholderWidth = widget.isHorizontal
        ? (hasDimensions
              ? context.height(0.8) *
                    (widget.data.loadedWidth! / widget.data.loadedHeight!)
              : (widget.data.loadedWidth ?? context.width(0.8)))
        : double.infinity;

    if (_isLoading && _uiImage == null) {
      final double progress = _loadingProgress?.expectedTotalBytes != null
          ? _loadingProgress!.cumulativeBytesLoaded /
                _loadingProgress!.expectedTotalBytes!
          : 0;
      return Container(
        color: getBackgroundColor(backgroundColor),
        height: placeholderHeight,
        width: placeholderWidth,
        child: ReaderPageLoading(progress: progress),
      );
    }

    if (_hasError || _uiImage == null) {
      return Container(
        color: getBackgroundColor(backgroundColor),
        height: placeholderHeight,
        width: placeholderWidth,
        child: ReaderPageError(
          page: widget.data,
          onRetry: () {
            _loadImage(refresh: true, retry: true);
          },
        ),
      );
    }

    final Widget plain = RawImage(
      image: _uiImage,
      fit: widget.fit,
      color: widget.color,
      colorBlendMode: widget.colorBlendMode,
      filterQuality: FilterQuality.medium,
    );
    final sharpening = sharpeningOf(context, ref);
    final still = sharpening == null || widget.data.animated
        ? plain
        : SharpImage(
            image: _uiImage!,
            fit: widget.fit,
            how: sharpening,
            color: widget.color,
            colorBlendMode: widget.colorBlendMode,
            child: plain,
          );
    // Only the Image widget goes on past a moving picture's first frame.
    final Widget rawImage = widget.data.animated
        ? Image(
            image: widget.data.getImageProvider(ref, true),
            fit: widget.fit,
            color: widget.color,
            colorBlendMode: widget.colorBlendMode,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            frameBuilder: (_, child, frame, _) => frame == null ? still : child,
            errorBuilder: (_, _, _) => still,
          )
        : still;

    final quarterTurns = (widget.rotation ~/ 90) % 4;
    final image = _uiImage!;
    final size = Size(image.width.toDouble(), image.height.toDouble());
    return PageMarks(
      page: widget.data,
      view: (box) => PictureView.fitted(
        widget.fit,
        box: box,
        region: (widget.data.srcRect?.topLeft ?? Offset.zero) & size,
        rotation: widget.rotation,
      ),
      child: quarterTurns == 0
          ? rawImage
          : RotatedBox(quarterTurns: quarterTurns, child: rawImage),
    );
  }
}
