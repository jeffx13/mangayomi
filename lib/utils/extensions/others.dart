import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/headers.dart';

extension FileFormatter on num {
  /// This many bytes as iOS and macOS write a size: 1000-based kB, MB, GB,
  /// the unit never on another line.
  String formattedFileSize() {
    const units = ['B', 'kB', 'MB', 'GB', 'TB'];
    if (this <= 0) return '0\u00A0B';
    final group = (log(this) / log(1000)).floor().clamp(0, units.length - 1);
    return '${NumberFormat('#,##0.#').format(this / pow(1000, group))}\u00A0${units[group]}';
  }
}

extension ImageProviderExtension on ImageProvider {
  Future<Uint8List?> getBytes(
    BuildContext context, {
    ImageByteFormat format = ImageByteFormat.png,
  }) async {
    final imageStream = resolve(createLocalImageConfiguration(context));
    final Completer<Uint8List?> completer = Completer<Uint8List?>();
    final ImageStreamListener listener = ImageStreamListener(
      (imageInfo, synchronousCall) async {
        final bytes = await imageInfo.image.toByteData(format: format);
        imageInfo.dispose();
        if (!completer.isCompleted) {
          completer.complete(bytes?.buffer.asUint8List());
        }
      },
      onError: (error, stack) {
        if (!completer.isCompleted) completer.complete(null);
      },
    );
    imageStream.addListener(listener);
    try {
      return await completer.future;
    } finally {
      imageStream.removeListener(listener);
    }
  }
}

extension UChapDataPreloadExtensions on UChapDataPreload {
  Future<String?> get getLocalFilePath async {
    if (isTransitionPage) return null;
    if (resolvedFilePath != null) return resolvedFilePath;
    if (localImagePath != null) return localImagePath;
    if (pageUrl != null) {
      final cachedImage = await _getCachedImageFile(pageUrl!.url);
      if (cachedImage != null) {
        return cachedImage.path;
      }
    }
    return null;
  }

  Future<Uint8List?> get getImageBytes async {
    Uint8List? imageBytes;
    if (localImagePath != null) {
      imageBytes = await File(localImagePath!).readAsBytes();
    } else {
      final cachedImage = pageUrl == null
          ? null
          : await _getCachedImageFile(pageUrl!.url);
      imageBytes = await cachedImage?.readAsBytes();
    }
    return imageBytes;
  }

  ImageProvider<Object> getImageProvider(
    WidgetRef ref,
    bool showCloudFlareError,
  ) {
    final data = this;

    if (data.isTransitionPage) {
      return const AssetImage(transparentAsset) as ImageProvider<Object>;
    }

    final isLocale = data.isLocale!;
    return isLocale
        ? FileImage(File(data.localImagePath!))
        : CustomExtendedNetworkImageProvider(
            data.pageUrl!.url.trim(),
            cache: true,
            cacheMaxAge: const Duration(days: 7),
            stallLimit: const Duration(seconds: 30),
            showCloudFlareError: showCloudFlareError,
            isPage: true,
            imageCacheFolderName: "cacheimagemanga",
            headers: {
              ...data.pageUrl!.headers ?? {},
              if (ref.context.mounted)
                ...ref.watch(
                  headersProvider(
                    source: data.chapter!.manga.value!.source!,
                    lang: data.chapter!.manga.value!.lang!,
                    sourceId: data.chapter!.manga.value!.sourceId,
                  ),
                ),
            },
          ) as ImageProvider<Object>;
  }
}

Future<File?> _getCachedImageFile(String url) async {
  try {
    return await CustomExtendedNetworkImageProvider.findCachedFile(
      url,
      'cacheimagemanga',
    );
  } catch (error, stack) {
    // The page is fetched through its provider instead.
    recordError(
      error,
      stack: stack,
      source: 'page_cache_lookup',
      level: LogLevel.warning,
    );
    return null;
  }
}

/// get md5 from key
String keyToMd5(String key) => md5.convert(utf8.encode(key)).toString();
