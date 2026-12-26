import 'dart:async';

import 'package:collection/collection.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/listed_season.dart';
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
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/manga_identity.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/utils/pinyin.dart';

extension TitleFilters on QueryBuilder<Manga, Manga, QFilterCondition> {
  /// By a part of the name, for a Chinese one its pinyin too.
  QueryBuilder<Manga, Manga, QAfterFilterCondition> namedLike(String search) {
    final all = isar.mangas.where();
    final names = all.nameProperty().findAllSync();
    final ids = all.idProperty().findAllSync();
    final spelled = [
      for (final (i, name) in names.indexed)
        if (isSpelledLike(name ?? '', search)) ids[i],
    ];
    return group((q) {
      final named = q.nameContains(search, caseSensitive: false);
      return spelled.isEmpty
          ? named
          : named.or().anyOf(spelled, (q, id) => q.idEqualTo(id));
    });
  }

  /// Leaves out the local titles under the removed folders [removed].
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

  // One transaction, so two opens of the same title share a row.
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

  /// A source of several languages gives each the same links.
  Manga? findBySourceLinkAndItemType(
    String? source,
    String? lang,
    String link,
    ItemType itemType,
  ) {
    final found = isar.mangas
        .filter()
        .sourceEqualTo(source)
        .and()
        .linkEqualTo(link)
        .and()
        .itemTypeEqualTo(itemType)
        .findAllSync();
    return found.where((m) => m.lang == lang).firstOrNull ??
        found
            .where((m) => (lang ?? '').isEmpty || (m.lang ?? '').isEmpty)
            .firstOrNull;
  }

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

  Stream<List<int>> watchLibraryIdsByItemTypeAndSearch(
    ItemType itemType,
    String search, {
    Set<String> removedFolders = const {},
  }) => isar.mangas
      .filter()
      .favoriteEqualTo(true)
      .itemTypeEqualTo(itemType)
      .namedLike(search)
      .and()
      .outsideRemovedFolders(removedFolders)
      .idProperty()
      .live();

  /// Without the local tracker's titles, which are all it has to point at.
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
      .live();

  List<Manga> getFavorites() =>
      isar.mangas.where().favoriteEqualToAnyItemType(true).findAllSync();

  Stream<void> watchLazy() => dbWriteQueue.heard(isar.mangas.watchLazy());

  int countFavorites() =>
      isar.mangas.where().favoriteEqualToAnyItemType(true).countSync();

  /// No title in the library and no local one.
  bool isLibraryEmpty() =>
      countFavorites() == 0 &&
      isar.mangas
          .filter()
          .isLocalArchiveEqualTo(true)
          .and()
          .not()
          .sourceEqualTo(openedVideoSource)
          .isEmptySync();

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

  /// The library's titles from [source], by its id or, as a reinstall gives a
  /// new one, by its name and language.
  QueryBuilder<Manga, Manga, QAfterFilterCondition> _favoritesOf(
    Source source,
  ) => isar.mangas
      .where()
      .favoriteItemTypeEqualTo(true, source.itemType)
      .filter()
      .isLocalArchiveEqualTo(false)
      .group(
        (q) => q
            .sourceIdEqualTo(source.id)
            .or()
            .group(
              (q) => q
                  .sourceEqualTo(source.name, caseSensitive: false)
                  .langEqualTo(source.lang),
            ),
      );

  bool hasFavoritesOf(Source source) => _favoritesOf(source).isNotEmptySync();

  List<Manga> getFavoritesOf(Source source) =>
      _favoritesOf(source).findAllSync();

  /// Id and name alone: a row carries its cover too.
  Iterable<(int, String?)> favoriteNames(ItemType itemType) {
    final titles = isar.mangas.where().favoriteItemTypeEqualTo(true, itemType);
    return IterableZip<Object?>([
      titles.idProperty().findAllSync(),
      titles.nameProperty().findAllSync(),
    ]).map((row) => (row[0] as int, row[1] as String?));
  }

  List<Manga> getFavoritesByItemType(ItemType itemType) =>
      isar.mangas.where().favoriteItemTypeEqualTo(true, itemType).findAllSync();

  Future<void> setReleasePlan(int id, String? plan) =>
      _change(id, (manga) => manga.releasePlan = plan);

  Future<void> setSeasons(int id, List<ListedSeason> seasons) =>
      _change(id, (manga) => manga.seasons = ListedSeason.encode(seasons));

  /// Not stamped: ids are one device's, so no other hears of it.
  Future<void> setStandsFor(int id, int libraryId) => writeTransaction(() {
    final manga = isar.mangas.getSync(id);
    if (manga == null || manga.standsFor == libraryId) return;
    isar.mangas.putSync(manga..standsFor = libraryId);
  });

  /// The title [opened] stands for, while it is not in the library itself.
  Manga? stoodFor(Manga opened) =>
      opened.favorite == true || opened.standsFor == null
      ? null
      : findById(opened.standsFor!);

  /// The titles that stand for [id].
  Future<List<Manga>> standingFor(int id) => isar.mangas
      .filter()
      .standsForEqualTo(id)
      .not()
      .favoriteEqualTo(true)
      .findAll();

  Future<void> _change(int id, void Function(Manga manga) change) =>
      dbWriteQueue.run(
        () => isar.writeTxnSync(() {
          final manga = isar.mangas.getSync(id);
          if (manga == null) return;
          final before = (manga.releasePlan, manga.seasons);
          change(manga);
          if ((manga.releasePlan, manga.seasons) == before) return;
          isar.mangas.putSync(
            manga..updatedAt = DateTime.now().millisecondsSinceEpoch,
          );
        }),
      );

