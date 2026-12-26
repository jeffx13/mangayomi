import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

/// share_plus throws on Linux for files, and for text without a mail client.
/// [useFallback] lets a test take that path.
Future<void> shareOrCopy(
  ShareParams params, {
  String? fallbackName,
  bool? useFallback,
}) async {
  if (!(useFallback ?? Platform.isLinux)) {
    await SharePlus.instance.share(params);
    return;
  }
  Directory? directory;
  try {
    directory = await StorageProvider().getGalleryDirectory();
  } catch (_) {
    // Only needed to write byte-backed files out. Losing it costs those their
    // path, but the point of this function is that sharing stops throwing.
    directory = null;
  }
  final text = await shareFallbackText(
    params,
    directory,
    fallbackName: fallbackName,
  );
  if (text == null || text.isEmpty) return;
  await Clipboard.setData(ClipboardData(text: text));
  botToast(
    localizedMessage((l10n) => l10n.share_unavailable_copied),
    second: 5,
  );
}

/// A file's path, bytes first written into [directory], else the text or link.
@visibleForTesting
Future<String?> shareFallbackText(
  ShareParams params,
  Directory? directory, {
  String? fallbackName,
}) async {
  final paths = <String>[];
  for (final file in params.files ?? const <XFile>[]) {
    // cross_file drops `name:` of XFile.fromData off the web.
    if (file.path.isNotEmpty) {
      paths.add(file.path);
      continue;
    }
    if (directory == null) continue;
    final target = p.join(
      directory.path,
      _fileName(file, fallbackName, paths.length),
    );
    try {
      await file.saveTo(target);
      paths.add(target);
    } catch (_) {
      // Nothing to point the user at, but a failed write is not a reason to
      // take down whatever they were doing.
    }
  }
  if (paths.isNotEmpty) return paths.join('\n');
  return params.text ?? params.uri?.toString();
}

/// A name to save a byte-backed file under, with an extension if its mime type
/// implies one and the name does not already carry it.
String _fileName(XFile file, String? fallbackName, int index) {
  var name = file.name.isNotEmpty
      ? file.name
      : (fallbackName?.trim().isNotEmpty ?? false)
      ? fallbackName!.trim()
      : 'shared${index == 0 ? '' : '_$index'}';
  final slash = RegExp(r'[\\/]');
  name = name.split(slash).last;
  final extension = switch (file.mimeType) {
    'image/png' => '.png',
    'image/jpeg' => '.jpg',
    'image/webp' => '.webp',
    'image/avif' => '.avif',
    'image/gif' => '.gif',
    _ => '',
  };
  if (extension.isNotEmpty && p.extension(name).toLowerCase() != extension) {
    name = '$name$extension';
  }
  return name;
}
