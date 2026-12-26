import 'package:collection/collection.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/book_chapters.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/services/local_books/scan_books.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:mangayomi/services/local_books/scan_run.dart';

/// One transaction, so a title never exists without its chapters. False when it
/// was deleted, or came by sync, meanwhile. Stamped for sync if in the library.
Future<bool> saveRows(
  ScanRun run,
  Manga scanned,
  List<Chapter> chapters, {
  required bool saveTitle,
  Map<int, ChapterPlace> removed = const {},
}) {
  return chapterRepository.writeTransactionAsync(() async {
    var title = scanned;
    var titleChanged = false;
    if (isStoredId(scanned.id)) {
      final stored = await mangaRepository.findByIdAsync(scanned.id!);
      if (stored == null) return false;
      titleChanged = titleSyncedFieldsChanged(stored, scanned);
      title = _withScan(stored, scanned);
    } else if (await mangaRepository.findLocalByLink(
          scanned.link!,
          scanned.itemType,
        ) !=
        null) {
      // It came by sync while the scan ran: the next scan reads the book
      // into that row, with the chapters and progress it brought.
      run.syncedMeanwhile = true;
      return false;
    }
    final now = title.favorite == true
        ? DateTime.now().millisecondsSinceEpoch
        : null;
    final stored = {
      for (final c in await chapterRepository.findAllByIdsAsync([
        for (final c in chapters)
          if (isStoredId(c.id)) c.id!,
      ]))
        ?c?.id: ?c,
    };
    final rows = _freshChapters(chapters, stored, stampAt: now);
    // A row the book no longer has hands what was made on it to the chapter
    // that now covers its place.
    final handedOn = <int, Chapter>{};
    for (final MapEntry(key: id, value: cover) in removed.entries) {
      final gone = await chapterRepository.findById(id);
      final into = rows.firstWhereOrNull(
        (c) => c.archivePath == cover.path && c.url == cover.url,
      );
      if (gone == null || into == null) continue;
      handedOn[id] = into;
      final notes = mergeAnnotations(into.annotations, gone.annotations);
      final marks = gone.isBookmarked == true && into.isBookmarked != true;
      // Where one was reading goes along.
      final read = await historyRepository.findByChapterIdAsync(id) != null;
      final place = read ? gone.position : null;
      if (identical(notes, into.annotations) && !marks && place == null) {
        continue;
      }
      into
        ..annotations = notes
        ..isBookmarked = into.isBookmarked == true || marks
        ..position = place ?? into.position
        ..updatedAt = now ?? into.updatedAt;
    }
    if (saveTitle) {
      if (now != null && titleChanged) title.updatedAt = now;
      await mangaRepository.putAsync(title);
    }
    for (final chap in rows) {
      chap
        ..mangaId = title.id
        ..manga.value = title;
    }
    await chapterRepository.putAllAsync(rows);
    for (final chap in rows) {
      await chap.manga.save();
    }
    for (final MapEntry(key: id, value: into) in handedOn.entries) {
      await historyRepository.moveChapterAsync(id, into);
    }
    return true;
  });
}

/// [row] as stored with [scanned]'s fields: one changed while books were read
/// keeps its favorite, categories and progress.
Manga _withScan(Manga row, Manga scanned) => row
  ..name = scanned.name
  ..author = scanned.author
  ..artist = scanned.artist
  ..description = scanned.description
  ..genre = scanned.genre
  ..status = scanned.status
  ..customCoverImage = scanned.customCoverImage
  ..coverStamp = scanned.coverStamp
  ..link = scanned.link
  ..lastUpdate = scanned.lastUpdate;

/// [scanned]'s fields onto the [stored] rows, keeping progress; [stampAt]
/// stamps new and renamed ones for sync.
List<Chapter> _freshChapters(
  List<Chapter> scanned,
  Map<int, Chapter> stored, {
  int? stampAt,
}) => [
  for (final c in scanned)
    if (!isStoredId(c.id))
      c..updatedAt = stampAt ?? c.updatedAt
    else if (stored[c.id] case final row?)
      row
        ..updatedAt = stampAt != null && chapterSyncedFieldsChanged(row, c)
            ? stampAt
            : row.updatedAt
        ..archivePath = c.archivePath
        ..fileStamp = c.fileStamp
        ..name = c.name
        ..number = c.number
        // The player writes the length it finds too: theirs stays.
        ..duration = (row.duration ?? '').isEmpty ? c.duration : row.duration
        ..depth = c.depth
        ..dateUpload = c.dateUpload,
];

Future<void> numberBookFilesAsOne(
  Manga manga,
  List<LocalFolder> localFolders,
) async {
  final rows = chapterRepository
      .getAllByMangaId(manga.id)
      .where((c) => (c.archivePath ?? '').isNotEmpty)
      .toList();
  final numbers = renumberAcrossFiles([
    for (final c in rows)
      (
        id: c.id!,
        file: localVirtualPathFromStoredPath(c.archivePath, localFolders),
        number: c.number,
      ),
  ]);
  if (numbers.isEmpty) return;
  await chapterRepository.putAll([
    for (final c in rows)
      if (numbers[c.id] case final n?) c..number = n,
  ]);
}
