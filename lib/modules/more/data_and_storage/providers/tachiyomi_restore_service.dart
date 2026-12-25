import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAnime.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupCategory.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupChapter.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupHistory.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupManga.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_invalidation.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_rules.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/restore_repository.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';

/// A chapter or an episode of a Mihon backup.
typedef _Unit = ({
  String url,
  String name,
  String scanlator,
  bool read,
  bool bookmarked,
  // Where it was left, as this app keeps it.
  String? place,
  String dateUpload,
  int readAt,
  int modified,
});

/// A title of a Mihon backup, whichever of its two messages it came in.
typedef _Title = ({
  int source,
  String url,
  String title,
  String author,
  String artist,
  List<String> genre,
  String imageUrl,
  String description,
  int status,
  bool inLibrary,
  Set<int> categories,
  int dateAdded,
  int lastModified,
  List<_Unit> chapters,
  List<BackupHistory> history,
});

class TachiyomiRestoreService {
  const TachiyomiRestoreService._();

  static Future<void> restore(
    Ref ref,
    String path,
    BackupType bkType, {
    bool merge = false,
    Map<String, bool> categoryDecisions = const {},
    Map<String, int> sourceDecisions = const {},
  }) async {
    final (:backup, :anime) = await readTachiBkBackup(path, bkType);
    final animeEntries = anime?.entries ?? const <BackupAnime>[];

    final dated = restoredAt(syncs: syncPreferenceRepository.isConnected);
    // One transaction: what a replace took comes back if either kind fails.
    await restoreRepository.run(() {
      if (!merge) {
        // Only the kinds the file holds: it knows nothing of the others.
        restoreRepository.clearKindsSync({
          if (backup.backupManga.isNotEmpty) ItemType.manga,
          if (animeEntries.isNotEmpty) ItemType.anime,
        });
      }
      final neko = bkType == BackupType.neko;
      _restoreKind(
        ItemType.manga,
        categories: backup.backupCategories,
        titles: MihonTitles(
          ItemType.manga,
          backup.backupSources,
          sourceDecisions: sourceDecisions,
          neko: neko,
        ),
        entries: [for (final m in backup.backupManga) _manga(m, neko: neko)],
        merge: merge,
        categoryDecisions: categoryDecisions,
        dated: dated,
      );
      if (anime == null) return;
      _restoreKind(
        ItemType.anime,
        categories: anime.categories,
        titles: MihonTitles(
          ItemType.anime,
          anime.sources,
          sourceDecisions: sourceDecisions,
        ),
        entries: [for (final a in animeEntries) _anime(a)],
        merge: merge,
        categoryDecisions: categoryDecisions,
        dated: dated,
      );
    });

    // The other kinds' unsent deletions stay to be sent.
    invalidateCommonRestoreState(ref, clearPendingChanges: false);
  }

