import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/services/archive_reader/models/models.dart';
import 'package:mangayomi/src/rust/api/rar.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as p;
part 'archive_reader_providers.g.dart';

// Constants for supported file types
const List<String> _kArchiveExtensions = [
  '.cbz',
  '.zip',
  '.cbt',
  '.tar',
  '.cbr',
  '.rar',
];

@riverpod
Future<List<(String, LocalExtensionType, Uint8List, String)>>
getArchivesDataFromDirectory(Ref ref, String path) async {
  return _extractArchiveMetadataFromDirectory(path);
}

@riverpod
Future<(String, LocalExtensionType, Uint8List, String)> getArchivesDataFromFile(
  Ref ref,
  String path,
) async {
  return _extractArchiveMetadata(path);
}

/// Extract only metadata (cover) from all archives in a directory (recursive)
Future<List<(String, LocalExtensionType, Uint8List, String)>>
_extractArchiveMetadataFromDirectory(String directoryPath) async {
  final metadata = <(String, LocalExtensionType, Uint8List, String)>[];

  try {
    final dir = Directory(directoryPath);
    if (!await dir.exists()) {
      return metadata;
    }

    await _scanDirectoryRecursive(
      dir,
      onArchiveFound: (path) async {
        try {
          final data = await _extractArchiveMetadata(path);
          metadata.add(data);
        } catch (error, stack) {
          // The other archives of the folder are still listed.
          recordError(
            error,
            stack: stack,
            source: 'archive_reader',
            detail: path,
          );
        }
      },
    );
  } catch (error, stack) {
    recordError(
      error,
      stack: stack,
      source: 'archive_reader',
      detail: directoryPath,
    );
  }

  return metadata;
}

/// Recursively scan directory for archive files
Future<void> _scanDirectoryRecursive(
  Directory dir, {
  required Future<void> Function(String path) onArchiveFound,
}) async {
  try {
    await for (final entity in dir.list()) {
      if (entity is Directory) {
        // Recursive scan
        await _scanDirectoryRecursive(entity, onArchiveFound: onArchiveFound);
      } else if (entity is File) {
        if (_isArchiveFile(entity.path)) {
          await onArchiveFound(entity.path);
        }
      }
    }
  } catch (error, stack) {
    recordError(
      error,
      stack: stack,
      source: 'archive_reader',
      detail: dir.path,
    );
  }
}

/// Whether an archive entry is the cover: its file name starts with
/// "cover", so "recovered_03.jpg" and "discover/01.png" are not.
bool isArchiveCoverName(String path) =>
    p.basename(path).toLowerCase().startsWith('cover');

/// Check if a file is an image based on extension
bool _isImageFile(String path) {
  if (_isHiddenSystemFile(path)) return false;
  return isRecognizedImageFile(path);
}

/// Compares archive paths in the order a person expects numbered pages to
/// appear. This keeps unpadded names such as `2.webp` before `10.webp`.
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

/// Check if a file is a supported archive based on extension
bool _isArchiveFile(String path) {
  if (_isHiddenSystemFile(path)) return false;
  final extension = p.extension(path).toLowerCase();
  return _kArchiveExtensions.any((ext) => extension.endsWith(ext));
}

bool _isHiddenSystemFile(String path) {
  final name = path.replaceAll('\\', '/').split('/').last;
  return name.startsWith('.');
}

/// The pictures of the folder at [path], in reading order.
Future<List<String>> imageFolderPages(String path) async {
  final pages = [
    await for (final entity in Directory(path).list())
      if (entity is File && _isImageFile(entity.path)) entity.path,
  ]..sort(compareArchiveReaderPaths);
  if (pages.isEmpty) throw Exception('No images found in folder: $path');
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
          .where((file) => file.isFile && _isImageFile(file.name))
          .toList()
        ..sort((a, b) => compareArchiveReaderPaths(a.name, b.name));
  if (pictures.isEmpty) throw Exception('No images found in archive: $path');
  return pictures;
}

/// Extract only metadata (name, type, cover) from archive
Future<(String, LocalExtensionType, Uint8List, String)> _extractArchiveMetadata(
  String path,
) async {
  try {
    // Handle directory of images
    if (await Directory(path).exists()) {
      return await _extractMetadataFromImageFolder(path);
    }

    final extensionType = _getArchiveType(path);
    if (extensionType == LocalExtensionType.cbr ||
        extensionType == LocalExtensionType.rar) {
      final rarMeta = await extractRarMetadata(archivePath: path);
      return (rarMeta.name, extensionType, rarMeta.coverImage, path);
    }

    // Handle archive file
    return await compute(_extractMetadataFromArchiveFile, path);
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Error extracting metadata from $path: $e');
    }
    rethrow;
  }
}

/// Extract metadata from image folder
Future<(String, LocalExtensionType, Uint8List, String)>
_extractMetadataFromImageFolder(String path) async {
  final cover = await File((await imageFolderPages(path)).first).readAsBytes();
  return (p.basename(path), LocalExtensionType.folder, cover, path);
}

/// Extract metadata from archive file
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

/// Decode archive based on type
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

/// Get archive type from file extension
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
