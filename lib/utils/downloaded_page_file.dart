import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/utils/avif.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:path/path.dart' as p;

/// The order breaks ties between files of one page.
const List<String> knownPageImageExtensions = [
  '.jpg',
  '.png',
  '.webp',
  '.gif',
  '.avif',
];

/// Also for files the app didn't write, which may be spelled '.jpeg'.
const List<String> recognizedImageExtensions = [
  ...knownPageImageExtensions,
  '.jpeg',
];

/// Whether [path]'s extension is a recognized image format. Case-insensitive.
/// For scanning arbitrary files - see [recognizedImageExtensions].
bool isRecognizedImageFile(String path) {
  return recognizedImageExtensions.contains(p.extension(path).toLowerCase());
}

/// '.jpg' where unrecognized, rather than failing the download.
String detectImageExtension(Uint8List bytes) {
  if (isJpegImage(bytes)) return knownPageImageExtensions[0];
  if (isPngImage(bytes)) return knownPageImageExtensions[1];
  if (isWebpImage(bytes)) return knownPageImageExtensions[2];
  if (isGifImage(bytes)) return knownPageImageExtensions[3];
  if (isAvifImage(bytes)) return knownPageImageExtensions[4];
  return knownPageImageExtensions[0];
}

/// The media type of [bytes], by the same sniffing as [detectImageExtension].
String imageMimeType(Uint8List bytes) => switch (detectImageExtension(bytes)) {
  '.png' => 'image/png',
  '.webp' => 'image/webp',
  '.gif' => 'image/gif',
  '.avif' => 'image/avif',
  _ => 'image/jpeg',
};

/// Whether [bytes] start like one of the formats in
/// [knownPageImageExtensions], unlike an error page or a cut-off body.
bool isKnownImage(Uint8List bytes) =>
    isJpegImage(bytes) ||
    isPngImage(bytes) ||
    isWebpImage(bytes) ||
    isGifImage(bytes) ||
    isAvifImage(bytes);

/// Only a known image, through a temporary name so no partial file is left.
Future<bool> writeImageCacheFile(File file, Uint8List bytes) async {
  if (!isKnownImage(bytes)) return false;
  final partial = File('${file.path}.part');
  await partial.writeAsBytes(bytes);
  await partial.rename(file.path);
  return true;
}

/// Whether [file] starts like a known image; a file that does not is deleted.
Future<bool> isValidImageCacheFile(File file) async {
  final reader = await file.open();
  try {
    if (isKnownImage(await reader.read(64))) return true;
  } finally {
    await reader.close();
  }
  try {
    await file.delete();
  } catch (_) {}
  return false;
}

/// Empty or plain text, such as an HTML challenge; unknown binary formats pass.
bool isNotPageImage(Uint8List bytes) {
  if (bytes.isEmpty) return true;
  if (isJpegImage(bytes) ||
      isPngImage(bytes) ||
      isWebpImage(bytes) ||
      isGifImage(bytes) ||
      isAvifImage(bytes)) {
    return false;
  }
  return bytes
      .take(256)
      .every((b) => b == 9 || b == 10 || b == 13 || (b >= 32 && b < 127));
}

/// Whether a JPEG or PNG stops before its own end marker; another format is not
/// judged.
bool isCutPicture(Uint8List bytes) {
  if (isJpegImage(bytes)) {
    // Past the headers by their lengths: a thumbnail there has an end of its own.
    var i = 2;
    while (i + 4 <= bytes.length) {
      if (bytes[i] != 0xFF) return false;
      final marker = bytes[i + 1];
      if (marker == 0xD9) return false;
      if (marker == 0xFF) {
        i++;
        continue;
      }
      final next = i + 2 + (bytes[i + 2] << 8 | bytes[i + 3]);
      // From the first scan on, FF D9 can only be the end.
      if (marker == 0xDA) {
        for (var j = next; j + 1 < bytes.length; j++) {
          if (bytes[j] == 0xFF && bytes[j + 1] == 0xD9) return false;
        }
        return true;
      }
      i = next;
    }
    return true;
  }
  if (isPngImage(bytes)) {
    final data = ByteData.sublistView(bytes);
    var i = 8;
    while (i + 12 <= bytes.length) {
      // "IEND"
      if (data.getUint32(i + 4) == 0x49454E44) return false;
      i += 12 + data.getUint32(i);
    }
    return true;
  }
  return false;
}

String mimeTypeForImageExtension(String extension) {
  return switch (extension.toLowerCase()) {
    '.png' => 'image/png',
    '.webp' => 'image/webp',
    '.gif' => 'image/gif',
    '.avif' => 'image/avif',
    _ => 'image/jpeg',
  };
}