  /// The titles and categories of one kind, inside the restore's transaction,
  /// [dated] as [restoredAt] says.
  static void _restoreKind(
    ItemType itemType, {
    required Iterable<BackupCategory> categories,
    required MihonTitles titles,
    required List<_Title> entries,
    required bool merge,
    required Map<String, bool> categoryDecisions,
    required int? dated,
  }) {
    final categoryByOrder = <int, Category>{};
    final existingCategories = categoryRepository.getByItemType(itemType);
    for (final category in categories) {
      final order = protoInt(category.order);
      final existing = existingCategories.firstWhereOrNull(
        (c) => c.name == category.name,
      );
      if (existing != null) {
        if (categoryDecisions[category.name] == false) continue;
        categoryByOrder[order] = existing;
        continue;
      }
      final cat = Category(
        name: category.name,
        forItemType: itemType,
        pos: order,
        // The file tells no more of it: one that another device has set up
        // counts for more.
        updatedAt: dated ?? 0,
      );
      categoryRepository.putSync(cat);
      categoryByOrder[order] = cat;
    }
    for (final entry in entries) {
      final newCategoryIds = entry.categories
          .map((o) => categoryByOrder[o]?.id)
          .whereType<int>()
          .toList();
      final existingTitle = merge
          ? titles.find(
              entry.source,
              entry.url,
              entry.chapters.map((c) => c.url),
            )
          : null;
      final Manga series;
      if (existingTitle != null) {
        series = existingTitle;
        Object state() => (
          series.lang,
          series.favorite,
          series.dateAdded,
          series.categories?.length ?? 0,
        );
        final before = state();
        titles.placeLanguage(series, entry.source);
        series.favorite = entry.inLibrary || (series.favorite ?? false);
        series.dateAdded ??= entry.dateAdded;
        series.categories = {...?series.categories, ...newCategoryIds}.toList();
        if (state() != before) {
          series.updatedAt = DateTime.now().millisecondsSinceEpoch;
        }
      } else {
        final source = titles.sourceOf(entry.source);
        series = Manga(
          source: source.name,
          author: entry.author,
          artist: entry.artist,
          genre: entry.genre,
          imageUrl: entry.imageUrl,
          lang: source.lang ?? 'en',
          link: entry.url,
          name: entry.title,
          status: convertStatusFromTachiBk(entry.status),
          description: entry.description,
          categories: newCategoryIds,
          itemType: itemType,
          favorite: entry.inLibrary,
          dateAdded: entry.dateAdded,
          lastUpdate: entry.lastModified,
          updatedAt: dated ?? entry.lastModified,
          sourceId: source.installed?.id,
        );
      }
      mangaRepository.putSync(series);
      final existingByUrl = merge && existingTitle != null
          ? {
              for (var c in chapterRepository.getAllByMangaId(series.id))
                if (c.url != null) c.url!: c,
            }
          : <String, Chapter>{};
      final chaptersByUrl = {...existingByUrl};
      History? history;
      for (final unit in entry.chapters) {
        final existing = existingByUrl[unit.url];
        if (existing != null) {
          _mergeMarks(
            existing,
            read: unit.read,
            bookmarked: unit.bookmarked,
            position: unit.place,
          );
          continue;
        }
        final chapter = Chapter(
          mangaId: series.id!,
          name: unit.name,
          dateUpload: unit.dateUpload,
          isBookmarked: unit.bookmarked,
          isRead: unit.read,
          // One nothing was done with has no mark: a sync then takes what
          // another device did with it.
          lastPageRead: unit.place ?? (unit.read || unit.bookmarked ? '1' : ''),
          scanlator: unit.scanlator,
          url: unit.url,
          updatedAt: dated ?? unit.modified,
        );
        chapterRepository.putSync(chapter..manga.value = series);
        chapter.manga.saveSync();
        if (chapter.url != null) chaptersByUrl[chapter.url!] = chapter;
        if ((unit.read || unit.place != null) &&
            (history == null || int.parse(history.date!) < unit.modified)) {
          history = History(
            mangaId: series.id,
            date: '${unit.readAt}',
            itemType: itemType,
            chapterId: chapter.id,
          )..chapter.value = chapter;
        }
      }
      _saveHistory(
        series: series,
        itemType: itemType,
        fromChapters: history,
        entries: entry.history,
        chaptersByUrl: chaptersByUrl,
        merge: merge,
        dated: dated,
      );
    }
  }

  static _Title _manga(BackupManga m, {required bool neko}) => (
    source: protoInt(m.source),
    url: m.url,
    title: m.title,
    author: m.author,
    artist: m.artist,
    genre: m.genre,
    imageUrl: m.thumbnailUrl,
    description: m.description,
    status: m.status,
    // Left out of the file for a title in the library.
    inLibrary: !m.hasFavorite() || m.favorite,
    categories: m.categories.map(protoInt).toSet(),
    dateAdded: protoInt(m.dateAdded),
    lastModified: changedAtMillis(m.lastModifiedAt),
    chapters: [for (final c in m.chapters) _chapter(c, neko: neko)],
    history: m.history,
  );

  static _Title _anime(BackupAnime a) => (
    source: protoInt(a.source),
    url: a.url,
    title: a.title,
    author: a.author,
    artist: a.artist,
    genre: a.genre,
    imageUrl: a.thumbnailUrl,
    description: a.description,
    status: a.status,
    inLibrary: !a.hasFavorite() || a.favorite,
    categories: a.categories.map(protoInt).toSet(),
    dateAdded: protoInt(a.dateAdded),
    lastModified: changedAtMillis(a.lastModifiedAt),
    chapters: [
      for (final e in a.episodes)
        (
          url: e.url,
          name: e.name,
          scanlator: e.scanlator,
          read: e.seen,
          bookmarked: e.bookmark,
          place: protoInt(e.lastSecondSeen) == 0 || e.seen
              ? null
              : "${secondsToMillis(e.lastSecondSeen)}",
          dateUpload: "${protoInt(e.dateUpload)}",
          readAt: changedAtMillis(e.lastModifiedAt),
          modified: changedAtMillis(e.lastModifiedAt),
        ),
    ],
    history: a.history,
  );

