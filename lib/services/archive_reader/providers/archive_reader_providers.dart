import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/services/archive_reader/models/models.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/src/rust/api/rar.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as p;
part 'archive_reader_providers.g.dart';

@riverpod
Future<(String, LocalExtensionType, Uint8List, String)> getArchivesDataFromFile(
  Ref ref,
  String path,
) async {
  return _extractArchiveMetadata(path);
}

/// The name begins with "cover": not "recovered_03.jpg" or "discover/01.png".
bool isArchiveCoverName(String path) =>
    p.basename(path).toLowerCase().startsWith('cover');

/// Numbered pages in a person's order: `2.webp` before `10.webp`.
@visibleForTesting
int compareArchiveReaderPaths(String left, String right) {
  final leftLower = left.toLowerCase();
  final rightLower = right.toLowerCase();
  var leftIndex = 0;
  var rightIndex = 0;

  while (leftIndex < leftLower.length && rightIndex < rightLower.length) {
    final leftIsDigit = _isAsciiDigit(leftLower.codeUnitAt(leftIndex));
    final rightIsDigit = _isAsciiDigit(rightLower.codeUnitAt(rightIndex));

    if (leftIsDigit && rightIsDigit) {
      final leftEnd = _digitRunEnd(leftLower, leftIndex);
      final rightEnd = _digitRunEnd(rightLower, rightIndex);
      final leftSignificant = _firstSignificantDigit(
        leftLower,
        leftIndex,
        leftEnd,
      );
      final rightSignificant = _firstSignificantDigit(
        rightLower,
        rightIndex,
        rightEnd,
      );
      final leftLength = leftEnd - leftSignificant;
      final rightLength = rightEnd - rightSignificant;

      if (leftLength != rightLength) return leftLength.compareTo(rightLength);

      final numberComparison = leftLower
          .substring(leftSignificant, leftEnd)
          .compareTo(rightLower.substring(rightSignificant, rightEnd));
      if (numberComparison != 0) return numberComparison;

      final runLengthComparison = (leftEnd - leftIndex).compareTo(
        rightEnd - rightIndex,
      );
      if (runLengthComparison != 0) return runLengthComparison;

      leftIndex = leftEnd;
      rightIndex = rightEnd;
      continue;
    }

    final characterComparison = leftLower
        .codeUnitAt(leftIndex)
        .compareTo(rightLower.codeUnitAt(rightIndex));
    if (characterComparison != 0) return characterComparison;
    leftIndex++;
    rightIndex++;
  }

  final lengthComparison = leftLower.length.compareTo(rightLower.length);
  if (lengthComparison != 0) return lengthComparison;
  return left.compareTo(right);
}

bool _isAsciiDigit(int codeUnit) => codeUnit >= 0x30 && codeUnit <= 0x39;

int _digitRunEnd(String value, int start) {
  var end = start;
  while (end < value.length && _isAsciiDigit(value.codeUnitAt(end))) {
    end++;
  }
  return end;
}

int _firstSignificantDigit(String value, int start, int end) {
  var index = start;
  while (index < end - 1 && value.codeUnitAt(index) == 0x30) {
    index++;
  }
  return index;
}

/// A folder or archive without a picture to read.
class NoImages implements Exception {
  const NoImages(this.path, {required this.inArchive});

  final String path;
  final bool inArchive;

  // Worded where it is shown: an archive is read in an isolate, which has no
  // language.
  @override
  String toString() => localizedMessage(
    (l10n) => inArchive
        ? l10n.no_images_in_archive(path)
        : l10n.no_images_in_folder(path),
  );
}

Future<List<String>> imageFolderPages(String path) async {
  final pages = [
    await for (final entity in Directory(path).list())
      if (entity is File && isLocalImageFile(entity.path)) entity.path,
  ]..sort(compareArchiveReaderPaths);
  if (pages.isEmpty) throw NoImages(path, inArchive: false);
  return pages;
}

final _unpacking = <String, Future<void>>{};

/// The pictures of the archive at [path] in reading order, unpacked to
/// [into], a folder that is only there once it holds them all.
Future<List<String>> unpackArchive(String path, Directory into) async {
  await (_unpacking[into.path] ??= _unpack(path, into).whenComplete(() {
    _unpacking.remove(into.path);
  }));
  return imageFolderPages(into.path);
}