bool isJpegImage(Uint8List bytes) {
  return bytes.length >= 3 &&
      bytes[0] == 0xFF && // JPEG SOI marker start
      bytes[1] == 0xD8 && // JPEG SOI marker
      bytes[2] == 0xFF; // Next marker (JFIF/EXIF/etc.)
}

bool isPngImage(Uint8List bytes) {
  return bytes.length >= 8 &&
      bytes[0] == 0x89 && // PNG signature byte 1
      bytes[1] == 0x50 && // 'P'
      bytes[2] == 0x4E && // 'N'
      bytes[3] == 0x47 && // 'G'
      bytes[4] == 0x0D && // CR
      bytes[5] == 0x0A && // LF
      bytes[6] == 0x1A && // EOF
      bytes[7] == 0x0A; // LF
}

bool isWebpImage(Uint8List bytes) {
  return bytes.length >= 12 &&
      bytes[0] == 0x52 && // 'R'
      bytes[1] == 0x49 && // 'I'
      bytes[2] == 0x46 && // 'F'
      bytes[3] == 0x46 && // 'F'
      bytes[8] == 0x57 && // 'W'
      bytes[9] == 0x45 && // 'E'
      bytes[10] == 0x42 && // 'B'
      bytes[11] == 0x50; // 'P'
}

bool isGifImage(Uint8List bytes) {
  return bytes.length >= 6 &&
      bytes[0] == 0x47 && // 'G'
      bytes[1] == 0x49 && // 'I'
      bytes[2] == 0x46 && // 'F'
      bytes[3] == 0x38 && // '8'
      (bytes[4] == 0x37 || bytes[4] == 0x39) && // '7' or '9'
      bytes[5] == 0x61; // 'a'
}

/// Whether a picture starting with [header] moves: a GIF, or a WebP whose
/// extended header says it is animated.
bool isAnimatedImage(Uint8List header) =>
    isGifImage(header) ||
    header.length > 20 &&
        String.fromCharCodes(header, 0, 4) == 'RIFF' &&
        String.fromCharCodes(header, 8, 16) == 'WEBPVP8X' &&
        header[20] & 0x02 != 0;

/// [isAnimatedImage] of the file at [path], from its first bytes; false where
/// there is none to read.
bool isAnimatedFile(String path) {
  try {
    final file = File(path).openSync();
    try {
      return isAnimatedImage(file.readSync(21));
    } finally {
      file.closeSync();
    }
  } on FileSystemException {
    return false;
  }
}

File? findMangaCoverFile(Directory directory) {
  for (final ext in knownPageImageExtensions) {
    final file = File(p.join(directory.path, 'cover$ext'));
    if (file.existsSync()) return file;
  }
  return null;
}

/// The one folder the reader's page copies go to, so Clear cache can empty it.
Directory pageTempDirectory() =>
    Directory(p.join(Directory.systemTemp.path, 'tabiyomi_page_tmp'));

final _pageTempWrites = <String, Future<File>>{};
var _pageTempCounter = 0;

/// A finished file is reused, and callers asking while it is written share the
/// write.
Future<File> cacheImageBytesToTempFile({
  Directory? directory,
  required String baseName,
  required String extension,
  required FutureOr<Uint8List> Function() bytesProvider,
}) {
  final file = File(
    p.join((directory ?? pageTempDirectory()).path, '$baseName$extension'),
  );
  return _pageTempWrites[file.path] ??= () async {
    try {
      if (!await file.exists()) {
        final bytes = await bytesProvider();
        await file.parent.create(recursive: true);
        final part = File('${file.path}.${_pageTempCounter++}.part');
        await part.writeAsBytes(bytes, flush: true);
        await part.rename(file.path);
      }
      return file;
    } finally {
      _pageTempWrites.remove(file.path);
    }
  }();
}

/// Under any image extension: never build the path with a fixed one.
File? findDownloadedPageFile(Directory directory, int index) {
  final base = padIndex(index);
  for (final ext in knownPageImageExtensions) {
    final file = File(p.join(directory.path, '$base$ext'));
    if (file.existsSync()) return file;
  }
  return null;
}

/// Async variant of [findDownloadedPageFile], for callers already in an
/// async context that would rather not block on sync file-system checks.
Future<File?> findDownloadedPageFileAsync(
  Directory directory,
  int index,
) async {
  final base = padIndex(index);
  for (final ext in knownPageImageExtensions) {
    final file = File(p.join(directory.path, '$base$ext'));
    if (await file.exists()) return file;
  }
  return null;
}
