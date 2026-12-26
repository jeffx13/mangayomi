import 'dart:async';
import 'dart:typed_data';

import 'package:extended_image/extended_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/retry_when_online.dart';

/// The width in pixels a cover decodes at: one of 170 points on a 3x screen.
/// A smaller picture keeps its own size.
const coverDecodeWidth = 512;

/// The same for the cover at the head of a line, at most 53 points wide, in a
/// tenth of the memory.
const lineCoverDecodeWidth = 160;

/// At thumbnail size, smaller for a [line], so the cache holds many.
ImageProvider coverProvider(
  String url, {
  Map<String, String>? headers,
  Duration? cacheMaxAge,
  bool line = false,
}) => ExtendedResizeImage(
  CustomExtendedNetworkImageProvider(
    url,
    headers: headers,
    cacheMaxAge: cacheMaxAge,
    timeLimit: _imageTimeLimit,
  ),
  width: line ? lineCoverDecodeWidth : coverDecodeWidth,
  maxBytes: null,
  policy: ResizeImagePolicy.fit,
);

/// Every screen asks here, so lists share one copy in memory.
ImageProvider resolveCoverImage(
  Manga entry,
  WidgetRef ref, {
  bool line = false,
}) {
  if (entry.customCoverImage != null) {
    return customCoverThumbnail(entry, line: line);
  }
  // Without a source or language (its source is gone, or an old record) there
  // are no headers to ask for.
  final hasSource =
      !(entry.isLocalArchive ?? false) &&
      entry.source != null &&
      entry.lang != null;
  return coverProvider(
    toImgUrl(entry.customCoverFromTracker ?? entry.imageUrl ?? ''),
    headers: hasSource
        ? ref.watch(
            headersProvider(
              source: entry.source!,
              lang: entry.lang!,
              sourceId: entry.sourceId,
            ),
          )
        : null,
    line: line,
  );
}

/// A few points of [cover], to stretch behind a page: its colors blurred at no
/// cost in any frame. A provider that resizes can't be resized again.
ImageProvider coverColors(ImageProvider cover) => ResizeImage(switch (cover) {
  ExtendedResizeImage(:final imageProvider) ||
  ResizeImage(:final imageProvider) => imageProvider,
  _ => cover,
}, width: 6);

/// Each read returns a new list of the same bytes, which would decode again;
/// told apart by length.
final _customCovers = <(int, int), (int, ImageProvider)>{};

ImageProvider customCoverThumbnail(Manga entry, {bool line = false}) {
  final bytes = entry.customCoverImage!;
  final width = line ? lineCoverDecodeWidth : coverDecodeWidth;
  final key = (entry.id ?? -1, width);
  final cached = _customCovers[key];
  if (cached != null && cached.$1 == bytes.length) return cached.$2;
  final provider = ResizeImage(
    MemoryImage(bytes as Uint8List),
    width: width,
    policy: ResizeImagePolicy.fit,
  );
  _customCovers[key] = (bytes.length, provider);
  return provider;
}

/// Forgets that [image] failed, so that the next look at it asks again.
Future<void> askImageAgain(ImageProvider image) async {
  if (image case ExtendedResizeImage(
    imageProvider: final CustomExtendedNetworkImageProvider network,
  )) {
    network.forgive();
  }
  await image.evict();
}

/// Stands where a cover is missing or failed to load.
class MissingCover extends StatelessWidget {
  const MissingCover({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Symbols.image_rounded,
    color: context.shiori.color.fgMuted,
    size: context.shiori.scaled(24),
  );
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
  Widget errorWidget = const MissingCover(),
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
        return RetryWhenOnline(
          onRetry: () {
            if (state.imageProvider case final ExtendedResizeImage image) {
              unawaited(askImageAgain(image).then((_) => state.reLoadImage()));
            } else {
              state.reLoadImage();
            }
          },
          child: errorWidget,
        );
      }
      return null;
    },
  );
}

/// A cover outside the grid's tiles, asked for again once a network returns,
/// while it is still in sight.
class RetriedCover extends StatefulWidget {
  const RetriedCover(
    this.image, {
    super.key,
    this.width,
    this.height,
    this.excludeFromSemantics = false,
  });

  final ImageProvider image;
  final double? width, height;
  final bool excludeFromSemantics;

  @override
  State<RetriedCover> createState() => _RetriedCoverState();
}

class _RetriedCoverState extends State<RetriedCover> {
  int _again = 0;

  Future<void> _ask() async {
    await askImageAgain(widget.image);
    if (mounted) setState(() => _again++);
  }

  @override
  Widget build(BuildContext context) => Image(
    key: ValueKey(_again),
    image: widget.image,
    width: widget.width,
    height: widget.height,
    fit: BoxFit.cover,
    gaplessPlayback: true,
    excludeFromSemantics: widget.excludeFromSemantics,
    errorBuilder: (_, _, _) => RetryWhenOnline(
      onRetry: _ask,
      child: SizedBox(width: widget.width, height: widget.height),
    ),
  );
}
