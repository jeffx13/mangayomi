import 'dart:async';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_identity.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

/// Leaves out the local titles under the removed folders [removed].
extension _OutsideRemovedFolders
    on QueryBuilder<Manga, Manga, QFilterCondition> {
  QueryBuilder<Manga, Manga, QAfterFilterCondition> outsideRemovedFolders(
    Set<String> removed,
  ) => allOf(
    removed,
    (q, name) => q.not().group(
      (g) => g.isLocalArchiveEqualTo(true).and().linkStartsWith('$name/'),
    ),
  );
}

class MangaRepository {
  Manga getById(int id) => isar.mangas.getSync(id)!;

  Manga? findById(int id) => isar.mangas.getSync(id);

  Future<Manga?> findByIdAsync(int id) => isar.mangas.get(id);

  /// Other favorited entries with this exact name under this item type,
  /// regardless of source. Used to warn before adding a manga that's already
  /// in the library from a different source, so the same title doesn't end
  /// up favorited twice under two separate rows.
  Future<List<Manga>> findFavoritesByItemTypeAndName(
    ItemType itemType,
    String? name,
  ) => isar.mangas
      .filter()
      .itemTypeEqualTo(itemType)
      .nameEqualTo(name)
      .favoriteEqualTo(true)
      .findAll();

  // The stored row for a title opened from a source's listing, created when
  // none matches. One transaction, so two opens of the same title share a row.
  Future<Manga> findOrCreate(Manga manga, {required String? lang}) =>
      dbWriteQueue.run(
        () => isar.writeTxnSync(() {
          final found = matchBrowsedTitle(
            isar.mangas
                .where()
                .sourceEqualTo(manga.source)
                .filter()
                .langEqualTo(lang)
                .findAllSync(),
            manga,
          );
          if (found != null) return found;
          manga.updatedAt = DateTime.now().millisecondsSinceEpoch;
          isar.mangas.putSync(manga);
          return manga;
        }),
      );

  List<Manga> getAll() => isar.mangas.where().findAllSync();

  List<Manga> getChangedSince(int since) => isar.mangas
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  Manga? getByClientId(int clientId) =>
      isar.mangas.where().clientIdEqualTo(clientId).findFirstSync();

  Manga? findByLinkAndItemType(String link, ItemType itemType) => isar.mangas
      .filter()
      .linkEqualTo(link)
      .and()
      .itemTypeEqualTo(itemType)
      .findFirstSync();

  Manga? findBySourceLinkAndItemType(
    String? source,
    String? lang,
    String link,
    ItemType itemType,
  ) => isar.mangas
      .filter()
      .sourceEqualTo(source)
      .and()
      .langEqualTo(lang)
      .and()
      .linkEqualTo(link)
      .and()
      .itemTypeEqualTo(itemType)
      .findFirstSync();

  /// The other rows that are [manga] at its source, under one of [links].
  List<Manga> twinsOf(Manga manga, Set<String> links) => isar.mangas
      .where()
      .sourceEqualTo(manga.source)
      .filter()
      .langEqualTo(manga.lang)
      .itemTypeEqualTo(manga.itemType)
      .anyOf(links, (q, link) => q.linkEqualTo(link))
      .findAllSync()
      .where(
        (m) =>
            m.id != manga.id &&
            (m.sourceId == null || m.sourceId == manga.sourceId),
      )
      .toList();

  /// The local title of [itemType] saved at [link], for a write transaction.
  Future<Manga?> findLocalByLink(String link, ItemType itemType) => isar.mangas
      .filter()
      .sourceEqualTo('local')
      .and()
      .linkEqualTo(link)
      .and()
      .itemTypeEqualTo(itemType)
      .findFirst();

  /// The titles of the local folders of [itemType].
  List<Manga> getLocalByItemType(ItemType itemType) => isar.mangas
      .filter()
      .sourceEqualTo('local')
      .and()
      .itemTypeEqualTo(itemType)
      .findAllSync();

