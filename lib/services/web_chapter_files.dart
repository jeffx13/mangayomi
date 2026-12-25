import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' show Response;
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/web_chapter_html.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:path/path.dart' as p;

/// Each picture up to three tries, one once any failed all three, so a chapter
/// of dead links is quick; only [offline] throws, to fetch again later.
Future<Uint8List?> Function(Uri url) pictureFetcher(
  Future<Response> Function(Uri url) get, {
  required Future<bool> Function() offline,
}) {
  var attempts = 3;
  return (url) async {
    try {
      return await withRetry(
        () async {
          final response = await get(url);
          final limited = RateLimitedException.fromResponse(
            response.statusCode,
            response.headers['retry-after'],
          );
          if (limited != null) throw limited;
          if (response.statusCode >= 500) {
            throw HttpException('status ${response.statusCode}', uri: url);
          }
          return response.statusCode < 400 ? response.bodyBytes : null;
        },
        attempts,
        (_, error) => error,
        timeout: const Duration(seconds: 30),
      );
    } catch (_) {
      if (await offline()) rethrow;
      attempts = 1;
      return null;
    }
  };
}

/// The one `.html` of a downloaded chapter: its name depends on which sanitiser
/// wrote it.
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
/// them by file name. A picture [fetch] gives nothing for stays a link.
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
    final bytes = await fetch(url);
    if (bytes == null || !isKnownImage(bytes)) return null;
    final name = 'image_${++count}${detectImageExtension(bytes)}';
    await File(p.join(directory.path, name)).writeAsBytes(bytes);
    return name;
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
