import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/services/web_chapter_html.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:path/path.dart' as p;

const _imageTimeout = Duration(seconds: 30);

/// The text file of a downloaded web chapter in [directory]. Its name depends
/// on which sanitiser wrote it, so the folder's one `.html` is taken.
File? downloadedChapterFile(Directory directory) {
  if (!directory.existsSync()) return null;
  for (final entity in directory.listSync()) {
    if (entity is File && entity.path.toLowerCase().endsWith('.html')) {
      return entity;
    }
  }
  return null;
}

/// Saves the pictures of [html] into [directory] and points the markup at
/// them by file name. A picture [fetch] cannot get stays a link.
Future<String> keepChapterImages(
  String html,
  Directory directory,
  Future<Uint8List?> Function(Uri url) fetch,
) {
  var count = 0;
  return rewriteImageSources(html, (src) async {
    final url = Uri.tryParse(src);
    if (url == null || (url.scheme != 'http' && url.scheme != 'https')) {
      return null;
    }
    try {
      final bytes = await fetch(url).timeout(_imageTimeout);
      if (bytes == null || !isKnownImage(bytes)) return null;
      final name = 'image_${++count}${detectImageExtension(bytes)}';
      await File(p.join(directory.path, name)).writeAsBytes(bytes);
      return name;
    } catch (_) {
      return null;
    }
  });
}

/// A downloaded chapter's html with the pictures kept beside it inlined, so
/// the text stands alone wherever it is shown or sent.
Future<String> inlineChapterImages(String html, Directory directory) {
  return rewriteImageSources(html, (src) async {
    if (Uri.tryParse(src)?.hasScheme ?? true) return null;
    final file = File(p.join(directory.path, p.basename(src)));
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    return 'data:${imageMimeType(bytes)};base64,${base64Encode(bytes)}';
  });
}

/// A downloaded web chapter as one html document: its text decoded, its
/// pictures inlined. Null when the folder has no chapter.
Future<String?> readDownloadedChapter(Directory directory) async {
  final file = downloadedChapterFile(directory);
  if (file == null) return null;
  final html = decodeWebChapterHtml(await file.readAsString());
  return inlineChapterImages(html, directory);
}

/// A downloaded web chapter as a stand-alone html page in [into], named like
/// its download, for sending. Null when the folder has no chapter.
Future<File?> exportDownloadedChapter(
  Directory directory,
  Directory into,
) async {
  final source = downloadedChapterFile(directory);
  final html = await readDownloadedChapter(directory);
  if (source == null || html == null) return null;
  final page =
      '<!DOCTYPE html><html><head><meta charset="utf-8"></head>'
      '<body>$html</body></html>';
  final file = File(p.join(into.path, p.basename(source.path)));
  return file.writeAsString(page);
}