  Future<List<Manga>> getAllLocal() => isar.mangas
      .filter()
      .sourceEqualTo("local")
      .or()
      .linkContains("Mangayomi/local")
      .or()
      .linkContains("Mangayomi\\local")
      .findAll();

  List<Manga?> getAllByIds(List<int> ids) => isar.mangas.getAllSync(ids);

  /// The library's titles of [itemType] whose name contains [search].
  Stream<List<int>> watchLibraryIdsByItemTypeAndSearch(
    ItemType itemType,
    String search, {
    Set<String> removedFolders = const {},
  }) => isar.mangas
      .filter()
      .favoriteEqualTo(true)
      .itemTypeEqualTo(itemType)
      .nameContains(search, caseSensitive: false)
      .and()
      .outsideRemovedFolders(removedFolders)
      .idProperty()
      .watch(fireImmediately: true);

  /// What is in the database without being in the library, but for what
  /// the local tracker holds: that is kept on purpose, and is all the local
  /// tracker has to point at.
  List<Manga> getNonFavorites() {
    final tracked = trackRepository.mangaIdsBySyncId(
      TrackerProviders.local.syncId,
    );
    return isar.mangas
        .filter()
        .favoriteEqualTo(false)
        .findAllSync()
        .where((manga) => !tracked.contains(manga.id))
        .toList();
  }

  /// The library's titles and those among [ids] that are not in it.
  List<Manga> getFavoritesAnd(Set<int> ids) => [
    ...getFavorites(),
    for (final manga in getAllByIds(ids.toList()))
      if (manga != null && !(manga.favorite ?? false)) manga,
  ];

  List<Manga> getByItemTypeNames(Iterable<ItemType?> itemTypes) => isar.mangas
      .filter()
      .anyOf(
        itemTypes,
        (q, element) =>
            element == null ? q.idIsNull() : q.itemTypeEqualTo(element),
      )
      .findAllSync();

  List<Manga> getLocalArchive() =>
      isar.mangas.filter().isLocalArchiveEqualTo(true).findAllSync();

  List<Manga> getBySourceLocalOrArchive() => isar.mangas
      .filter()
      .sourceEqualTo("local")
      .or()
      .sourceEqualTo("archive")
      .findAllSync();

  /// The local titles of [itemType], kept up to date.
  Stream<List<Manga>> watchLocalByItemType(ItemType itemType) => isar.mangas
      .filter()
      .itemTypeEqualTo(itemType)
      .group(
        (q) => q
            .sourceEqualTo("local")
            .or()
            .linkContains("Mangayomi/local")
            .or()
            .linkContains("Mangayomi\\local"),
      )
      .watch(fireImmediately: true);

  List<Manga> getFavorites() =>
      isar.mangas.where().favoriteEqualToAnyItemType(true).findAllSync();

  int countFavorites() =>
      isar.mangas.where().favoriteEqualToAnyItemType(true).countSync();

  /// No title in the library and no local one.
  bool isLibraryEmpty() =>
      countFavorites() == 0 &&
      isar.mangas.filter().isLocalArchiveEqualTo(true).isEmptySync();

  List<Manga> getByItemType(ItemType itemType) =>
      isar.mangas.filter().itemTypeEqualTo(itemType).findAllSync();

  Future<int> countFavoritesByItemType(ItemType itemType) =>
      isar.mangas.where().favoriteItemTypeEqualTo(true, itemType).count();

  Future<List<int>> getCompletedFavoriteIds(ItemType itemType) => isar.mangas
      .where()
      .favoriteItemTypeEqualTo(true, itemType)
      .filter()
      .statusEqualTo(Status.completed)
      .idProperty()
      .findAll();

  Future<List<Manga>> getFavoritesNonLocalArchiveByItemType(
    ItemType itemType,
  ) => isar.mangas
      .where()
      .favoriteItemTypeEqualTo(true, itemType)
      .filter()
      .isLocalArchiveEqualTo(false)
      .findAll();

