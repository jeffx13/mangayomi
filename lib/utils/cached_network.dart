import 'package:extended_image/extended_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';

/// The width, in pixels, a thumbnail decodes at: a cover of 180 points on a
/// 3x screen, or 250 on a 2x one. A smaller source keeps its own size.
///
/// The bound used to be the file's encoded size (200 KB), which most covers
/// are under, so nearly all of them decoded at full size.
const int coverDecodeWidth = 512;

/// Returns an `ImageProvider` for a manga / anime cover URL that decodes at
/// thumbnail resolution rather than the source resolution.
///
/// Source covers are commonly 720x1080 or larger (~3 MB decoded RGBA per
/// cover). When used directly in a library grid or list, every visible
/// thumbnail fills `imageCache` with a 3 MB blob even though it renders at
/// ~150x220 logical pixels. Wrapping the provider in `ExtendedResizeImage`
/// instructs the decoder to resample to a much smaller bitmap before it
/// hits the cache, so the same in-memory budget holds far more thumbnails
/// and scrolling stops thrashing.
///
/// Use this for thumbnail call sites (library grid / list, browse search
/// cards, tracker results, calendar, etc.). Do *not* use it for large hero
/// covers (manga detail page) or for reader pages, which need full
/// resolution.
ImageProvider coverProvider(
  String url, {
  Map<String, String>? headers,
  bool cache = true,
  Duration? cacheMaxAge,
}) {
  return ExtendedResizeImage(
    CustomExtendedNetworkImageProvider(
      url,
      headers: headers,
      cache: cache,
      cacheMaxAge: cacheMaxAge,
      // A cover from a host that does not answer gives up and shows its
      // title, rather than staying an empty tile for minutes.
      timeLimit: const Duration(seconds: 20),
    ),
    width: coverDecodeWidth,
    maxBytes: null,
    policy: ResizeImagePolicy.fit,
  );
}

Widget cachedNetworkImage({
  Map<String, String>? headers,
  required String imageUrl,
  required double? width,
  required double? height,
  required BoxFit? fit,
  AlignmentGeometry? alignment,
  bool useCustomNetworkImage = true,
  Widget errorWidget = const Icon(Symbols.error_rounded, fill: 1, size: 50),
}) {
  // its callers are all cards and thumbnails: decoded at thumbnail size
  return ExtendedImage(
    image: ExtendedResizeImage(
      useCustomNetworkImage
          ? CustomExtendedNetworkImageProvider(imageUrl, headers: headers)
          : ExtendedNetworkImageProvider(imageUrl, headers: headers),
      width: coverDecodeWidth,
      maxBytes: null,
      policy: ResizeImagePolicy.fit,
    ),
    width: width,
    height: height,
    fit: fit,
    filterQuality: FilterQuality.medium,
    mode: ExtendedImageMode.none,
    handleLoadingProgress: true,
    loadStateChanged: (state) {
      if (state.extendedImageLoadState == LoadState.failed) {
        return errorWidget;
      }
      return null;
    },
  );
}

Widget cachedCompressedNetworkImage({
  Map<String, String>? headers,
  required String imageUrl,
  required double? width,
  required double? height,
  required BoxFit? fit,
  AlignmentGeometry? alignment,
  bool useCustomNetworkImage = true,
  Widget errorWidget = const Icon(Symbols.error_rounded, fill: 1, size: 50),
}) {
  // by width: a 5 KB bound decoded a cover as small as its file compressed,
  // often blurred to a few dozen pixels
  return ExtendedImage(
    image: ExtendedResizeImage(
      useCustomNetworkImage
          ? CustomExtendedNetworkImageProvider(imageUrl, headers: headers)
          : ExtendedNetworkImageProvider(imageUrl, headers: headers),
      width: coverDecodeWidth,
      maxBytes: null,
      policy: ResizeImagePolicy.fit,
    ),
    width: width,
    height: height,
    fit: fit,
    filterQuality: FilterQuality.medium,
    mode: ExtendedImageMode.none,
    handleLoadingProgress: true,
    clearMemoryCacheWhenDispose: true,
    loadStateChanged: (state) {
      if (state.extendedImageLoadState == LoadState.failed) {
        return errorWidget;
      }
      return null;
    },
  );
}
