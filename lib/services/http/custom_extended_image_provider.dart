// ignore_for_file: non_nullable_equals_parameter, depend_on_referenced_packages, implementation_imports
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui show Codec;

import 'package:extended_image_library/src/extended_image_provider.dart';
import 'package:extended_image_library/src/platform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http_client_helper/http_client_helper.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/http/image_cache_eviction.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/http/image_download.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:path/path.dart';
import 'package:extended_image_library/src/network/extended_network_image_provider.dart'
    as image_provider;

// Encoded bytes are not kept in memory: disk and decoded caches cover reloads.

class CustomExtendedNetworkImageProvider
    extends ImageProvider<image_provider.ExtendedNetworkImageProvider>
    with ExtendedImageProvider<image_provider.ExtendedNetworkImageProvider>
    implements image_provider.ExtendedNetworkImageProvider {
  /// Deduplication map for in-flight image downloads to prevent multiple concurrent HTTP GET requests for the same URL
  static final Map<String, Future<Uint8List?>> _inFlightRequests = {};

  /// When a failed bounded image may be tried again: every rebuild would otherwise
  /// start another round against a dead host.
  static final Map<String, DateTime> _failedUntil = {};
  static const Duration _failureMemo = Duration(minutes: 2);

  /// Without a loopback proxy's port, so its images are cached across restarts.
  static String normalizeCacheUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri != null &&
        (uri.host == '127.0.0.1' ||
            uri.host == 'localhost' ||
            uri.host == '::1') &&
        uri.path.startsWith('/image/')) {
      return 'http://127.0.0.1${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}';
    }
    return rawUrl;
  }

  /// The cached file of [url] under this provider's name for it, or null.
  static Future<File?> findCachedFile(
    String url,
    String? imageCacheFolderName,
  ) async {
    final directory = await StorageProvider().getCacheDirectory(
      imageCacheFolderName,
    );
    final file = File(
      join(directory.path, keyToMd5(normalizeCacheUrl(url.trim()))),
    );
    return await file.exists() && await isValidImageCacheFile(file)
        ? file
        : null;
  }

  /// Decode Base64 or URL-encoded data URI (e.g. data:image/gif;base64,...)
  static Uint8List? tryDecodeDataUri(String url) {
    if (!url.startsWith('data:')) return null;
    try {
      final commaIndex = url.indexOf(',');
      if (commaIndex != -1) {
        final headerPart = url.substring(0, commaIndex);
        final dataPart = url.substring(commaIndex + 1);
        if (headerPart.contains(';base64')) {
          return base64Decode(dataPart.replaceAll(RegExp(r'\s+'), ''));
        } else {
          return Uint8List.fromList(utf8.encode(Uri.decodeComponent(dataPart)));
        }
      }
    } catch (_) {}
    return null;
  }

  CustomExtendedNetworkImageProvider(
    this.url, {
    this.scale = 1.0,
    this.headers,
    this.cache = true,
    this.retries = 3,
    this.timeLimit,
    this.stallLimit,
    this.timeRetry = const Duration(milliseconds: 100),
    this.cacheKey,
    this.printError = true,
    this.cacheRawData = false,
    this.cancelToken,
    this.imageCacheName,
    this.imageCacheFolderName,
    this.cacheMaxAge = const Duration(days: 30),
    this.showCloudFlareError = false,
    this.isPage = false,
  });

  /// A reader's page: asked again after what may pass, and failing with a
  /// [PageLoadError] that says why.
  final bool isPage;

  /// The name of [ImageCache], you can define custom [ImageCache] to store this provider.
  @override
  final String? imageCacheName;

  @override
  final bool cacheRawData;

  /// How long one attempt may wait for the server's answer; unbounded when
  /// null.
  @override
  final Duration? timeLimit;

  /// As [timeLimit], and also between chunks, but no failure is remembered.
  /// [timeLimit] takes its place when both are set.
  final Duration? stallLimit;

  /// The time to retry to request
  @override
  final int retries;

  /// The time duration to retry to request
  @override
  final Duration timeRetry;

  /// Whether cache image to local
  @override
  final bool cache;

  /// The URL from which the image will be fetched.
  @override
  final String url;

  /// The scale to place in the [ImageInfo] object of the image.
  @override
  final double scale;

  /// The HTTP headers that will be used with [HttpClient.get] to fetch image from network.
  @override
  final Map<String, String>? headers;

  /// The token to cancel network request
  @override
  final CancellationToken? cancelToken;

  /// Custom cache key
  @override
  final String? cacheKey;

  /// print error
  @override
  final bool printError;

  /// The max duration to cache image.
  /// After this time the cache is expired and the image is reloaded.
  @override
  final Duration? cacheMaxAge;

  final bool showCloudFlareError;

  final String? imageCacheFolderName;

  @override
  ImageStreamCompleter loadImage(
    image_provider.ExtendedNetworkImageProvider key,
    ImageDecoderCallback decode,
  ) {
    // [_loadAsync] closes the controller.
    final StreamController<ImageChunkEvent> chunkEvents =
        StreamController<ImageChunkEvent>();

    return MultiFrameImageStreamCompleter(
      codec:
          _loadAsync(
            key as CustomExtendedNetworkImageProvider,
            chunkEvents,
            decode,
          ).catchError((Object error, StackTrace stack) {
            // Left in the image cache, a failure answers every later look at
            // the image, with nothing asked again.
            scheduleMicrotask(() => key.imageCache.evict(key));
            Error.throwWithStackTrace(error, stack);
          }),
      scale: key.scale,
      chunkEvents: chunkEvents.stream,
      debugLabel: key.url,
      informationCollector: () {
        return <DiagnosticsNode>[
          DiagnosticsProperty<ImageProvider>('Image provider', this),
          DiagnosticsProperty<image_provider.ExtendedNetworkImageProvider>(
            'Image key',
            key,
          ),
        ];
      },
    );
  }

  @override
  Future<CustomExtendedNetworkImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) {
    return SynchronousFuture<CustomExtendedNetworkImageProvider>(this);
  }

  /// Deletes the downloaded file unless it is a whole picture, so that only a
  /// broken one is fetched again.
  Future<void> dropBrokenFile() async {
    final file = await findCachedFile(url, imageCacheFolderName);
    if (file == null) return;
    try {
      final codec = await instantiateImageCodec(
        await file.readAsBytes(),
        PaintingBinding.instance.instantiateImageCodecWithSize,
      );
      (await codec.getNextFrame()).image.dispose();
      codec.dispose();
    } catch (_) {
      await _dropCacheFile(cacheKey ?? keyToMd5(normalizeCacheUrl(url)));
    }
  }

  /// Forgets a failure, so that the picture is asked for before its time.
  void forgive() =>
      _failedUntil.remove(cacheKey ?? keyToMd5(normalizeCacheUrl(url)));

  /// Throws out the downloaded file and the memory of a failure, so that the
  /// picture is fetched anew.
  Future<void> forget() async {
    final key = cacheKey ?? keyToMd5(normalizeCacheUrl(url));
    _failedUntil.remove(key);
    await _dropCacheFile(key);
    await evict();
  }

  Future<ui.Codec> _loadAsync(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent> chunkEvents,
    ImageDecoderCallback decode,
  ) async {
    assert(key == this);
    if (key.url.startsWith('data:')) {
      final dataUriBytes = tryDecodeDataUri(key.url);
      if (dataUriBytes != null) {
        try {
          return await instantiateImageCodec(dataUriBytes, decode);
        } catch (e) {
          return Future<ui.Codec>.error(
            StateError('Failed to load data URI $url: $e'),
          );
        }
      }
    }

    final String md5Key = cacheKey ?? keyToMd5(normalizeCacheUrl(key.url));
    final failedUntil = _failedUntil[md5Key];
    if (failedUntil != null) {
      if (DateTime.now().isBefore(failedUntil)) {
        return Future<ui.Codec>.error(
          StateError('Failed to load $url recently; not retried yet.'),
        );
      }
      _failedUntil.remove(md5Key);
    }
    ui.Codec? result;
    // For the final error to say why, not only that it failed.
    Object? lastError;
    if (cache) {
      try {
        final Uint8List? data = await _loadCache(key, chunkEvents, md5Key);
        if (data != null) {
          result = await instantiateImageCodec(data, decode);
        }
      } catch (e) {
        lastError = e;
        // A cached file that does not decode would fail the same way on
        // every open, and reading it keeps it fresh.
        if (e is! PageLoadError) await _dropCacheFile(md5Key);
        if (kDebugMode) {
          print(e);
        }
      }
    }

    // A download that failed is not asked again: a dead host would take twice as long.
    if (result == null &&
        (!cache || lastError != null && lastError is! PageLoadError)) {
      try {
        final Uint8List? data = await _loadNetworkWithDeduplication(
          key,
          chunkEvents,
          md5Key,
        );
        if (data != null) {
          result = await instantiateImageCodec(data, decode);
          if (cache) await _storeCacheFile(md5Key, data);
        }
      } catch (e) {
        lastError = e;
        if (kDebugMode) {
          print(e);
        }
      }
    }

    //Failed to load
    if (result == null) {
      if (timeLimit != null) {
        _failedUntil[md5Key] = DateTime.now().add(_failureMemo);
      }
      //result = await ui.instantiateImageCodec(kTransparentImage);
      if (lastError case final PageLoadError error) {
        if (error.check case final check? when !isPage && hasWebView) {
          siteChecks.metByPicture(check, () => _failedUntil.remove(md5Key));
        }
        return Future<ui.Codec>.error(error);
      }
      return Future<ui.Codec>.error(
        StateError(
          'Failed to load $url.${lastError != null ? ' Cause: $lastError' : ''}',
        ),
      );
    }

    return result;
  }

  Future<void> _dropCacheFile(String md5Key) async {
    try {
      final directory = await StorageProvider().createCacheDirectory(
        imageCacheFolderName,
      );
      await File(join(directory.path, md5Key)).delete();
    } catch (_) {}
  }

  Future<void> _storeCacheFile(String md5Key, Uint8List data) async {
    try {
      final directory = await StorageProvider().createCacheDirectory(
        imageCacheFolderName,
      );
      await writeImageCacheFile(File(join(directory.path, md5Key)), data);
    } catch (_) {}
  }

  /// Helper to deduplicate in-flight network downloads for non-cached or fallback requests
  Future<Uint8List?> _loadNetworkWithDeduplication(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent>? chunkEvents,
    String md5Key,
  ) async {
    final existingRequest = _inFlightRequests[md5Key];
    if (existingRequest != null) {
      return await existingRequest;
    }

    final future = _loadNetwork(key, chunkEvents);
    _inFlightRequests[md5Key] = future;
    try {
      return await future;
    } finally {
      _inFlightRequests.remove(md5Key);
    }
  }

  /// Get the image from cache folder with in-flight deduplication.
  Future<Uint8List?> _loadCache(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent>? chunkEvents,
    String md5Key,
  ) async {
    final Directory cacheImagesDirectory = await StorageProvider()
        .createCacheDirectory(imageCacheFolderName);
    Uint8List? data;
    final File cacheFile = File(join(cacheImagesDirectory.path, md5Key));

    // exist, try to find cache image file
    if (await cacheFile.exists()) {
      if (key.cacheMaxAge != null) {
        final DateTime now = DateTime.now();
        final DateTime lastModified = await cacheFile.lastModified();
        if (now.difference(lastModified) > key.cacheMaxAge!) {
          try {
            await cacheFile.delete();
          } catch (_) {}
        } else {
          data = await cacheFile.readAsBytes();
          // Update last modified timestamp asynchronously for LRU tracking
          unawaited(cacheFile.setLastModified(now).catchError((_) {}));
        }
      } else {
        data = await cacheFile.readAsBytes();
        unawaited(cacheFile.setLastModified(DateTime.now()).catchError((_) {}));
      }
      if (data != null && data.isEmpty) {
        data = null;
        try {
          await cacheFile.delete();
        } catch (_) {}
      }
    }

    // load from network with in-flight request coalescing
    if (data == null) {
      final existingRequest = _inFlightRequests[md5Key];
      if (existingRequest != null) {
        return await existingRequest;
      }

      final future = _loadNetwork(key, chunkEvents);
      _inFlightRequests[md5Key] = future;

      try {
        data = await future;
        if (data != null) {
          try {
            // cache image file
            await writeImageCacheFile(cacheFile, data);
            // Evict old cache in background if needed (throttled)
            ImageCacheEviction.evictOldestIfNeededThrottled(
              cacheImagesDirectory,
            );
          } catch (_) {}
        }
      } finally {
        _inFlightRequests.remove(md5Key);
      }
    }

    return data;
  }

  /// The picture's bytes, from the network unless its address holds them.
  Future<Uint8List?> _loadNetwork(
    CustomExtendedNetworkImageProvider key,
    StreamController<ImageChunkEvent>? chunkEvents,
  ) async {
    if (key.url.startsWith('data:')) return tryDecodeDataUri(key.url);
    return ImageDownload(
      url: key.url,
      isPage: isPage,
      headers: headers,
      retries: retries,
      timeRetry: timeRetry,
      timeLimit: timeLimit,
      stallLimit: stallLimit,
      cancelToken: cancelToken,
      showCloudFlareError: showCloudFlareError,
    ).run(chunkEvents);
  }

  @override
  bool operator ==(dynamic other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is CustomExtendedNetworkImageProvider &&
        url == other.url &&
        scale == other.scale &&
        cacheRawData == other.cacheRawData &&
        timeLimit == other.timeLimit &&
        stallLimit == other.stallLimit &&
        cancelToken == other.cancelToken &&
        timeRetry == other.timeRetry &&
        cache == other.cache &&
        cacheKey == other.cacheKey &&
        isPage == other.isPage &&
        //headers == other.headers &&
        retries == other.retries &&
        imageCacheName == other.imageCacheName &&
        cacheMaxAge == other.cacheMaxAge;
  }

  @override
  int get hashCode => Object.hash(
    url,
    scale,
    cacheRawData,
    timeLimit,
    stallLimit,
    cancelToken,
    timeRetry,
    cache,
    cacheKey,
    isPage,
    //headers,
    retries,
    imageCacheName,
    cacheMaxAge,
  );

  @override
  String toString() => '$runtimeType("$url", scale: $scale)';

  @override
  /// Get network image data from cached
  Future<Uint8List?> getNetworkImageData({
    StreamController<ImageChunkEvent>? chunkEvents,
  }) async {
    if (url.startsWith('data:')) {
      return tryDecodeDataUri(url);
    }

    final String uId = cacheKey ?? keyToMd5(normalizeCacheUrl(url));

    if (cache) {
      return await _loadCache(this, chunkEvents, uId);
    }

    return await _loadNetworkWithDeduplication(this, chunkEvents, uId);
  }

  @override
  WebHtmlElementStrategy get webHtmlElementStrategy =>
      WebHtmlElementStrategy.fallback;
}