  static _Unit _chapter(BackupChapter c, {required bool neko}) {
    // Mihon counts pages from 0, ours from 1; a chapter read through opens at
    // its start again.
    final page = protoInt(c.lastPageRead);
    // Neko writes how long ago, not when.
    final uploaded = neko
        ? DateTime.now().millisecondsSinceEpoch - protoInt(c.dateUpload).abs()
        : protoInt(c.dateUpload);
    return (
      url: c.url,
      name: c.name,
      scanlator: c.scanlator,
      read: c.read,
      bookmarked: c.bookmark,
      place: page == 0 || c.read ? null : "${page + 1}",
      dateUpload: '$uploaded',
      readAt: neko ? uploaded : changedAtMillis(c.lastModifiedAt),
      modified: changedAtMillis(c.lastModifiedAt),
    );
  }

  /// [entries] first: chapter lastModifiedAt is often 0 (Madomi). The larger
  /// time and later date win, so a second restore never double-counts.
  static void _saveHistory({
    required Manga series,
    required ItemType itemType,
    required History? fromChapters,
    required List<BackupHistory> entries,
    required Map<String, Chapter> chaptersByUrl,
    required bool merge,
    required int? dated,
  }) {
    final summary = summarizeBackupHistory(entries);
    final lastReadMs = summary.lastReadMs;
    final latestUrl = lastReadMs == null
        ? null
        : entries.firstWhere((e) => protoInt(e.lastRead) == lastReadMs).url;
    final latestChapter = chaptersByUrl[latestUrl];

    final existing = merge
        ? historyRepository.findFirstByMangaId(series.id)
        : null;
    if (existing != null) {
      existing.readingTimeSeconds = max(
        existing.readingTimeSeconds ?? 0,
        summary.seconds,
      );
      final existingDate = int.tryParse(existing.date ?? '') ?? 0;
      if (lastReadMs != null && lastReadMs > existingDate) {
        existing
          ..date = '$lastReadMs'
          ..updatedAt = DateTime.now().millisecondsSinceEpoch;
        if (latestChapter != null) {
          existing.chapterId = latestChapter.id;
          existing.chapter.value = latestChapter;
        }
        mangaRepository.putSync(series..lastRead = lastReadMs);
      }
      historyRepository.putSync(existing);
      existing.chapter.saveSync();
      return;
    }

    var history = fromChapters;
    if (latestChapter != null) {
      history = History(
        mangaId: series.id,
        date: '$lastReadMs',
        itemType: itemType,
        chapterId: latestChapter.id,
      )..chapter.value = latestChapter;
    }
    if (history == null) return;
    if (lastReadMs != null) history.date = '$lastReadMs';
    if (summary.seconds > 0) history.readingTimeSeconds = summary.seconds;
    final readAt = int.parse(history.date!);
    historyRepository.putSync(history..updatedAt = dated ?? readAt);
    history.chapter.saveSync();
    mangaRepository.putSync(series..lastRead = readAt);
  }
}

/// Total reading time (seconds) and latest read (epoch ms) of one series'
/// Mihon history entries. readDuration is in milliseconds.
@visibleForTesting
({int seconds, int? lastReadMs}) summarizeBackupHistory(
  List<BackupHistory> entries,
) {
  var durationMs = 0;
  int? lastReadMs;
  for (final entry in entries) {
    durationMs += protoInt(entry.readDuration);
    final lastRead = protoInt(entry.lastRead);
    if (lastRead > 0 && (lastReadMs == null || lastRead > lastReadMs)) {
      lastReadMs = lastRead;
    }
  }
  return (seconds: durationMs ~/ 1000, lastReadMs: lastReadMs);
}

/// Read and bookmarked are only ever set, and a position only fills an empty
/// one.
void _mergeMarks(
  Chapter chapter, {
  required bool read,
  required bool bookmarked,
  required String? position,
}) {
  final isRead = (chapter.isRead ?? false) || read;
  final isBookmarked = (chapter.isBookmarked ?? false) || bookmarked;
  final lastPageRead = (chapter.lastPageRead ?? '').isEmpty
      ? position ?? chapter.lastPageRead
      : chapter.lastPageRead;
  if (isRead == chapter.isRead &&
      isBookmarked == chapter.isBookmarked &&
      lastPageRead == chapter.lastPageRead) {
    return;
  }
  chapterRepository.putSync(
    chapter
      ..isRead = isRead
      ..isBookmarked = isBookmarked
      ..lastPageRead = lastPageRead
      ..updatedAt = DateTime.now().millisecondsSinceEpoch,
  );
}