  List<Manga> getFavoritesNonLocalArchive() => isar.mangas
      .where()
      .favoriteEqualToAnyItemType(true)
      .filter()
      .isLocalArchiveEqualTo(false)
      .findAllSync();

  List<Manga> getFavoritesByItemTypeIdNotNull(ItemType itemType) =>
      getFavoritesByItemType(itemType);

  List<Manga> getFavoritesByItemType(ItemType itemType) =>
      isar.mangas.where().favoriteItemTypeEqualTo(true, itemType).findAllSync();

  Stream<List<Manga>> watchCalendarFavorites(ItemType itemType) => isar.mangas
      .where()
      .favoriteItemTypeEqualTo(true, itemType)
      .filter()
      .anyOf([
        Status.ongoing,
        Status.unknown,
        Status.publishingFinished,
      ], (q, status) => q.statusEqualTo(status))
      .smartUpdateDaysIsNotNull()
      .smartUpdateDaysGreaterThan(0)
      .watch(fireImmediately: true);

  Stream<List<Manga>> watchByLangNameSource(
    String? lang,
    String? name,
    String? source,
  ) => isar.mangas
      .where()
      .sourceEqualTo(source)
      .filter()
      .langEqualTo(lang)
      .nameEqualTo(name)
      .watch(fireImmediately: true);

  Stream<List<Manga>> watchBySourceAndLang(String? source, String? lang) => isar
      .mangas
      .where()
      .sourceEqualTo(source)
      .filter()
      .langEqualTo(lang)
      .watch(fireImmediately: true);

  Stream<List<Manga>> watchFavoritesByItemTypeAndName(
    ItemType itemType,
    String? name,
  ) => isar.mangas
      .filter()
      .itemTypeEqualTo(itemType)
      .nameEqualTo(name)
      .favoriteEqualTo(true)
      .watch(fireImmediately: true);

  Stream<Manga?> watchById(int id) =>
      isar.mangas.watchObject(id, fireImmediately: true);

  // Same query isar_providers.dart already runs; relocated, not changed.
  Stream<List<Manga>> watchFavorites(
    ItemType itemType, {
    int? categoryId,
    Set<String> removedFolders = const {},
  }) {
    final base = isar.mangas
        .where()
        .favoriteItemTypeEqualTo(true, itemType)
        .filter()
        .outsideRemovedFolders(removedFolders);
    return categoryId == null
        ? base.watch(fireImmediately: true)
        : base
              .categoriesIsNotEmpty()
              .categoriesElementEqualTo(categoryId)
              .watch(fireImmediately: true);
  }

  // Same query isar_providers.dart already runs; relocated, not changed.
  Stream<List<Manga>> watchFavoritesWithoutCategories(ItemType itemType) {
    return isar.mangas
        .where()
        .favoriteItemTypeEqualTo(true, itemType)
        .filter()
        .group((q) => q.categoriesIsEmpty().or().categoriesIsNull())
        .watch(fireImmediately: true);
  }

