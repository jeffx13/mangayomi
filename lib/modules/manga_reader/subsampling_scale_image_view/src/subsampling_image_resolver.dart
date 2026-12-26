import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';

String md5HashString(String input) {
  return md5.convert(utf8.encode(input)).toString();
}

// Asynchronous: this runs for each page shown, on the UI thread.
Future<File?> findCachedImageFile(String url, String? cacheFolderName) async {
  try {
    return await CustomExtendedNetworkImageProvider.findCachedFile(
      url,
      cacheFolderName,
    );
  } catch (error, stack) {
    // The page is decoded through its provider instead.
    recordError(
      error,
      stack: stack,
      source: 'page_cache_lookup',
      level: LogLevel.warning,
    );
    return null;
  }
}

/// [bytes] decoded by Flutter, as a 32-bit BMP: the native decoder reads that
/// one everywhere, a PNG only with the system's codecs (Android 11 on).
Future<Uint8List> decodeWithFlutterToBmp(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    try {
      final image = frame.image;
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (rgba == null) throw StateError('Could not read the image\'s pixels');
      return await _bmp(rgba.buffer.asUint8List(), image.width, image.height);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// [rgba] with a BMP's header, its rows from the top. Top level and off the UI
/// isolate, as a tall page has millions of pixels.
Future<Uint8List> _bmp(Uint8List rgba, int width, int height) =>
    Isolate.run(() {
      const header = 54;
      final file = Uint8List(header + rgba.length);
      ByteData.sublistView(file)
        ..setUint16(0, 0x4D42, Endian.little)
        ..setUint32(2, file.length, Endian.little)
        ..setUint32(10, header, Endian.little)
        ..setUint32(14, 40, Endian.little)
        ..setInt32(18, width, Endian.little)
        ..setInt32(22, -height, Endian.little)
        ..setUint16(26, 1, Endian.little)
        ..setUint16(28, 32, Endian.little);
      for (var i = 0; i < rgba.length; i += 4) {
        final to = header + i;
        file[to] = rgba[i + 2];
        file[to + 1] = rgba[i + 1];
        file[to + 2] = rgba[i];
        file[to + 3] = rgba[i + 3];
      }
      return file;
    });

/// A page the native decoder cannot read, as a BMP: it has the system's
/// codecs only, and a Linux build wants the libjpeg it was built against.
Future<String?> convertWithFlutterToBmp(String path) async {
  final source = File(path);
  final stat = await source.stat();
  final key = md5HashString(
    '$path:${stat.size}:${stat.modified.millisecondsSinceEpoch}',
  );
  // Decoding is deferred into bytesProvider so it only runs on a cache miss
  final target = await cacheImageBytesToTempFile(
    baseName: 'ssiv_flutter_$key',
    extension: '.bmp',
    bytesProvider: () async =>
        decodeWithFlutterToBmp(await source.readAsBytes()),
  );
  return target.path;
}

/// The file to load a page from again after it failed: [path] when it is still
/// there, a downloaded one that is not a whole picture being dropped first.
Future<String?> pathForRetry(
  ImageProvider<Object> provider,
  String? path,
) async {
  if (provider is CustomExtendedNetworkImageProvider) {
    await provider.dropBrokenFile();
  }
  return path != null && await File(path).exists() ? path : null;
}

/// The file [provider] reads or has already downloaded, without decoding:
/// `(resolvedPath, networkUrl, cacheFolderName)`.
Future<(String?, String?, String?)> tryResolveFastPathProvider(
  ImageProvider<Object> provider,
) async {
  if (provider is FileImage) return (provider.file.path, null, null);
  if (provider is! CustomExtendedNetworkImageProvider) {
    return (null, null, null);
  }
  final url = provider.url;
  final folder = provider.imageCacheFolderName;
  final cached = await findCachedImageFile(url, folder);
  return (cached?.path, url, folder);
}

/// Encodes a decoded [ui.Image] to a temporary PNG file on disk.
Future<File> encodeLoadedUiImageToTempFile(
  ui.Image loadedImage,
  int cacheKey,
) async {
  return cacheImageBytesToTempFile(
    baseName: 'ssiv_cache_$cacheKey',
    extension: '.png',
    bytesProvider: () async {
      final byteData = await loadedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        throw Exception('Failed to convert image to PNG bytes');
      }
      return byteData.buffer.asUint8List();
    },
  );
}

/// Loads a picture through its provider to a file the native decoder reads.
class PageFileLoad {
  ImageStream? _stream;
  ImageStreamListener? _listener;

  /// Stops listening; a load under way then never completes.
  void cancel() {
    final stream = _stream, listener = _listener;
    if (stream == null || listener == null) return;
    stream.removeListener(listener);
    _stream = null;
    _listener = null;
  }

  /// The file of [provider]'s picture: the one it was downloaded to, at [url]
  /// in [folder], else one written for it. Null when no longer [wanted].
  Future<String?> load(
    ImageProvider<Object> provider, {
    required String? url,
    required String? folder,
    required ValueChanged<ImageChunkEvent> onChunk,
    required bool Function() wanted,
  }) async {
    final completer = Completer<ui.Image>();
    final stream = provider.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (info, _) {
        if (completer.isCompleted) return info.dispose();
        completer.complete(info.image);
      },
      onError: (error, stack) {
        if (!completer.isCompleted) {
          completer.completeError(error, stack ?? StackTrace.empty);
        }
      },
      onChunk: onChunk,
    );
    _stream = stream;
    _listener = listener;
    stream.addListener(listener);

    final image = await completer.future;
    cancel();
    try {
      if (!wanted()) return null;
      // Loading a network image has written it to disk, as a rule.
      final cached = url == null
          ? null
          : await findCachedImageFile(url, folder);
      final file =
          cached ??
          await encodeLoadedUiImageToTempFile(image, provider.hashCode.abs());
      return file.path;
    } finally {
      image.dispose();
    }
  }
}
