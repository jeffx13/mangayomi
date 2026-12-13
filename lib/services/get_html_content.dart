import 'dart:io';

import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:html/parser.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/epub_images.dart';
import 'package:mangayomi/services/web_chapter_html.dart';
import 'package:mangayomi/services/local_books/book_chapters.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
part 'get_html_content.g.dart';

@riverpod
Future<(String, EpubNovel?)> getHtmlContent(
  Ref ref, {
  required Chapter chapter,
}) async {
  final keepAlive = ref.keepAlive();
  (String, EpubNovel?)? result;
  try {
    if (!chapter.manga.isLoaded) {
      chapter.manga.loadSync();
    }
    if (chapter.archivePath != null && chapter.archivePath!.isNotEmpty) {
      final archivePath = await resolveLocalArchivePath(chapter.archivePath!);
      final onDevice = await bringLocalFile(archivePath);
      try {
        if (!onDevice) throw StateError('not on the device: $archivePath');
        EpubNovel book;
        String htmlContent = "";
        if (chapter.url != null && chapter.url!.isNotEmpty) {
          // The sections that make up this chapter (a book may split one over
          // several files), read one by one with only the images they use:
          // the whole book is never parsed.
          final structure = await readEpubStructureInIsolate(archivePath);
          final sections = chapterSections(
            [for (final s in structure.spine) s.id],
            chapter.url!,
            {for (final c in chapter.manga.value!.chapters) c.url ?? ''},
          );
          htmlContent = [
            for (final section in sections)
              await getChapterContent(
                epubPath: archivePath,
                chapterPath: section,
              ),
          ].join('\n');
          final meta = await parseEpubFromPath(
            epubPath: archivePath,
            fullData: false,
          );
          book = EpubNovel(
            name: meta.name,
            cover: meta.cover,
            summary: meta.summary,
            author: meta.author,
            artist: meta.artist,
            chapters: const [],
            images: epubImagesUsedBy(archivePath, htmlContent),
            stylesheets: const [],
          );
        } else {
          // Legacy: no chapter url, concatenate all (old single-chapter imports)
          book = await parseEpubFromPath(epubPath: archivePath, fullData: true);
          for (var subChapter in book.chapters) {
            htmlContent += "\n<hr/>\n${subChapter.content}";
          }
        }
        result = (_buildHtml(htmlContent), book);
      } catch (e, st) {
        // Swallowed, so the reader shows the not-found placeholder below with
        // no clue that parsing was what actually failed.
        AppLogger.log(
          'getHtmlContent: epub parse failed: $e\n$st',
          logLevel: LogLevel.error,
        );
      }

      // A file iCloud Drive keeps off the device that failed to download says
      // so; a deleted one says it's missing.
      final placeholder = LocalDirectoryAccess.notDownloaded.contains(
        archivePath,
      );
      result ??= (
        _buildHtml(
          localizedMessage(
            (l10n) => !onDevice && placeholder
                ? l10n.file_not_downloaded
                : l10n.book_file_missing,
          ),
        ),
        null,
      );
    }
    if (result == null) {
      final storageProvider = StorageProvider();
      final mangaMainDirectory = await storageProvider.getMangaMainDirectory(
        chapter,
      );
      final chapterDirectory = (await storageProvider.getMangaChapterDirectory(
        chapter,
        mangaMainDirectory: mangaMainDirectory,
      ))!;

      // Locate the downloaded file by globbing for the single *.html in the
      // chapter directory rather than reconstructing its name. The downloader
      // sanitises forbidden characters to spaces while getMangaChapterDirectory
      // uses underscores, and the old lookup used the raw chapter.name, so any
      // title containing a colon (etc.) never matched: htmlFile.exists() was
      // always false and offline reading fell through to the network and hung.
      // A folder holds exactly one file, so a glob is correct regardless of
      // which sanitiser wrote it. See #817.
      File? localFile;
      if (chapterDirectory.existsSync()) {
        for (final entity in chapterDirectory.listSync()) {
          if (entity is File && entity.path.toLowerCase().endsWith('.html')) {
            localFile = entity;
            break;
          }
        }
      }

      if (localFile != null) {
        // Downloaded: render straight from disk, so it works fully offline with
        // no extension service or network. The file holds the raw getHtmlContent
        // output (quote-wrapped, like the network path); routing it back through
        // cleanHtmlContent renders a blank page, so hand it to _buildHtml
        // directly.
        final raw = await localFile.readAsString();
        result = (_buildHtml(raw, web: true), null);
      } else {
        // Not downloaded: fetch from the source (needs network).
        final source = getSource(
          chapter.manga.value!.lang!,
          chapter.manga.value!.source!,
          chapter.manga.value!.sourceId,
          installedOnly: true,
        );
        // Reported as such, not as a failed null check.
        if (source == null) throw localizedMessage((l) => l.source_not_added);
        final proxyServer = ref.read(androidProxyServerStateProvider);
        final html = await withExtensionService(
          source,
          proxyServer,
          (service) async => await service.getHtmlContent(
            chapter.manga.value!.name!,
            chapter.url!,
          ),
        );
        result = (_buildHtml(html, web: true), null);
      }
    }

    keepAlive.close();
    return result;
  } catch (e) {
    keepAlive.close();
    rethrow;
  }
}

/// [web] text comes from a source as a JSON-encoded string; a book's text is
/// markup as is, with real backslashes and quotes.
String _buildHtml(String input, {bool web = false}) {
  String cleaned = web ? decodeWebChapterHtml(input) : input;

  // Parse HTML to clean it
  final document = parse(cleaned);

  // Remove unwanted elements (ads, tracking, etc.)
  stripUnsafeMarkup(document);
  if (web && !hasReadableContent(document)) {
    throw localizedMessage((l) => l.chapter_has_no_text);
  }

  // Improve styles for EPUB tables
  document.querySelectorAll('table').forEach((table) {
    table.attributes['style'] =
        '${table.attributes['style'] ?? ''} border-collapse: collapse; width: 100%; margin: 10px 0;';
  });

  document.querySelectorAll('td, th').forEach((cell) {
    cell.attributes['style'] =
        '${cell.attributes['style'] ?? ''} border: 1px solid #ddd; padding: 8px;';
  });

  // Improve citations/blockquotes
  document.querySelectorAll('blockquote').forEach((quote) {
    quote.attributes['style'] =
        '${quote.attributes['style'] ?? ''} border-left: 4px solid #ccc; padding-left: 15px; margin: 10px 0; font-style: italic;';
  });

  // The parser's own markup: its entities are for the page to decode.
  // Decoding them here turned "&lt;Level Up&gt;" into a tag that vanished,
  // and a quoted font in a style attribute ended the attribute.
  final htmlContent = document.body?.innerHtml ?? cleaned;
  return '''<div id="readerViewContent">$htmlContent</div>''';
}