  // Imports get fully wiped (via wipeManga); everything else just
  // unfavorites, including a title from a local folder, whose record keeps
  // its reading progress.
  Future<void> removeFromLibrary(Manga manga) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      if ((manga.isLocalArchive ?? false) && manga.source != 'local') {
        wipeManga(manga);
      } else {
        manga.favorite = false;
        manga.updatedAt = DateTime.now().millisecondsSinceEpoch;
        isar.mangas.putSync(manga);
      }
    });
  });

  Future<void> putAll(List<Manga> mangas) =>
      dbWriteQueue.run(() => isar.writeTxn(() => isar.mangas.putAll(mangas)));

  // Stamps updatedAt for callers that just want to persist a mutated Manga
  // they already hold, without setting the timestamp themselves. A local
  // title joining the library takes its chapters along: the scan never
  // stamped them, so no sync has sent them.
  Future<void> save(Manga manga) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      manga.updatedAt = now;
      final id = manga.id;
      if (manga.isLocalArchive == true &&
          manga.favorite == true &&
          id != null &&
          id != Isar.autoIncrement &&
          (await isar.mangas.get(id))?.favorite != true) {
        final chapters = await isar.chapters
            .where()
            .mangaIdEqualToAnyIsRead(id)
            .findAll();
        for (final chapter in chapters) {
          chapter.updatedAt = now;
        }
        await isar.chapters.putAll(chapters);
      }
      await isar.mangas.put(manga);
    }),
  );

  // Plain put, no updatedAt stamping — for callers that already set it (or
  // deliberately don't) and need the generated id back.
  Future<int> put(Manga manga) => dbWriteQueue.run(() {
    late final int id;
    isar.writeTxnSync(() {
      id = isar.mangas.putSync(manga);
    });
    return id;
  });

  Future<void> delete(int id) => dbWriteQueue.run(
    () => isar.writeTxnSync(() {
      final manga = isar.mangas.getSync(id);
      if (manga != null) wipeManga(manga);
    }),
  );

  // Sync primitive below is for callers already inside a write transaction
  // opened by transaction()/writeTransaction() — it doesn't queue on its own.
  int putSync(Manga manga) => isar.mangas.putSync(manga);

  void deleteSync(int id) => isar.mangas.deleteSync(id);

  void putAllSync(List<Manga> mangas) => isar.mangas.putAllSync(mangas);

  void clearSync() => isar.mangas.clearSync();

  Future<int> putAsync(Manga manga) => isar.mangas.put(manga);

  // Escape hatch for manga-rooted transactions too specific to name (diffing
  // a source refresh against existing chapters, importing a new manga with
  // its first batch of chapters, etc.) — still queued through dbWriteQueue,
  // just without inventing a one-call-site method for each shape.
  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  // Same, but opens the write transaction too, so callers never touch isar.
  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  // Async variant, for bodies that need to await other async isar calls
  // inside the same transaction.
  Future<T> writeTransactionAsync<T>(
    Future<T> Function() body, {
    void Function()? afterCommit,
  }) => dbWriteQueue.run(() async {
    final result = await isar.writeTxn(body);
    // Publish ID redirects before another queued write can enqueue a stale ID.
    afterCommit?.call();
    return result;
  });

  // Queued, transacted wipeManga for callers with a batch of mangas and no
  // other work to fold into the same transaction.
  Future<void> wipeMangas(List<Manga> mangas) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final manga in mangas) {
        wipeManga(manga);
      }
    });
  });

  // Deletes every Isar record tied to a manga: history, updates, downloads,
  // chapters, and the manga itself. Notifies the sync outbox so the removal
  // propagates. Must run inside an already-open write transaction.
  void wipeManga(Manga manga) {
    for (final history in historyRepository.getAllByMangaId(manga.id)) {
      isar.historys.deleteSync(history.id!);
      _recordRemoval(ActionType.removeHistory, history.id, history.clientId);
    }
    for (final update in updateRepository.getAllByMangaId(manga.id)) {
      isar.updates.deleteSync(update.id!);
      _recordRemoval(ActionType.removeUpdate, update.id, update.clientId);
    }
    for (final chapter in manga.chapters) {
      isar.downloads.deleteSync(chapter.id!);
      isar.chapters.deleteSync(chapter.id!);
      _recordRemoval(ActionType.removeChapter, chapter.id, chapter.clientId);
    }
    _removeTracks(manga.id);
    isar.mangas.deleteSync(manga.id!);
    _recordRemoval(ActionType.removeItem, manga.id, manga.clientId);
  }

  // Deletes a manga and what hangs on it, recording nothing: for a removal
  // made on another device. Must run inside an open write transaction.
  void deleteWithChildrenSync(int id) {
    isar.historys.where().mangaIdEqualTo(id).deleteAllSync();
    isar.updates.where().mangaIdEqualTo(id).deleteAllSync();
    final chapterIds = chapterRepository
        .getAllByMangaId(id)
        .map((c) => c.id!)
        .toList();
    isar.downloads.deleteAllSync(chapterIds);
    isar.chapters.deleteAllSync(chapterIds);
    isar.mangas.deleteSync(id);
  }

  // Bulk-drops every manga in mangaList along with their chapters, and
  // (unless kept) history/downloads too, then optionally removes the source
  // itself. Downloaded files are deleted by the caller first, since that's
  // disk I/O rather than a DB write.
  Future<void> deleteLibrarySourceGroup(
    List<Manga> mangaList, {
    int? removeSourceId,
    bool keepHistory = false,
    bool keepDownloads = false,
  }) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final manga in mangaList) {
        for (final chapter in chapterRepository.getAllByMangaId(manga.id)) {
          if (!keepDownloads) isar.downloads.deleteSync(chapter.id!);
          isar.chapters.deleteSync(chapter.id!);
          _recordRemoval(
            ActionType.removeChapter,
            chapter.id,
            chapter.clientId,
          );
        }
        if (!keepHistory) {
          for (final h in historyRepository.getAllByMangaId(manga.id)) {
            isar.historys.deleteSync(h.id!);
            _recordRemoval(ActionType.removeHistory, h.id, h.clientId);
          }
        }
        for (final u in updateRepository.getAllByMangaId(manga.id)) {
          isar.updates.deleteSync(u.id!);
          _recordRemoval(ActionType.removeUpdate, u.id, u.clientId);
        }
        _removeTracks(manga.id);
        isar.mangas.deleteSync(manga.id!);
        _recordRemoval(ActionType.removeItem, manga.id, manga.clientId);
      }
      if (removeSourceId != null) {
        isar.sources.deleteSync(removeSourceId);
      }
    });
  });

  void _removeTracks(int? mangaId) {
    for (final t in trackRepository.getAllByMangaId(mangaId)) {
      isar.tracks.deleteSync(t.id!);
      _recordRemoval(ActionType.removeTrack, t.id, t.clientId);
    }
  }

  // Folds each of `others` into `primary`: chapters/history/updates/tracks
  // that don't already exist on primary (matched by chapter url, then track
  // syncId) are reassigned to it, duplicates are dropped in favour of
  // primary's copy, which takes over their progress, marks and notes, and
  // each of `others` is deleted once its rows are gone.
  Future<void> mergeGroup(Manga primary, List<Manga> others) =>
      dbWriteQueue.run(() {
        isar.writeTxnSync(() {
          final now = DateTime.now().millisecondsSinceEpoch;
          final primaryByUrl = <String, Chapter>{
            for (final c in chapterRepository.getAllByMangaId(primary.id))
              ?_chapterDedupKey(c): c,
          };

          for (final other in others) {
            final otherId = other.id!;
            final otherChapters = chapterRepository.getAllByMangaId(otherId);

            final remap = <int, Chapter>{};
            final chaptersToDelete = <Chapter>[];
            final chaptersToUpdate = <Chapter>[];

            for (final chapter in otherChapters) {
              final key = _chapterDedupKey(chapter);
              final existing = key != null ? primaryByUrl[key] : null;
              if (existing != null) {
                final place = existing.lastPageRead;
                mergeChapterProgress(existing, [existing, chapter]);
                if (existing.lastPageRead != place) {
                  existing.position = chapter.position;
                }
                existing.updatedAt = now;
                chaptersToUpdate.add(existing);
                remap[chapter.id!] = existing;
                chaptersToDelete.add(chapter);
              } else {
                chapter.mangaId = primary.id;
                chapter.updatedAt = now;
                chapter.manga.value = primary;
                isar.chapters.putSync(chapter);
                chapter.manga.saveSync();
                if (key != null) primaryByUrl[key] = chapter;
                remap[chapter.id!] = chapter;
              }
            }
            if (chaptersToUpdate.isNotEmpty) {
              isar.chapters.putAllSync(chaptersToUpdate);
            }

            final historyEntries = historyRepository.getAllByMangaId(otherId);
            for (final h in historyEntries) {
              final kept = h.chapterId != null ? remap[h.chapterId] : null;
              if (kept == null) {
                isar.historys.deleteSync(h.id!);
                _recordRemoval(ActionType.removeHistory, h.id, h.clientId);
                continue;
              }
              h.mangaId = primary.id;
              h.updatedAt = now;
              h.chapterId = kept.id;
              h.chapter.value = kept;
              isar.historys.putSync(h);
              h.chapter.saveSync();
            }

            final updateEntries = updateRepository.getAllByMangaId(otherId);
            for (final u in updateEntries) {
              u.chapter.loadSync();
              final oldChapter = u.chapter.value;
              final kept = oldChapter != null ? remap[oldChapter.id] : null;
              if (kept == null) {
                isar.updates.deleteSync(u.id!);
                _recordRemoval(ActionType.removeUpdate, u.id, u.clientId);
                continue;
              }
              u.mangaId = primary.id;
              u.updatedAt = now;
              u.chapter.value = kept;
              isar.updates.putSync(u);
              u.chapter.saveSync();
            }

            final primarySyncIds = trackRepository
                .getAllByMangaId(primary.id)
                .map((t) => t.syncId)
                .toSet();
            for (final t in trackRepository.getAllByMangaId(otherId)) {
              if (t.syncId != null && primarySyncIds.contains(t.syncId)) {
                isar.tracks.deleteSync(t.id!);
                _recordRemoval(ActionType.removeTrack, t.id, t.clientId);
              } else {
                t.mangaId = primary.id;
                t.updatedAt = now;
                isar.tracks.putSync(t);
                primarySyncIds.add(t.syncId);
              }
            }

            for (final chapter in chaptersToDelete) {
              // Two titles of one name at one source share a download folder.
              final download = isar.downloads.getSync(chapter.id!);
              final kept = remap[chapter.id!]!;
              if (download != null &&
                  download.namedById != true &&
                  other.name == primary.name &&
                  isar.downloads.getSync(kept.id!) == null) {
                isar.downloads.putSync(
                  download
                    ..id = kept.id
                    ..chapter.value = kept,
                );
              }
              isar.downloads.deleteSync(chapter.id!);
              isar.chapters.deleteSync(chapter.id!);
              _recordRemoval(
                ActionType.removeChapter,
                chapter.id,
                chapter.clientId,
              );
            }
            isar.mangas.deleteSync(otherId);
            _recordRemoval(ActionType.removeItem, otherId, other.clientId);
          }

          // One row a title: the latest place, with the time of them all.
          final histories = historyRepository.getAllByMangaIdSortedByDate(
            primary.id,
          );
          if (histories.length > 1) {
            final seconds = histories.fold(
              0,
              (sum, h) => sum + (h.readingTimeSeconds ?? 0),
            );
            isar.historys.putSync(
              histories.removeLast()
                ..readingTimeSeconds = seconds
                ..updatedAt = now,
            );
            for (final h in histories) {
              isar.historys.deleteSync(h.id!);
              _recordRemoval(ActionType.removeHistory, h.id, h.clientId);
            }
          }
        });
      });
}

void _recordRemoval(ActionType action, int? id, int? clientId) =>
    changedPartRepository.recordIfConnected(
      action,
      id,
      '{}',
      false,
      clientId: clientId,
    );

String? _chapterDedupKey(Chapter c) =>
    (c.url ?? '').isNotEmpty ? c.url!.getUrlWithoutDomain : null;

final mangaRepository = MangaRepository();
