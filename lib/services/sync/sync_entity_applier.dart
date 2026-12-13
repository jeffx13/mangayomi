// Applying a sync response's pulled entities to local storage. Additive
// only: a row absent from a page never means "delete this", only
// `tombstones` does. Order matters - categories before manga (manga's
// category links reference them), manga before chapters/tracks/histories/
// updates (they all reference a manga by clientId).
//
// Deliberately knows nothing about theme/locale/app-state providers: it
// reports whether incoming settings were actually applied (a wire payload
// can arrive even when the local copy is already newer) and leaves it to
// the caller - which already deals in Riverpod state - to decide what to
// invalidate.
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/services/sync/device_local_settings.dart';
import 'package:mangayomi/services/sync/sync_wire_types.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

class SyncEntityApplier {
  const SyncEntityApplier();

  /// Applies one page of a sync response in a single transaction.
  ///
  /// Returns true if incoming settings were actually written (i.e. they
  /// were newer than the local copy), so the caller can invalidate whatever
  /// depends on them.
  ///
  /// A row whose manga or chapter hasn't arrived yet waits in [waiting] and
  /// is retried with the next page, since the hub pages each kind separately.
  Future<bool> apply(
    Map<String, dynamic> response, {
    Map<String, List<Map<String, dynamic>>>? waiting,
  }) async {
    var settingsChanged = false;
    List<Map<String, dynamic>> rowsOf(String key) => [
      ...?waiting?.remove(key),
      for (final row in (response[key] as List? ?? []))
        row as Map<String, dynamic>,
    ];
    void applyOrWait(String key, bool Function(Map<String, dynamic>) apply) {
      for (final row in rowsOf(key)) {
        if (!apply(row)) waiting?.putIfAbsent(key, () => []).add(row);
      }
    }

    final tombstoned = response['tombstones'] as Map<String, dynamic>?;
    if (tombstoned != null) await _deleteDownloadedFilesOf(tombstoned);
    // One synchronous transaction per page, queued behind other writes: no
    // event-loop turn lets anything overlap it.
    await mangaRepository.writeTransaction(() {
      final remaps = _MangaChapterRemaps(
        manga: (response['mangaClientIdRemap'] as Map?)?.map(
          (k, v) => MapEntry(int.parse(k as String), v as int),
        ),
        chapter: (response['chapterClientIdRemap'] as Map?)?.map(
          (k, v) => MapEntry(int.parse(k as String), v as int),
        ),
      );
      if (remaps.manga != null) _applyMangaRemap(remaps.manga!);
      if (remaps.chapter != null) _applyChapterRemap(remaps.chapter!);

      final categoryAliases = <int, int>{};
      for (final row in (response['categories'] as List? ?? [])) {
        _applyCategory(row as Map<String, dynamic>, categoryAliases);
      }
      for (final row in (response['manga'] as List? ?? [])) {
        _applyManga(row as Map<String, dynamic>, categoryAliases);
      }
      applyOrWait('chapters', _applyChapter);
      applyOrWait('tracks', _applyTrack);
      applyOrWait('histories', _applyHistory);
      applyOrWait('updates', _applyUpdate);
      for (final row in (response['words'] as List? ?? [])) {
        _applyWord(row as Map<String, dynamic>);
      }
      if (response['settings'] != null) {
        settingsChanged = _applySettings(
          response['settings'] as Map<String, dynamic>,
        );
      }

      final tombstones = response['tombstones'] as Map<String, dynamic>?;
      if (tombstones != null) _applyTombstones(tombstones);
    });
    return settingsChanged;
  }

  // The files of downloads whose chapter, or whole title, another device
  // deleted; the rows go in the same apply, and the files cannot.
  Future<void> _deleteDownloadedFilesOf(Map<String, dynamic> tombstones) async {
    final chapters = <Chapter>[
      for (final id in (tombstones['chapters'] as List? ?? []))
        ?chapterRepository.getByClientId(id as int),
    ];
    for (final id in (tombstones['manga'] as List? ?? [])) {
      final manga = mangaRepository.getByClientId(id as int);
      if (manga != null) {
        chapters.addAll(chapterRepository.getAllByMangaId(manga.id));
      }
    }
    for (final chapter in chapters) {
      if (downloadRepository.getById(chapter.id!) == null) continue;
      chapter.manga.value = mangaRepository.findById(chapter.mangaId!);
      // Files that cannot be reached must not hold back the rows' deletion.
      try {
        await chapter.deleteDownloadedFiles();
      } catch (error, stack) {
        recordError(error, stack: stack, source: 'sync_apply');
      }
    }
  }

