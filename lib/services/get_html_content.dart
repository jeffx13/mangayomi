import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:html/parser.dart';
import 'package:mangayomi/eval/interface.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/epub_images.dart';
import 'package:mangayomi/services/web_chapter_files.dart';
import 'package:mangayomi/services/web_chapter_html.dart';
import 'package:mangayomi/services/local_books/book_chapters.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/local_identity.dart'
    show folderOf;
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/services/local_books/open_messages.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
part 'get_html_content.g.dart';

@riverpod
Future<(String, EpubNovel?)> getHtmlContent(
  Ref ref, {
  required Chapter chapter,
}) async {
  final keepAlive = ref.keepAlive();
  try {
    if (!chapter.manga.isLoaded) {
      chapter.manga.loadSync();
    }
    final manga = chapter.manga.value!;
    // A local title is never a web chapter, whatever its row carries.
    if ((manga.isLocalArchive ?? false) ||
        (chapter.archivePath ?? '').isNotEmpty) {
      return await _localBook(chapter);
    }
    final storageProvider = StorageProvider();
    final mangaMainDirectory = await storageProvider.getMangaMainDirectory(
      chapter,
    );
    final chapterDirectory = (await storageProvider.getMangaChapterDirectory(
      chapter,
      mangaMainDirectory: mangaMainDirectory,
    ))!;

    // Downloaded: read from disk, so it works fully offline with no extension
    // service or network.
    final downloaded = await readDownloadedChapter(chapterDirectory);
    if (downloaded != null) return (_buildHtml(downloaded, web: true), null);

    // Not downloaded: fetch from the source (needs network).
    final source = getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    );
    // Reported as such, not as a failed null check.
    if (source == null) throw localizedMessage((l) => l.source_not_added);
    final proxyServer = ref.read(androidProxyServerStateProvider);
    final html = await withExtensionService(
      source,
      proxyServer,
      (service) => fetchWebChapter(service, manga.name!, chapter.url!),
    );
    final withPictures = await resolveImageSources(
      html,
      chapterPageUrl(source.baseUrl, chapter.url),
    );
    return (_buildHtml(withPictures, web: true), null);
  } finally {
    keepAlive.close();
  }
}

/// A chapter's text from [service]: what the source returns, decoded and run
/// through its own cleaner.
Future<String> fetchWebChapter(
  ExtensionService service,
  String name,
  String url,
) async => cleanWebChapter(
  decodeWebChapterHtml(await service.getHtmlContent(name, url)),
  service.cleanHtmlContent,
  onError: (e) => AppLogger.log(
    'getHtmlContent: cleanHtmlContent failed: $e',
    logLevel: LogLevel.warning,
  ),
);

/// A book file the reader parses itself. Says why when it cannot: the file is
/// gone, not downloaded, in a format only the book reader opens, or damaged.
Future<(String, EpubNovel?)> _localBook(Chapter chapter) async {
  final stored = chapter.archivePath ?? '';
  if (stored.isEmpty) {
    // A book that came by sync, whose file this device has not found.
    final folder = folderOf(chapter.manga.value?.link ?? '');
    throw localizedMessage((l10n) => l10n.book_folder_not_set_up(folder));
  }
  final opened = await openLocalFile(stored);
  if (opened.problem case final problem?) {
    throw localizedMessage(
      (l10n) => localFileProblemMessage(l10n, problem, opened.folder),
    );
  }
  final archivePath = opened.path;
  if (!isEpubFile(archivePath)) {
    throw localizedMessage((l10n) => l10n.book_format_not_supported);
  }
  try {
    EpubNovel book;
    String htmlContent = "";
    if (chapter.url != null && chapter.url!.isNotEmpty) {
      // The sections that make up this chapter (a book may split one over
      // several files), read one by one with only the images they use: the
      // whole book is never parsed. A section id can repeat in another file
      // of the title, so only this file's chapters end one.
      final structure = await readEpubStructureInIsolate(archivePath);
      final sections = chapterSections(
        [for (final s in structure.spine) s.id],
        chapter.url!,
        {
          for (final c in chapter.manga.value!.chapters)
            if (c.archivePath == chapter.archivePath) c.url ?? '',
        },
      );
      htmlContent = [
        for (final section in sections)
          await getChapterContent(epubPath: archivePath, chapterPath: section),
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
    return (_buildHtml(htmlContent), book);
  } catch (e, st) {
    AppLogger.log(
      'getHtmlContent: epub parse failed: $e\n$st',
      logLevel: LogLevel.error,
    );
    throw localizedMessage((l10n) => l10n.book_cannot_open('$e'));
  }
}

/// [web] text comes from a source and has to hold something to read; a
/// book's does not.
String _buildHtml(String input, {bool web = false}) {
  final document = parse(input);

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
  final htmlContent = document.body?.innerHtml ?? input;
  return '''<div id="readerViewContent">$htmlContent</div>''';
}
