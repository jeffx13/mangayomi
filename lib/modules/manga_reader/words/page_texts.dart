import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/ffi_image_decoder.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_image_resolver.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';
import 'package:mangayomi/services/picture_text/picture_reader.dart';

/// Who reads the pictures; a test puts its own in place.
final readPictureProvider = Provider((ref) => readPicture);

typedef ReadPicture = Future<PictureReading> Function(
  Uint8List picture, {
  required PictureReader by,
  required String language,
  ui.Offset? at,
});

/// A page as its view shows it: the file, whether its borders are cropped, and
/// the part of what is left that this entry shows, the whole where null.
typedef PagePicture = ({String path, bool crop, ui.Rect? region});

/// What was read of the pages, kept while the reader is open. Every box is in
/// the pixels of the picture as shown, borders cropped.
class PageTexts {
  PageTexts(this._read);

  final ReadPicture _read;
  final _kept = <String, Future<List<PictureBubble>>>{};

  String _whole(PagePicture page) =>
      '${page.path}|${page.crop}|${page.region}|';

  /// The bubbles of [page]: with [at], a pixel of it, only those of the stretch
  /// around it where the page is a long strip.
  Future<List<PictureBubble>> bubbles(
    PagePicture page, {
    required PictureReader by,
    required String language,
    ui.Offset? at,
  }) async {
    final whole = _whole(page);
    final direct = !page.crop && page.region == null;
    final region =
        page.region ??
        (at == null && direct
            ? null
            : ui.Offset.zero & await pictureSize(page.path, crop: page.crop));
    var part = region;
    ui.Offset? near;
    if (at != null && region != null) {
      near = ui.Offset(
        (at.dx - region.left) / region.width,
        (at.dy - region.top) / region.height,
      );
      part = partsOf(region.size, at: near).single.shift(region.topLeft);
    }
    final all = '$whole$by';
    if (_kept[all] case final read?) return read;
    final key = at == null ? all : '$all|$part';
    return _kept[key] ??=
        () async {
          if (direct) {
            final read = await _read(
              await File(page.path).readAsBytes(),
              by: by,
              language: language,
              at: near,
            );
            return read.bubbles;
          }
          final stretch = part!;
          final read = await _read(
            await cutPicture(page.path, stretch, crop: page.crop),
            by: by,
            language: language,
            at: null,
          );
          return [
            for (final bubble in read.bubbles) bubble.shifted(stretch.topLeft),
          ];
        }().onError((Object e, StackTrace stack) {
          _kept.remove(key);
          Error.throwWithStackTrace(e, stack);
        });
  }

  /// What has been read of [page] by [by], whichever stretches.
  Future<List<PictureBubble>> known(PagePicture page, PictureReader by) async {
    final start = '${_whole(page)}$by';
    return [
      for (final read in [..._kept.entries])
        // A stretch that fails has been said by whoever asked for it.
        if (read.key.startsWith(start))
          ...await read.value.onError((_, _) => <PictureBubble>[]),
    ];
  }

  /// Forgets what was read of the file at [path].
  void forget(String path) =>
      _kept.removeWhere((key, _) => key.startsWith('$path|'));
}

/// The size of the picture at [path], without its borders where [crop].
Future<ui.Size> pictureSize(String path, {required bool crop}) async {
  if (crop) {
    final size = await ffiImageDecoder.getImageDimensionsAsync(
      path,
      cropBorders: true,
    );
    if (size == null) throw StateError('The picture was not measured');
    return ui.Size(size[0].toDouble(), size[1].toDouble());
  }
  final buffer = await ui.ImmutableBuffer.fromFilePath(path);
  final header = await ui.ImageDescriptor.encoded(buffer);
  final size = ui.Size(header.width.toDouble(), header.height.toDouble());
  header.dispose();
  buffer.dispose();
  return size;
}

/// [region] of the picture at [path] as a PNG, cut as the page shows it.
Future<Uint8List> cutPicture(
  String path,
  ui.Rect region, {
  required bool crop,
}) async {
  Future<DecodeResult> decode(String file) => ffiImageDecoder.decodeRegionAsync(
    DecodeParams(
      filePath: file,
      left: region.left.round(),
      top: region.top.round(),
      right: region.right.round(),
      bottom: region.bottom.round(),
      sampleSize: 1,
      cropBorders: crop,
    ),
  );
  var result = await decode(path);
  if (result.pointerAddress == null) {
    // What the platform's decoder cannot read, as the page views do.
    final converted = await convertWithFlutterToBmp(path);
    if (converted != null) result = await decode(converted);
  }
  final address = result.pointerAddress;
  if (address == null) throw StateError(result.error ?? 'Not decoded');
  final image = await imageFromNativePixels(
    address,
    region.width.round(),
    region.height.round(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

/// The pixels of [page]'s part of the picture, no wider than [maxWidth]; where
/// that part starts and how large it is in the picture.
Future<({Uint8List rgba, int width, int height, ui.Offset at, ui.Size size})>
picturePixels(PagePicture page, {int? maxWidth}) async {
  final region = page.region;
  final bytes = !page.crop && region == null
      ? await File(page.path).readAsBytes()
      : await cutPicture(
          page.path,
          region ??
              (ui.Offset.zero & await pictureSize(page.path, crop: page.crop)),
          crop: page.crop,
        );
  var size = ui.Size.zero;
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(bytes),
    getTargetSize: (width, height) {
      size = ui.Size(width.toDouble(), height.toDouble());
      return ui.TargetImageSize(
        width: maxWidth != null && width > maxWidth ? maxWidth : null,
      );
    },
  );
  final image = (await codec.getNextFrame()).image;
  final rgba = await image.toByteData();
  final pixels = (
    rgba: rgba!.buffer.asUint8List(),
    width: image.width,
    height: image.height,
    at: region?.topLeft ?? ui.Offset.zero,
    size: size,
  );
  image.dispose();
  codec.dispose();
  return pixels;
}