  // A manga upload matched a title another device already established under
  // a different clientId. Adopt the server's canonical id locally so this
  // device stops uploading it as a new duplicate every sync from now on.
  void _applyMangaRemap(Map<int, int> remap) {
    for (final entry in remap.entries) {
      final manga = mangaRepository.getByClientId(entry.key);
      if (manga != null) {
        manga.clientId = entry.value;
        mangaRepository.putSync(manga);
      }
    }
  }

  void _applyChapterRemap(Map<int, int> remap) {
    for (final entry in remap.entries) {
      final chapter = chapterRepository.getByClientId(entry.key);
      if (chapter != null) {
        chapter.clientId = entry.value;
        chapterRepository.putSync(chapter);
      }
    }
  }

  // [aliases] maps the clientId a category had here before the hub's one
  // replaced it to that one: a title that references either keeps the
  // category.
  void _applyCategory(Map<String, dynamic> wire, Map<int, int> aliases) {
    final incoming = wire['updatedAt'] as int;
    final name = wire['name'] as String;
    final forItemType = itemTypeFromWire(wire['forItemType'] as String);
    // A category of that name made here before the first sync is the same one.
    final existing =
        categoryRepository.getByClientId(wire['clientId'] as int) ??
        categoryRepository
            .getByItemType(forItemType)
            .where((c) => c.name == name)
            .firstOrNull;
    final previous = existing?.clientId;
    if (previous != null && previous != wire['clientId']) {
      aliases[previous] = wire['clientId'] as int;
    }
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) {
      if (previous != wire['clientId']) {
        // Not older, but the same category: it takes the hub's id, and goes
        // up again under it.
        categoryRepository.putSync(
          existing
            ..clientId = wire['clientId'] as int
            ..updatedAt = DateTime.now().millisecondsSinceEpoch,
        );
      }
      return;
    }
    final category =
        existing ?? Category(name: '', forItemType: ItemType.manga);
    category
      ..clientId = wire['clientId'] as int
      ..name = name
      ..forItemType = forItemType
      ..pos = wire['pos'] as int?
      ..hide = wire['hide'] as bool?
      ..shouldUpdate = wire['shouldUpdate'] as bool?
      ..updatedAt = incoming;
    categoryRepository.putSync(category);
  }

  void _applyManga(Map<String, dynamic> wire, Map<int, int> categoryAliases) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    var existing = mangaRepository.getByClientId(clientId);
    final link = wire['link'] as String? ?? '';
    final itemType = itemTypeFromWire(wire['itemType'] as String);
    final isLocal = wire['isLocalArchive'] == true && wire['source'] == 'local';
    if (isLocal) {
      // A title of the local folders is the same one on any device that has
      // it, whatever the folder is called there: matched by its path inside
      // the folder.
      if (existing == null) {
        final rows = mangaRepository.getLocalByItemType(itemType);
        final match = matchLocalTitle(link, [
          for (final m in rows) m.link ?? '',
        ]);
        existing = rows.where((m) => m.link == match).firstOrNull;
      }
      // Nothing of a title outside the library is worth a row of its own.
      if (existing == null && wire['favorite'] != true) return;
    } else if (existing == null && link.isNotEmpty) {
      // Not known by clientId yet: this device may have added the same title
      // on its own before ever syncing. Fall back to a natural-key match so it
      // adopts that row instead of creating a duplicate. Links are paths that
      // different sources share, so the source counts too.
      existing = mangaRepository.findBySourceLinkAndItemType(
        wire['source'] as String?,
        wire['lang'] as String?,
        link,
        itemType,
      );
    }
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) return;

    final categoryClientIds = (wire['categoryClientIds'] as List?)?.cast<int>();
    final localCategoryIds = categoryClientIds
        ?.map((id) => _categoryByClientId(id, categoryAliases)?.id)
        .nonNulls
        .toSet()
        .toList();

    final manga =
        existing ??
        Manga(
          source: null,
          author: null,
          artist: null,
          genre: null,
          imageUrl: null,
          lang: null,
          link: null,
          name: null,
          status: Status.unknown,
          description: null,
          sourceId: null,
        );
    // The wire carries no sourceId: ids differ per device, so a pulled title
    // is bound by name and lang (getSource), and a changed source unbinds.
    if (manga.source != wire['source'] || manga.lang != wire['lang']) {
      manga.sourceId = null;
    }
    // A missing field takes the model's default, since screens read some of
    // them without checks (another app may send only the fields it knows).
    manga
      ..clientId = clientId
      ..source = wire['source'] as String?
      // A local title keeps the path it has on this device.
      ..link = isLocal && existing != null && isLocalTitle(existing)
          ? existing.link
          : wire['link'] as String?
      ..itemType = itemType
      ..name = wire['name'] as String?
      ..imageUrl = wire['imageUrl'] as String?
      ..description = wire['description'] as String?
      ..author = wire['author'] as String?
      ..artist = wire['artist'] as String?
      ..status = statusFromWire(wire['status'] as String?)
      ..genre = (wire['genre'] as List?)?.cast<String>() ?? []
      ..lang = wire['lang'] as String?
      ..lastUpdate = wire['lastUpdate'] as int?
      ..favorite = wire['favorite'] as bool? ?? false
      ..dateAdded = wire['dateAdded'] as int?
      ..lastRead = wire['lastRead'] as int? ?? 0
      ..isLocalArchive = wire['isLocalArchive'] as bool? ?? false
      ..customCoverFromTracker = wire['customCoverFromTracker'] as String?
      ..smartUpdateDays = wire['smartUpdateDays'] as int?
      ..updatedAt = incoming;
    if (localCategoryIds != null) manga.categories = localCategoryIds;
    mangaRepository.putSync(manga);
  }

  Category? _categoryByClientId(int clientId, Map<int, int> aliases) {
    var id = clientId;
    for (var hops = 0; hops <= aliases.length; hops++) {
      final category = categoryRepository.getByClientId(id);
      if (category != null) return category;
      final next = aliases[id];
      if (next == null) return null;
      id = next;
    }
    return null;
  }

  /// False when its manga isn't here (yet).
  bool _applyChapter(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    if (mangaLocal == null) return false;

    var existing = chapterRepository.getByClientId(clientId);
    final url = wire['url'] as String? ?? '';
    final archivePath = wire['archivePath'] as String? ?? '';
    if (existing == null && mangaLocal.isLocalArchive == true) {
      // The volumes of one title repeat their section ids: a chapter is its
      // file's path inside the folder and its section.
      final rows = chapterRepository.getAllByMangaId(mangaLocal.id);
      final id = matchLocalChapter(
        [
          for (final c in rows)
            (
              id: c.id!,
              path: c.archivePath ?? '',
              url: c.url ?? '',
              name: c.name ?? '',
            ),
        ],
        path: archivePath,
        url: url,
        name: wire['name'] as String? ?? '',
      );
      existing = rows.where((c) => c.id == id).firstOrNull;
    } else if (url.isNotEmpty) {
      existing ??= chapterRepository.findByUrlAndMangaId(url, mangaLocal.id!);
    } else {
      // Chapters of a local folder have no url, and two devices that scan
      // the same folder each made their own rows: adopt the one of that name.
      existing ??= uniqueChapterNamed(
        chapterRepository.getAllByMangaId(mangaLocal.id),
        wire['name'] as String?,
        urlless: true,
      );
    }
    // Highlights made on either device are both kept, whichever row is newer.
    // A row without the field (from a host or server before 0.9.108, or a
    // list too long to send) says nothing about them, so ours stay as they
    // are.
    final hasNotes = wire.containsKey('annotations');
    final remoteNotes = wire['annotations'] as String?;
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) {
      final merged = mergeAnnotations(existing.annotations, remoteNotes);
      if (!identical(merged, existing.annotations)) {
        // Newer than both, so the merged list is uploaded again.
        chapterRepository.putSync(
          existing
            ..annotations = merged
            ..updatedAt = DateTime.now().millisecondsSinceEpoch,
        );
      }
      return true;
    }

    final chapter =
        existing ??
        Chapter(mangaId: mangaLocal.id, name: wire['name'] as String?);
    // A row from an app before 0.9.108 has neither, so keep ours.
    final position = wire.containsKey('position')
        ? wire['position'] as String?
        : chapter.position;
    final annotations = hasNotes
        ? mergeAnnotations(remoteNotes, chapter.annotations)
        : chapter.annotations;
    chapter
      ..clientId = clientId
      ..mangaId = mangaLocal.id
      ..name = wire['name'] as String?
      // A book already found on this device keeps its path.
      ..archivePath = (chapter.archivePath ?? '').isEmpty
          ? archivePath
          : chapter.archivePath
      ..url = wire['url'] as String? ?? ''
      ..scanlator = wire['scanlator'] as String? ?? ''
      ..dateUpload = (wire['dateUpload'] as int?)?.toString() ?? ''
      ..isFiller = wire['isFiller'] as bool? ?? false
      ..thumbnailUrl = wire['thumbnailUrl'] as String?
      ..description = wire['description'] as String?
      ..downloadSize = (wire['downloadSize'] as int?)?.toString()
      ..duration = (wire['duration'] as int?)?.toString()
      ..isRead = wire['isRead'] as bool? ?? false
      ..isBookmarked = wire['isBookmarked'] as bool? ?? false
      ..lastPageRead = wire['lastPageRead'] as String? ?? ''
      ..position = position
      ..annotations = annotations
      ..number = wire.containsKey('number')
          ? (wire['number'] as num?)?.toDouble()
          : chapter.number
      ..isExtra = wire['isExtra'] as bool? ?? chapter.isExtra ?? false
      ..manga.value = mangaLocal
      // Ours added to theirs: newer than both, so it's uploaded again.
      ..updatedAt = !hasNotes || identical(annotations, remoteNotes)
          ? incoming
          : DateTime.now().millisecondsSinceEpoch;
    chapterRepository.putSync(chapter);
    chapter.manga.saveSync();
    return true;
  }

  bool _applyTrack(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    if (mangaLocal == null) return false;

    var existing = trackRepository.getByClientId(clientId);
    existing ??= trackRepository.findBySyncIdAndMangaId(
      wire['syncId'] as int?,
      mangaLocal.id,
    );
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) return true;

    final track =
        existing ??
        Track(status: trackStatusFromWire(wire['status'] as String?));
    track
      ..clientId = clientId
      ..mangaId = mangaLocal.id
      ..syncId = wire['syncId'] as int?
      ..mediaId = wire['mediaId'] as int?
      ..libraryId = wire['libraryId'] as int?
      ..title = wire['title'] as String?
      ..lastChapterRead = wire['lastChapterRead'] as int?
      ..totalChapter = wire['totalChapter'] as int?
      ..score = wire['score'] as int?
      ..status = trackStatusFromWire(wire['status'] as String?)
      ..startedReadingDate = wire['startedReadingDate'] as int?
      ..finishedReadingDate = wire['finishedReadingDate'] as int?
      ..trackingUrl = wire['trackingUrl'] as String?
      ..itemType = itemTypeFromWire(wire['itemType'] as String)
      ..updatedAt = incoming;
    trackRepository.putSync(track);
    return true;
  }

  bool _applyHistory(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    final chapterLocal = chapterRepository.getByClientId(
      wire['chapterClientId'] as int,
    );
    if (mangaLocal == null || chapterLocal == null) return false;

    var existing = historyRepository.getByClientId(clientId);
    // The app keeps one history row per title, so another device's row for a
    // different episode replaces it rather than adding a second.
    existing ??= historyRepository.findFirstByMangaId(mangaLocal.id);
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) return true;

    final history =
        existing ??
        History(
          itemType: itemTypeFromWire(wire['itemType'] as String),
          chapterId: chapterLocal.id,
          mangaId: mangaLocal.id,
          date: null,
        );
    history
      ..clientId = clientId
      ..mangaId = mangaLocal.id
      ..chapterId = chapterLocal.id
      ..itemType = itemTypeFromWire(wire['itemType'] as String)
      // History groups and sorts by date, and can't read an empty one.
      ..date = ((wire['date'] as int?) ?? incoming).toString()
      ..readingTimeSeconds = wire['readingTimeSeconds'] as int?
      ..chapter.value = chapterLocal
      ..updatedAt = incoming;
    historyRepository.putSync(history);
    history.chapter.saveSync();
    for (final other in historyRepository.findAllByMangaId(mangaLocal.id!)) {
      if (other.id != history.id) historyRepository.deleteSync(other.id!);
    }
    return true;
  }

  bool _applyUpdate(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    if (mangaLocal == null) return false;

    var existing = updateRepository.getByClientId(clientId);
    existing ??= updateRepository.findByMangaIdAndChapterName(
      mangaLocal.id,
      wire['chapterName'] as String?,
    );
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) return true;

    final update =
        existing ??
        Update(
          mangaId: mangaLocal.id,
          chapterName: wire['chapterName'] as String?,
          date: null,
        );
    update
      ..clientId = clientId
      ..mangaId = mangaLocal.id
      ..chapterName = wire['chapterName'] as String?
      ..date = ((wire['date'] as int?) ?? incoming).toString()
      ..updatedAt = incoming;
    final chapterLocal = chapterRepository.findByMangaIdAndName(
      mangaLocal.id,
      update.chapterName,
    );
    if (chapterLocal == null) {
      updateRepository.putSync(update);
    } else {
      updateRepository.putSync(update..chapter.value = chapterLocal);
      update.chapter.saveSync();
    }
    return true;
  }

  void _applyWord(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final existing = vocabularyRepository.getByClientId(
      wire['clientId'] as int,
    );
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) return;
    vocabularyRepository.putSync(
      (existing ?? VocabularyWord(word: ''))
        ..clientId = wire['clientId'] as int
        ..word = wire['word'] as String
        ..base = wire['base'] as String?
        ..lang = wire['lang'] as String? ?? ''
        ..reading = wire['reading'] as String?
        ..meaning = wire['meaning'] as String? ?? ''
        ..sentence = wire['sentence'] as String? ?? ''
        ..bookTitle = wire['bookTitle'] as String? ?? ''
        ..source = wire['source'] as String?
        ..link = wire['link'] as String?
        ..chapterUrl = wire['chapterUrl'] as String?
        ..cfi = wire['cfi'] as String?
        ..createdAt = (wire['createdAt'] as num?)?.toInt() ?? incoming
        ..updatedAt = incoming,
    );
  }

  /// Returns true if the incoming settings were newer than the local copy
  /// and therefore actually applied.
  bool _applySettings(Map<String, dynamic> wire) {
    final incomingUpdatedAt = wire['updatedAt'] as int;
    final oldSettings = settingsRepository.current;
    if ((oldSettings.updatedAt ?? 0) >= incomingUpdatedAt) return false;
    final data = Map<String, dynamic>.from(wire['data'] as Map);
    data['updatedAt'] = incomingUpdatedAt;
    final settings = Settings.fromJson(data);
    settingsRepository.putSync(
      keepLocalSettings(settings, oldSettings, syncLocalSettingsKeys)
        ..cookiesList = oldSettings.cookiesList,
    );
    return true;
  }

  // Deleted on the server by another device (or an admin). Deletes the same
  // row locally too, straight through the collection - no need to record
  // this back into ChangedPart, it's not this device's outgoing change.
  void _applyTombstones(Map<String, dynamic> tombstones) {
    for (final clientId in (tombstones['categories'] as List? ?? [])) {
      final row = categoryRepository.getByClientId(clientId as int);
      if (row == null) continue;
      // Not this device's own change, so no stamp: nothing goes back up.
      categoryRepository.unassignSync(row.id!);
      categoryRepository.deleteSync(row.id!);
    }
    for (final clientId in (tombstones['manga'] as List? ?? [])) {
      final row = mangaRepository.getByClientId(clientId as int);
      if (row != null) mangaRepository.deleteWithChildrenSync(row.id!);
    }
    for (final clientId in (tombstones['chapters'] as List? ?? [])) {
      final row = chapterRepository.getByClientId(clientId as int);
      if (row == null) continue;
      downloadRepository.deleteSync(row.id!);
      chapterRepository.deleteSync(row.id!);
    }
    for (final clientId in (tombstones['tracks'] as List? ?? [])) {
      final row = trackRepository.getByClientId(clientId as int);
      if (row != null) trackRepository.deleteSync(row.id!);
    }
    for (final clientId in (tombstones['histories'] as List? ?? [])) {
      final row = historyRepository.getByClientId(clientId as int);
      if (row != null) historyRepository.deleteSync(row.id!);
    }
    for (final clientId in (tombstones['updates'] as List? ?? [])) {
      final row = updateRepository.getByClientId(clientId as int);
      if (row != null) updateRepository.deleteSync(row.id!);
    }
    for (final clientId in (tombstones['words'] as List? ?? [])) {
      final row = vocabularyRepository.getByClientId(clientId as int);
      if (row != null) vocabularyRepository.deleteSync(row.id!);
    }
  }
}

class _MangaChapterRemaps {
  final Map<int, int>? manga;
  final Map<int, int>? chapter;
  _MangaChapterRemaps({this.manga, this.chapter});
}

/// The only chapter of [chapters] called [name], or null when none or several
/// are. With [urlless] only chapters without a url count.
Chapter? uniqueChapterNamed(
  Iterable<Chapter> chapters,
  String? name, {
  bool urlless = false,
}) {
  if (name == null || name.isEmpty) return null;
  final named = chapters
      .where((c) => c.name == name && (!urlless || (c.url ?? '').isEmpty))
      .take(2)
      .toList();
  return named.length == 1 ? named.single : null;
}
