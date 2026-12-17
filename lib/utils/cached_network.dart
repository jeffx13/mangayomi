import 'dart:typed_data';

import 'package:extended_image/extended_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/headers.dart';

/// The width in pixels thumbnails decode at: a 180-point cover on a 3x
/// screen, or 250 on 2x. Smaller images keep their own size.
///
/// The limit used to be the encoded file size (200 KB), which most covers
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
      timeLimit: _imageTimeLimit,
    ),
    width: coverDecodeWidth,
    maxBytes: null,
    policy: ResizeImagePolicy.fit,
  );
}

/// A title's cover for a grid, a list or a card: its custom one, else the
/// source's, either way at thumbnail size. Every screen asks here, so they
/// share one copy in memory and a title's page opens with its cover in place.
ImageProvider resolveCoverImage(Manga entry, WidgetRef ref) {
  if (entry.customCoverImage != null) return customCoverThumbnail(entry);
  // An orphaned/corrupted entry can have a null source or lang (e.g. its
  // source was uninstalled, or a legacy record). Skip source headers in that
  // case instead of force-unwrapping — otherwise the whole tile throws while
  // building and the entry becomes an un-removable "gray square". See #708.
  final canUseSourceHeaders =
      !(entry.isLocalArchive ?? false) &&
      entry.source != null &&
      entry.lang != null;
  return coverProvider(
    toImgUrl(entry.customCoverFromTracker ?? entry.imageUrl ?? ''),
    headers: canUseSourceHeaders
        ? ref.watch(
            headersProvider(
              source: entry.source!,
              lang: entry.lang!,
              sourceId: entry.sourceId,
            ),
          )
        : null,
  );
}

/// Custom covers by title, decoded once at thumbnail size. Each read of a
/// title returns a new list of the same bytes, whose new key decoded the
/// full image again on every rebuild.
// Keyed by length, so a new cover of exactly the same length only shows
// after a restart; hash the bytes if that ever happens.
final _customCovers = <int, (int, ImageProvider)>{};

ImageProvider customCoverThumbnail(Manga entry) {
  final bytes = entry.customCoverImage!;
  final id = entry.id ?? -1;
  final cached = _customCovers[id];
  if (cached != null && cached.$1 == bytes.length) return cached.$2;
  final provider = ResizeImage(
    MemoryImage(bytes as Uint8List),
    width: coverDecodeWidth,
    policy: ResizeImagePolicy.fit,
  );
  _customCovers[id] = (bytes.length, provider);
  return provider;
}

// A host that does not answer gives up instead of leaving a tile loading.
const _imageTimeLimit = Duration(seconds: 20);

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
  // All callers are cards and thumbnails, so decode at thumbnail size.
  return ExtendedImage(
    image: ExtendedResizeImage(
      useCustomNetworkImage
          ? CustomExtendedNetworkImageProvider(
              imageUrl,
              headers: headers,
              timeLimit: _imageTimeLimit,
            )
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