Future<void> _unpack(String path, Directory into) async {
  if (await into.exists()) return;
  final part = Directory('${into.path}.part');
  // An unpacking that was cut short.
  if (await part.exists()) await part.delete(recursive: true);
  await part.create(recursive: true);
  final type = _getArchiveType(path);
  if (type == LocalExtensionType.cbr || type == LocalExtensionType.rar) {
    final archive = await extractRarArchive(archivePath: path);
    for (final (index, page) in archive.images.indexed) {
      await _pageFile(part.path, index, page.image).writeAsBytes(page.image);
    }
  } else {
    await compute(_unpackPages, (path, part.path));
  }
  await part.rename(into.path);
}

void _unpackPages((String, String) job) {
  final (path, into) = job;
  final input = InputFileStream(path);
  try {
    final archive = _decodeArchive(input, _getArchiveType(path));
    for (final (index, page) in _picturesIn(archive, path).indexed) {
      final bytes = page.content;
      _pageFile(into, index, bytes).writeAsBytesSync(bytes);
      // Else a whole volume is held until its last page.
      page.clear();
    }
  } finally {
    input.closeSync();
  }
}

File _pageFile(String directory, int index, Uint8List bytes) =>
    File(p.join(directory, '${padIndex(index)}${detectImageExtension(bytes)}'));

/// The pictures in [archive], read from [path], in reading order.
List<ArchiveFile> _picturesIn(Archive archive, String path) {
  final pictures =
      archive.files
          .where((file) => file.isFile && isLocalImageFile(file.name))
          .toList()
        ..sort((a, b) => compareArchiveReaderPaths(a.name, b.name));
  if (pictures.isEmpty) throw NoImages(path, inArchive: true);
  return pictures;
}

Future<(String, LocalExtensionType, Uint8List, String)> _extractArchiveMetadata(
  String path,
) async {
  try {
    if (await Directory(path).exists()) {
      return await _extractMetadataFromImageFolder(path);
    }

    final extensionType = _getArchiveType(path);
    if (extensionType == LocalExtensionType.cbr ||
        extensionType == LocalExtensionType.rar) {
      final rarMeta = await extractRarMetadata(archivePath: path);
      return (rarMeta.name, extensionType, rarMeta.coverImage, path);
    }

    return await compute(_extractMetadataFromArchiveFile, path);
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Error extracting metadata from $path: $e');
    }
    rethrow;
  }
}

Future<(String, LocalExtensionType, Uint8List, String)>
_extractMetadataFromImageFolder(String path) async {
  final cover = await File((await imageFolderPages(path)).first).readAsBytes();
  return (p.basename(path), LocalExtensionType.folder, cover, path);
}

(String, LocalExtensionType, Uint8List, String) _extractMetadataFromArchiveFile(
  String path,
) {
  final extensionType = _getArchiveType(path);
  final name = p.basenameWithoutExtension(path);

  InputFileStream? inputStream;

  try {
    inputStream = InputFileStream(path);
    final archive = _decodeArchive(inputStream, extensionType);

    final pictures = _picturesIn(archive, path);
    final coverImage = pictures
        .firstWhere(
          (file) => isArchiveCoverName(file.name),
          orElse: () => pictures.first,
        )
        .content;
    return (name, extensionType, coverImage, path);
  } finally {
    inputStream?.closeSync();
  }
}

Archive _decodeArchive(InputFileStream stream, LocalExtensionType type) {
  switch (type) {
    case LocalExtensionType.cbt:
    case LocalExtensionType.tar:
      return TarDecoder().decodeStream(stream);
    case LocalExtensionType.zip:
    case LocalExtensionType.cbz:
    case LocalExtensionType.cbr:
    case LocalExtensionType.rar:
    case LocalExtensionType.folder:
      return ZipDecoder().decodeStream(stream);
  }
}

LocalExtensionType _getArchiveType(String path) {
  final extension = p.extension(path).toLowerCase().replaceFirst('.', '');
  return setTypeExtension(extension);
}

LocalExtensionType setTypeExtension(String extension) {
  return switch (extension.toLowerCase()) {
    'cbt' => LocalExtensionType.cbt,
    'zip' => LocalExtensionType.zip,
    'tar' => LocalExtensionType.tar,
    'cbz' => LocalExtensionType.cbz,
    'cbr' => LocalExtensionType.cbr,
    'rar' => LocalExtensionType.rar,
    _ => LocalExtensionType.cbz,
  };
}
