import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as path;
part 'convert_to_cbz.g.dart';

/// Metadata for ComicInfo.xml generation (serializable for isolate).
class ComicInfoData {
  final String? title;
  final String? series;
  final String? number;
  final String? writer;
  final String? penciller;
  final String? summary;
  final String? genre;
  final String? translator;
  final String? publishingStatusStr;
  final int pageCount;

  const ComicInfoData({
    this.title,
    this.series,
    this.number,
    this.writer,
    this.penciller,
    this.summary,
    this.genre,
    this.translator,
    this.publishingStatusStr,
    this.pageCount = 0,
  });
}

@riverpod
Future<List<String>> convertToCBZ(
  Ref ref,
  String chapterDir,
  String mangaDir,
  String chapterName,
  List<String> pageList, {
  ComicInfoData? comicInfo,
}) async {
  return compute(_convertToCBZ, (
    chapterDir,
    mangaDir,
    chapterName,
    pageList,
    comicInfo,
  ));
}

String _buildComicInfoXml(ComicInfoData info, int pageCount) {
  final sb = StringBuffer();
  sb.writeln('<?xml version="1.0" encoding="utf-8"?>');
  sb.writeln(
    '<ComicInfo xmlns:xsd="http://www.w3.org/2001/XMLSchema" '
    'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">',
  );

  void addTag(String tag, String? value) {
    if (value != null && value.isNotEmpty) {
      final escaped = _xmlEscape(value);
      sb.writeln('  <$tag>$escaped</$tag>');
    }
  }

  addTag('Title', info.title);
  addTag('Series', info.series);
  addTag('Number', info.number);
  addTag('Writer', info.writer);
  addTag('Penciller', info.penciller);
  addTag('Summary', info.summary);
  addTag('Genre', info.genre);
  addTag('Translator', info.translator);
  if (pageCount > 0) {
    sb.writeln('  <PageCount>$pageCount</PageCount>');
  }
  addTag('PublishingStatusTachiyomi', info.publishingStatusStr);

  sb.writeln('</ComicInfo>');
  return sb.toString();
}

String _xmlEscape(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

List<String> _convertToCBZ(
  (String, String, String, List<String>, ComicInfoData?) datas,
) {
  final (chapterDir, mangaDir, chapterName, pageList, comicInfo) = datas;
  // pageList's individual path strings are decided before download, always
  // under a placeholder .jpg extension - the real, sniffed extension each
  // page actually got saved under can differ (see download_isolate_pool.dart
  // and downloaded_page_file.dart), so only its *length* (the page count)
  // is trusted here; each page's real file is re-resolved by index.
  final chapterDirectory = Directory(chapterDir);
  final imagesPaths = <String>[];
  for (var index = 0; index < pageList.length; index++) {
    final file = findDownloadedPageFile(chapterDirectory, index);
    if (file != null) imagesPaths.add(file.path);
  }
  imagesPaths.sort();

  if (imagesPaths.isEmpty) return imagesPaths;

  final cbzPath = path.join(mangaDir, "$chapterName.cbz");
  final List<String> missingFiles = [];
  final List<String> includedFiles = [];

  // Moved into place whole: a truncated archive counted as downloaded.
  // Pages are already compressed images, so they are stored as they are and
  // written one at a time instead of held in memory together.
  final part = File('$cbzPath.part');
  final zip = ZipFileEncoder();
  try {
    zip.create(part.path);
    for (var imagePath in imagesPaths) {
      if (!File(imagePath).existsSync()) {
        missingFiles.add(imagePath);
        continue;
      }
      final bytes = File(imagePath).readAsBytesSync();
      zip.addArchiveFile(
        ArchiveFile.noCompress(path.basename(imagePath), bytes.length, bytes),
      );
      includedFiles.add(imagePath);
    }
    if (comicInfo != null) {
      final xml = _buildComicInfoXml(comicInfo, includedFiles.length);
      zip.addArchiveFile(ArchiveFile.bytes('ComicInfo.xml', utf8.encode(xml)));
    }
    zip.closeSync();
    part.renameSync(cbzPath);
  } catch (e) {
    // Windows cannot delete a file that is still open.
    try {
      zip.closeSync();
    } catch (_) {}
    if (part.existsSync()) part.deleteSync();
    if (File(cbzPath).existsSync()) File(cbzPath).deleteSync();
    throw FileSystemException("Failed to create/write CBZ file: $e", cbzPath);
  }
  try {
    Directory(chapterDir).deleteSync(recursive: true);
  } catch (e) {
    throw FileSystemException("Failed to delete chapter directory", chapterDir);
  }
  if (missingFiles.isNotEmpty) {
    final missingListStr = missingFiles.join(", ");
    throw Exception(
      "CBZ created, but the following pages were missing and not included: $missingListStr",
    );
  }

  return includedFiles;
}
