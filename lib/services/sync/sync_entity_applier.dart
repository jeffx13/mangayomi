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
import 'dart:math';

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
import 'package:mangayomi/models/device_local_settings.dart';
import 'package:mangayomi/services/sync/sync_wire_types.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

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
  ///
  /// With [takeSettings] the incoming settings replace the local ones even
  /// when older.
  ///
  /// A row of ours that another device has under another id takes that id with
  /// the incoming version, and keeps its own when ours is the one that stays:
  /// all devices then settle on the same. With [takeIds], for a sync that
  /// sends nothing, it takes the id either way: the host knows no other.
  Future<bool> apply(
    Map<String, dynamic> response, {
    Map<String, List<Map<String, dynamic>>>? waiting,
    bool takeSettings = false,
    bool takeIds = false,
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
      // Rows of ours that match what another device uploaded under another
      // id: they take the host's, or they would go up as duplicates from now
      // on.
      void remap(String key, void Function(int from, int to) take) =>
          (response[key] as Map?)?.forEach(
            (from, to) => take(int.parse(from as String), to as int),
          );
      remap('categoryClientIdRemap', _takeCategoryId);
      remap('mangaClientIdRemap', _takeMangaId);
      remap('chapterClientIdRemap', _takeChapterId);
      remap('wordClientIdRemap', _takeWordId);

      final categoryAliases = <int, int>{};
      for (final row in (response['categories'] as List? ?? [])) {
        _applyCategory(row as Map<String, dynamic>, categoryAliases, takeIds);
      }
      for (final row in (response['manga'] as List? ?? [])) {
        _applyManga(row as Map<String, dynamic>, categoryAliases, takeIds);
      }
      final listed = <int, List<LocalChapterRow>>{};
      applyOrWait('chapters', (row) => _applyChapter(row, listed, takeIds));
      applyOrWait('tracks', _applyTrack);
      applyOrWait('histories', _applyHistory);
      applyOrWait('updates', (row) => _applyUpdate(row, listed));
      for (final row in (response['words'] as List? ?? [])) {
        _applyWord(row as Map<String, dynamic>);
      }
      if (response['settings'] != null) {
        settingsChanged = _applySettings(
          response['settings'] as Map<String, dynamic>,
          evenOlder: takeSettings,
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

  void _takeCategoryId(int from, int to) {
    final category = categoryRepository.getByClientId(from);
    if (category == null || categoryRepository.getByClientId(to) != null) {
      return;
    }
    categoryRepository.putSync(category..clientId = to);
  }

  void _takeMangaId(int from, int to) {
    final manga = mangaRepository.getByClientId(from);
    if (manga != null) mangaRepository.putSync(manga..clientId = to);
  }

  void _takeChapterId(int from, int to) {
    final chapter = chapterRepository.getByClientId(from);
    if (chapter == null) return;
    // An older host takes a book's next volume, whose sections have the same
    // ids, for the one it knows.
    final holder = chapterRepository.getByClientId(to);
    if (holder != null &&
        !mayBeOneFile(holder.archivePath ?? '', chapter.archivePath ?? '')) {
      return;
    }
    chapterRepository.putSync(chapter..clientId = to);
  }

  void _takeWordId(int from, int to) {
    final word = vocabularyRepository.getByClientId(from);
    if (word == null || vocabularyRepository.getByClientId(to) != null) return;
    vocabularyRepository.putSync(word..clientId = to);
  }

  // [aliases] maps an id a category has at the host to the one it has here: a
  // title that references either keeps the category.
  void _applyCategory(
    Map<String, dynamic> wire,
    Map<int, int> aliases,
    bool takeIds,
  ) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final name = wire['name'] as String;
    final forItemType = itemTypeFromWire(wire['forItemType'] as String);
    // A category of that name made here before the first sync is the same one.
    final existing =
        categoryRepository.getByClientId(clientId) ??
        categoryRepository
            .getByItemType(forItemType)
            .where((c) => c.name == name)
            .firstOrNull;
    // A host may hold it twice, once from each device. All settle on the
    // lower id: taking each other's, two devices would swap them for good.
    final previous = existing?.clientId;
    final id = previous == null || takeIds ? clientId : min(previous, clientId);
    if (previous != null && previous != clientId) {
      aliases[id == previous ? clientId : previous] = id;
    }
    final newer = existing == null || (existing.updatedAt ?? 0) < incoming;
    if (!newer && id == previous) return;
    final category =
        existing ?? Category(name: '', forItemType: ItemType.manga);
    if (newer) {
      category
        ..name = name
        ..forItemType = forItemType
        ..pos = wire['pos'] as int?
        ..hide = wire['hide'] as bool?
        ..shouldUpdate = wire['shouldUpdate'] as bool?;
    }
    categoryRepository.putSync(
      category
        ..clientId = id
        // What the host lacks under this id goes up again.
        ..updatedAt = newer && id == clientId
            ? incoming
            : DateTime.now().millisecondsSinceEpoch,
    );
  }

  void _applyManga(
    Map<String, dynamic> wire,
    Map<int, int> categoryAliases,
    bool takeIds,
  ) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    var existing = mangaRepository.getByClientId(clientId);
    final link = wire['link'] as String? ?? '';
    final itemType = itemTypeFromWire(wire['itemType'] as String);
    final isLocal = wire['isLocalArchive'] == true && wire['source'] == 'local';
    if (isLocal) {
      // A title of the local folders is the same one on any device that has
      // it, whatever the folder is called there: matched by its path inside
      // the folder, unless that device has two of that path.
      if (existing == null) {
        final rows = mangaRepository.getLocalByItemType(itemType);
        final match = wire['localKey'] == ''
            ? link
            : matchLocalTitle(link, [for (final m in rows) m.link ?? '']);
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
    final now = DateTime.now().millisecondsSinceEpoch;
    final older = existing != null && (existing.updatedAt ?? 0) >= incoming;
    if (existing != null) {
      final met = existing.clientId != clientId;
      final ours = existing.favorite == true;
      // Of a title both devices added before they met, the one in a library
      // wins: opening it on the other does not take it out.
      final rescued = met && ours != (wire['favorite'] == true);
      if (rescued ? ours : older) {
        if (met && takeIds) existing.clientId = clientId;
        if (rescued) existing.updatedAt = now;
        if (met) mangaRepository.putSync(existing);
        return;
      }
    }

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
      ..updatedAt = older ? now : incoming;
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

  /// The chapters of [manga], read once per page into [listed]: asked of the
  /// database for every new row, a title with thousands took the better part
  /// of a second.
  List<LocalChapterRow> _chaptersOf(
    Manga manga,
    Map<int, List<LocalChapterRow>> listed,
  ) => listed[manga.id!] ??= [
    for (final c in chapterRepository.getAllByMangaId(manga.id)) _listed(c),
  ];

  static LocalChapterRow _listed(Chapter c) => (
    id: c.id!,
    path: c.archivePath ?? '',
    url: c.url ?? '',
    name: c.name ?? '',
  );

  /// False when its manga isn't here (yet).
  bool _applyChapter(
    Map<String, dynamic> wire,
    Map<int, List<LocalChapterRow>> listed,
    bool takeIds,
  ) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    if (mangaLocal == null) return false;

    final url = wire['url'] as String? ?? '';
    final archivePath = wire['archivePath'] as String? ?? '';
    final holder = chapterRepository.getByClientId(clientId);
    // Another volume's section has the id here: see [_takeChapterId].
    final taken =
        holder != null && !mayBeOneFile(holder.archivePath ?? '', archivePath);
    var existing = taken ? null : holder;
    final name = wire['name'] as String? ?? '';
    if (existing == null) {
      final rows = _chaptersOf(mangaLocal, listed);
      final id = mangaLocal.isLocalArchive == true
          // The volumes of one title repeat their section ids: a chapter is
          // its file's path inside the folder and its section.
          ? matchLocalChapter(rows, path: archivePath, url: url, name: name)
          : url.isNotEmpty
          ? rows.where((r) => r.url == url).firstOrNull?.id
          // Chapters of a local folder have no url, and two devices that scan
          // the same folder each made their own rows: adopt the one of that
          // name.
          : matchLocalChapter(rows, path: '', url: '', name: name);
      if (id != null) existing = chapterRepository.findByIdSync(id);
    }
    // Highlights made on either device are both kept, whichever row is newer.
    // A row without the field (from a host or server before 0.9.108, or a
    // list too long to send) says nothing about them, so ours stay as they
    // are.
    final hasNotes = wire.containsKey('annotations');
    final remoteNotes = wire['annotations'] as String?;
    // What was done with the chapter on one device counts over a newer row
    // from one that only lists it.
    final theirsUntouched = isChapterUntouched(
      isRead: wire['isRead'] as bool?,
      isBookmarked: wire['isBookmarked'] as bool?,
      lastPageRead: wire['lastPageRead'] as String?,
      position: wire['position'] as String?,
      annotations: remoteNotes,
    );
    final oursUntouched =
        existing == null ||
        isChapterUntouched(
          isRead: existing.isRead,
          isBookmarked: existing.isBookmarked,
          lastPageRead: existing.lastPageRead,
          // Not what the row says nothing about: sent back for that, it would
          // go round between two devices for good.
          position: wire.containsKey('position') ? existing.position : null,
          annotations: hasNotes ? existing.annotations : null,
        );
    final now = DateTime.now().millisecondsSinceEpoch;
    final duration = (wire['duration'] as int?)?.toString();
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) {
      final merged = mergeAnnotations(existing.annotations, remoteNotes);
      final takesMarks = oursUntouched && !theirsUntouched;
      final changed = takesMarks || !identical(merged, existing.annotations);
      final takesId = takeIds && !taken && existing.clientId != clientId;
      if (!changed && !takesId) return true;
      if (takesMarks) {
        existing
          ..isRead = wire['isRead'] as bool? ?? false
          ..isBookmarked = wire['isBookmarked'] as bool? ?? false
          ..lastPageRead = wire['lastPageRead'] as String? ?? ''
          ..position = wire['position'] as String?
          ..duration = (existing.duration ?? '').isEmpty
              ? duration
              : existing.duration;
      }
      if (takesId) existing.clientId = clientId;
      // Newer than both, so what was merged is uploaded again.
      if (changed) {
        existing
          ..annotations = merged
          ..updatedAt = now;
      }
      chapterRepository.putSync(existing);
      return true;
    }

    final keepsMarks = theirsUntouched && !oursUntouched;
    final was = existing == null ? null : _listed(existing);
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
      ..clientId = taken ? chapter.clientId ?? generateClientId() : clientId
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
      ..duration = duration ?? (keepsMarks ? chapter.duration : null)
      ..annotations = annotations
      ..number = wire.containsKey('number')
          ? (wire['number'] as num?)?.toDouble()
          : chapter.number
      ..isExtra = wire['isExtra'] as bool? ?? chapter.isExtra ?? false
      ..manga.value = mangaLocal
      // Ours added to theirs: newer than both, so it's uploaded again.
      ..updatedAt =
          !keepsMarks && (!hasNotes || identical(annotations, remoteNotes))
          ? incoming
          : now;
    if (!keepsMarks) {
      chapter
        ..isRead = wire['isRead'] as bool? ?? false
        ..isBookmarked = wire['isBookmarked'] as bool? ?? false
        ..lastPageRead = wire['lastPageRead'] as String? ?? ''
        ..position = position;
    }
    chapterRepository.putSync(chapter);
    chapter.manga.saveSync();
    final row = _listed(chapter);
    if (row != was) {
      final rows = listed[mangaLocal.id!];
      if (was != null) rows?.remove(was);
      rows?.add(row);
    }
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

  bool _applyUpdate(
    Map<String, dynamic> wire,
    Map<int, List<LocalChapterRow>> listed,
  ) {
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
    final chapterId = _chaptersOf(
      mangaLocal,
      listed,
    ).where((c) => c.name == update.chapterName).firstOrNull?.id;
    final chapterLocal = chapterId == null
        ? null
        : chapterRepository.findByIdSync(chapterId);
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
    final clientId = wire['clientId'] as int;
    final word = wire['word'] as String;
    final sentence = wire['sentence'] as String? ?? '';
    // Saved on two devices it is one word, with the lower id on both, as for
    // a category.
    final existing =
        vocabularyRepository.getByClientId(clientId) ??
        vocabularyRepository.find(word, sentence);
    final previous = existing?.clientId;
    final id = previous == null ? clientId : min(previous, clientId);
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) {
      if (id != previous) {
        vocabularyRepository.putSync(existing..clientId = id);
      }
      return;
    }
    vocabularyRepository.putSync(
      (existing ?? VocabularyWord(word: ''))
        ..clientId = id
        ..word = word
        ..base = wire['base'] as String?
        ..lang = wire['lang'] as String? ?? ''
        ..reading = wire['reading'] as String?
        ..meaning = wire['meaning'] as String? ?? ''
        ..sentence = sentence
        ..bookTitle = wire['bookTitle'] as String? ?? ''
        ..source = wire['source'] as String?
        ..link = wire['link'] as String?
        ..chapterUrl = wire['chapterUrl'] as String?
        ..archivePath = wire['archivePath'] as String?
        ..cfi = wire['cfi'] as String?
        ..createdAt = (wire['createdAt'] as num?)?.toInt() ?? incoming
        ..updatedAt = incoming,
    );
  }

  /// Returns true if the incoming settings were newer than the local copy,
  /// or taken [evenOlder], and therefore actually applied.
  bool _applySettings(Map<String, dynamic> wire, {required bool evenOlder}) {
    final incomingUpdatedAt = wire['updatedAt'] as int;
    final oldSettings = settingsRepository.current;
    if (!evenOlder && (oldSettings.updatedAt ?? 0) >= incomingUpdatedAt) {
      return false;
    }
    final settings = Settings.fromJson({
      // Missing there: never set, or a setting the sender's app does not have.
      ...oldSettings.toJson(),
      ...Map<String, dynamic>.from(wire['data'] as Map),
      'updatedAt': incomingUpdatedAt,
    });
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