  Stream<List<Manga>> watchCalendarFavorites(ItemType itemType) => isar.mangas
      .where()
      .favoriteItemTypeEqualTo(true, itemType)
      .filter()
      .not()
      .isLocalArchiveEqualTo(true)
      .live();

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
      .live();

  Stream<List<Manga>> watchBySourceAndLang(String? source, String? lang) => isar
      .mangas
      .where()
      .sourceEqualTo(source)
      .filter()
      .langEqualTo(lang)
      .live();

  Stream<Manga?> watchById(int id) => dbWriteQueue
      .heard(isar.mangas.watchObjectLazy(id, fireImmediately: true))
      .asyncMap((_) => isar.mangas.get(id));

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
        ? base.live()
        : base
              .categoriesIsNotEmpty()
              .categoriesElementEqualTo(categoryId)
              .live();
  }

  // Imports are wiped. A title of a local folder keeps its reading progress.
  Future<void> removeFromLibrary(Manga manga) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      if (manga.isImported) {
        wipeManga(manga);
      } else {
        manga.favorite = false;
        manga.updatedAt = DateTime.now().millisecondsSinceEpoch;
        isar.mangas.putSync(manga);
      }
    });
  });

  /// Local ones take their chapters along: a sync in between sent none of them.
  Future<int> setInLibrary(List<int> ids, bool inLibrary) =>
      dbWriteQueue.run(() {
        final now = DateTime.now().millisecondsSinceEpoch;
        isar.writeTxnSync(() {
          final mangas = isar.mangas.getAllSync(ids).nonNulls.toList();
          for (final manga in mangas) {
            if (inLibrary && manga.isLocalArchive == true) {
              isar.chapters.putAllSync([
                for (final chapter
                    in isar.chapters
                        .where()
                        .mangaIdEqualToAnyIsRead(manga.id)
                        .findAllSync())
                  chapter..updatedAt = now,
              ]);
            }
            manga
              ..favorite = inLibrary
              ..updatedAt = now;
          }
          isar.mangas.putAllSync(mangas);
        });
        return now;
      });

  Future<void> putAll(List<Manga> mangas) =>
      dbWriteQueue.run(() => isar.writeTxn(() => isar.mangas.putAll(mangas)));

  // A local title joining takes its chapters: the scan never stamped them.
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

  /// Not dated as an edit, which would beat another device's newer one.
  /// Within the caller's write transaction. False for a title that is gone.
  bool markReadSync(int id, int time) {
    final manga = isar.mangas.getSync(id);
    if (manga == null) return false;
    isar.mangas.putSync(manga..lastRead = time);
    return true;
  }

  Future<void> delete(int id) => dbWriteQueue.run(
    () => isar.writeTxnSync(() {
      final manga = isar.mangas.getSync(id);
      if (manga != null) wipeManga(manga);
    }),
  );

  // For callers already inside a write transaction: this does not queue.
  int putSync(Manga manga) => isar.mangas.putSync(manga);

  void putAllSync(List<Manga> mangas) => isar.mangas.putAllSync(mangas);

  void clearSync() => isar.mangas.clearSync();

  Future<int> putAsync(Manga manga) => isar.mangas.put(manga);

  // For transactions too specific to name.
  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  Future<T> writeTransactionAsync<T>(
    Future<T> Function() body, {
    void Function()? afterCommit,
  }) => dbWriteQueue.run(() async {
    final result = await isar.writeTxn(body);
    // Publish ID redirects before another queued write can enqueue a stale ID.
    afterCommit?.call();
    return result;
  });

  /// Told of each title deleted, for what is kept of it beside the database.
  void Function(int id)? onDeleted;

  Future<void> wipeMangas(List<Manga> mangas) => dbWriteQueue.run(() {
    isar.writeTxnSync(() => mangas.forEach(wipeManga));
  });

  /// This device alone: another may have added one, unknown here.
  Future<void> forgetHere(List<Manga> mangas) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final manga in mangas) {
        deleteWithChildrenSync(manga.id!);
      }
    });
  });

  // Inside a write transaction. A sync host deletes the rest with the title.
  void wipeManga(Manga manga) {
    deleteWithChildrenSync(manga.id!);
    changedPartRepository.recordRemoval(
      ActionType.removeItem,
      manga.id,
      manga.clientId,
    );
  }

  // Records nothing for the sync. Inside a write transaction.
  void deleteWithChildrenSync(
    int id, {
    bool keepHistory = false,
    bool keepDownloads = false,
  }) {
    onDeleted?.call(id);
    if (!keepHistory) isar.historys.where().mangaIdEqualTo(id).deleteAllSync();
    isar.updates.where().mangaIdEqualTo(id).deleteAllSync();
    isar.tracks.where().mangaIdEqualToAnyItemType(id).deleteAllSync();
    final chapterIds = [
      for (final chapter in chapterRepository.getAllByMangaId(id)) chapter.id!,
    ];
    if (!keepDownloads) isar.downloads.deleteAllSync(chapterIds);
    isar.chapters.deleteAllSync(chapterIds);
    isar.mangas.deleteSync(id);
  }

  // The caller deletes the downloaded files first.
  Future<void> deleteLibrarySourceGroup(
    List<Manga> mangaList, {
    int? removeSourceId,
    bool keepHistory = false,
    bool keepDownloads = false,
  }) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final manga in mangaList) {
        deleteWithChildrenSync(
          manga.id!,
          keepHistory: keepHistory,
          keepDownloads: keepDownloads,
        );
        changedPartRepository.recordRemoval(
          ActionType.removeItem,
          manga.id,
          manga.clientId,
        );
      }
      if (removeSourceId != null) {
        isar.sources.deleteSync(removeSourceId);
      }
    });
  });
}

final mangaRepository = MangaRepository();
