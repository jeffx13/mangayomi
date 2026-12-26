import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/book_chapters.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/services/local_books/scan_run.dart';
import 'package:mangayomi/services/local_books/scan_titles.dart';
import 'package:mangayomi/utils/manga_cover_actions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// The chapter a row's place is in now: its file and section.
typedef ChapterPlace = ({String path, String url});

/// The rows of a title that a sync made before this device had their file: no
/// path yet.
class UnattachedRows {
  UnattachedRows(Iterable<Chapter> stored)
    : _rows = [
        for (final c in stored)
          if ((c.archivePath ?? '').isEmpty) c,
      ];

  final List<Chapter> _rows;

  /// The one chapter named [name], taken as a file's row.
  Chapter? adopt(String name) {
    final named = _rows
        .where((c) => c.name == name && (c.url ?? '').isEmpty)
        .take(2)
        .toList();
    if (named.length != 1) return null;
    _rows.remove(named.single);
    return named.single;
  }

  /// Those of the book's sections [ids], taken.
  List<Chapter> takeSections(Set<String> ids) {
    final taken = [
      for (final c in _rows)
        if (ids.contains(c.url)) c,
    ];
    _rows.removeWhere(taken.contains);
    return taken;
  }
}

/// One row per chapter of the contents, keeping ids and progress of its [own]
/// rows, or one for the whole book. False when nothing could be read.
Future<bool> readBook(
  ScanRun run,
  TitlePlan plan,
  FoundFile file, {
  required String dateUpload,
  required List<Chapter> own,
  required UnattachedRows unattached,
  required List<Chapter> rows,
  required Map<int, ChapterPlace> removed,
}) async {
  final manga = plan.manga;
  final path = file.path;
  final virtualPath = file.virtualPath;
  // Not downloaded: the book is listed, and its sections are read once it is
  // (after the scan on Wi-Fi, or when it's opened).
  if (!run.downloads.onDevice(path)) {
    run.unreadable.add(
      UnreadableFile(
        path: virtualPath,
        title: plan.path,
        reason: UnreadableReason.notDownloaded,
      ),
    );
    return false;
  }
  if (!hasSections(path)) {
    // Kindle and FB2 books get one chapter; the reader reads their contents.
    final name = p.basenameWithoutExtension(path);
    rows.add(
      (unattached.adopt(name) ?? Chapter(mangaId: manga.id, name: name))
        ..archivePath = virtualPath
        ..fileStamp = file.stamp
        ..dateUpload = dateUpload,
    );
    return true;
  }
  final EpubStructure book;
  if (await run.books.known(path)) {
    run.unreadable.add(run.books.report(path, virtualPath, plan.path));
    return false;
  }
  // The size and date it had when read: a book still arriving is read again
  // once it has changed.
  final read = file.stamp.isNotEmpty ? file.stamp : await stampOf(path);
  try {
    book = await readEpubStructureInIsolate(path);
  } catch (e) {
    AppLogger.log('[local] cannot read the book $path: $e');
    debugPrint('[LocalLibraryScanner] cannot read the book: $e');
    run.books.failed(path, read, e);
    run.unreadable.add(run.books.report(path, virtualPath, plan.path));
    return false;
  }
  run.books.readable(path);

  final cover =
      takeBookCover(
        hasCover: manga.customCoverImage != null,
        coverStamp: manga.coverStamp,
        file: virtualPath,
      )
      ? await book.cover?.fitCover()
      : null;
  if (cover != null) {
    manga
      ..customCoverImage = cover
      ..coverStamp = epubCoverTag(virtualPath, file.stamp);
  }
  _takeDetails(manga, book, loose: plan.path == virtualPath);
  // This file's rows, and chapters synced from a device that split the book
  // alike. Other volumes keep theirs.
  final sections = {for (final c in book.chapterRows) c.id};
  final synced = unattached.takeSections(sections);
  if (book.chapterRows.isNotEmpty) {
    removed.addAll(
      _followContents(
        book,
        [...own, ...synced],
        manga,
        virtualPath,
        dateUpload,
        file.stamp,
        rows,
      ),
    );
  } else {
    final name = book.title.isEmpty
        ? p.basenameWithoutExtension(path)
        : book.title;
    final reuse = own.where((c) => (c.url ?? '').isEmpty).firstOrNull;
    rows.add(
      (reuse ??
            unattached.adopt(name) ??
            Chapter(mangaId: manga.id, name: name))
        ..name = name
        ..archivePath = virtualPath
        ..fileStamp = file.stamp
        ..dateUpload = dateUpload
        ..downloadSize = null,
    );
  }
  return true;
}

/// Keeps each row's id and progress. Returns the rows the book no longer has,
/// each with the chapter now covering its place.
Map<int, ChapterPlace> _followContents(
  EpubStructure book,
  List<Chapter> existing,
  Manga manga,
  String archivePath,
  String dateUpload,
  String stamp,
  List<Chapter> save,
) {
  final byId = {for (final c in existing) c.id!: c};
  final plan = planBookRows(book, [
    for (final c in existing) (id: c.id!, url: c.url ?? ''),
  ]);
  for (final row in plan.rows) {
    final chapter =
        byId[row.id] ??
        Chapter(
          mangaId: manga.id,
          name: row.chapter.name,
          archivePath: archivePath,
          url: row.chapter.id,
          downloadSize: null,
        );
    save.add(
      chapter
        ..archivePath = archivePath
        ..fileStamp = stamp
        ..dateUpload = dateUpload
        ..name = row.chapter.name
        ..number = row.number.toDouble()
        ..depth = row.chapter.depth
        ..manga.value = manga,
    );
  }
  return {
    for (final MapEntry(key: id, value: url) in plan.removed.entries)
      id: (path: archivePath, url: url),
  };
}

/// Takes a book's authors and description from the book itself when no
/// details.json gave them; a book on its own also takes its title.
void _takeDetails(Manga manga, EpubStructure book, {required bool loose}) {
  final author = book.authors.join(', ');
  if ((manga.author ?? '').isEmpty && author.isNotEmpty) {
    manga.author = author;
  }
  if ((manga.description ?? '').isEmpty && book.description.isNotEmpty) {
    manga.description = book.description;
  }
  if (loose && book.title.isNotEmpty && book.title != 'Untitled') {
    manga.name = book.title;
  }
}
