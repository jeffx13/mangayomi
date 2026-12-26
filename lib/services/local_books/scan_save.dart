import 'dart:io';
import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/scan_audio.dart';
import 'package:mangayomi/services/local_books/scan_books.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:mangayomi/services/local_books/scan_run.dart';
import 'package:mangayomi/services/local_books/scan_titles.dart';
import 'package:mangayomi/services/local_books/scan_writes.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:path/path.dart' as p;

/// Reads new and changed books and saves the title. A new one with nothing to
/// open yet is not saved.
Future<void> saveTitle(
  ScanRun run,
  TitlePlan plan,
  SavedTitles saved,
  List<LocalFolder> localFolders,
) async {
  final manga = plan.manga;
  final now = DateTime.now().millisecondsSinceEpoch;
  final modified = {
    for (final f in plan.found)
      if (f.modified != null) f.virtualPath: f.modified!,
  };
  if (modified.isNotEmpty) {
    final newest = modified.values.reduce(max);
    if (manga.lastUpdate != newest) {
      manga.lastUpdate = newest;
      plan.changed = true;
    }
  }
  String uploaded(String path) => '${modified[path] ?? now}';

  final stored = saved.chaptersOf(manga);
  final byPath = chaptersByFile(stored, localFolders);
  final files = {for (final f in plan.found) f.virtualPath: f};
  final diff = planTitleFiles(
    [for (final f in plan.found) (path: f.virtualPath, stamp: f.stamp)],
    [
      for (final e in byPath.entries)
        for (final c in e.value)
          (id: c.id!, path: e.key, stamp: c.fileStamp ?? ''),
    ],
  );

  final rows = <Chapter>[...plan.moved];
  final removed = <int, ChapterPlace>{};
  // A renamed or moved file keeps its rows.
  for (final e in diff.moved.entries) {
    for (final c in byPath[e.key]!) {
      BookVoice.instance.moved(manga.id!, c.archivePath!, e.value.path);
      rows.add(
        c
          ..archivePath = e.value.path
          ..fileStamp = e.value.stamp,
      );
    }
  }
  void restamp(String path, String stamp) {
    for (final c in byPath[path] ?? const <Chapter>[]) {
      rows.add(c..fileStamp = stamp);
    }
  }

  final toRead = <FoundFile>[for (final f in diff.added) files[f.path]!];
  diff.unstamped.forEach((path, stamp) {
    final file = files[path]!;
    // A title that came by sync has no cover yet: its book is read once.
    if (manga.itemType == ItemType.novel &&
        hasSections(file.path) &&
        manga.customCoverImage == null) {
      toRead.add(file);
    } else {
      restamp(path, stamp);
    }
  });
  for (final f in diff.changed) {
    final file = files[f.path]!;
    if (manga.itemType == ItemType.novel && hasSections(file.path)) {
      toRead.add(file);
    } else {
      restamp(f.path, f.stamp);
    }
  }
  // The first volume is read first, and gives the cover.
  toRead.sort((a, b) => compareNatural(a.virtualPath, b.virtualPath));

  final unattached = UnattachedRows(stored);
  var wrote = false;
  var readBooks = false;
  for (final file in toRead) {
    final dateUpload = uploaded(file.virtualPath);
    if (manga.itemType == ItemType.novel) {
      if (await readBook(
        run,
        plan,
        file,
        dateUpload: dateUpload,
        own: byPath[file.virtualPath] ?? const <Chapter>[],
        unattached: unattached,
        rows: rows,
        removed: removed,
      )) {
        wrote = readBooks = true;
      }
    } else {
      final name = file.imageFolder
          ? p.basename(file.path)
          : p.basenameWithoutExtension(file.path);
      final chapterFile = File(file.path);
      rows.add(
        (unattached.adopt(name) ?? Chapter(mangaId: manga.id, name: name))
          ..archivePath = file.virtualPath
          ..fileStamp = file.stamp
          ..dateUpload = dateUpload
          ..downloadSize = chapterFile.existsSync()
              ? chapterFile.lengthSync().formattedFileSize()
              : null,
      );
      wrote = true;
    }
  }
  if (wrote) plan.changed = true;

  await readAudioRows(
    run,
    plan,
    {...stored, ...rows},
    rows,
    localFolders,
    changed:
        diff.added.isNotEmpty ||
        diff.changed.isNotEmpty ||
        diff.unstamped.isNotEmpty,
  );

  // Chapters read before this scan carry the date of their file too.
  final stale = staleChapterDates(modified, [
    for (final MapEntry(key: path, value: chapters) in byPath.entries)
      for (final c in chapters)
        (id: c.id!, path: path, dateUpload: c.dateUpload),
  ]);
  final refreshed = [
    for (final c in stored)
      if (stale[c.id] case final date?) c..dateUpload = date,
  ];

  if (!isStoredId(manga.id) && rows.isEmpty) return;
  if (rows.isEmpty && refreshed.isEmpty && removed.isEmpty && !plan.changed) {
    return;
  }
  final written = await saveRows(
    run,
    manga,
    {...rows, ...refreshed}.toList(),
    saveTitle: plan.changed,
    removed: removed,
  );
  if (written && removed.isNotEmpty) {
    await chapterRepository.deleteAll(removed.keys.toList());
  }
  if (written && readBooks) await numberBookFilesAsOne(manga, localFolders);
}
