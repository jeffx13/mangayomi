// Gathering local changes for an upload, and clearing them once a sync
// confirms they were applied. The mirror direction of SyncEntityApplier:
// local rows -> wire, instead of wire -> local rows.
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/sync/sync_wire_types.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

// Local reader-only settings that make no sense on another device (paths,
// device-specific proxy/JRE locations, and lists keyed by this device's own
// title, chapter or category ids). Stripped before upload, and preserved (not
// overwritten) when applying a pulled settings blob - see
// SyncEntityApplier._preserveDeviceLocalSettings.
const _deviceLocalSettingsKeys = {
  'localFolders',
  'namedLocalFolders',
  'downloadLocalFolderName',
  'downloadLocation',
  'askDownloadDestination',
  'androidProxyServer',
  'jrePath',
  'extensionServerPath',
  'updatesLastSeenAt',
  'libraryLastCategoryIdMangas',
  'libraryLastCategoryIdAnime',
  'libraryLastCategoryIdNovel',
  'sortChapterList',
  'chapterFilterDownloadedList',
  'chapterFilterUnreadList',
  'chapterFilterBookmarkedList',
  'chapterPageIndexList',
  'updateErrorsList',
  'personalReaderModeList',
  'downloadQueueOrder',
  'filterScanlatorList',
  'personalPageModeList',
  'autoScrollPages',
  'chapterNumberDisplayMangaIds',
  'downloadNewChaptersCategories',
  'downloadNewChaptersExcludedCategories',
  // Window fullscreen on a computer, landscape on a phone.
  'fullScreenPlayer',
  // Each device indexes its own book files.
  'booksLibraryVersion',
  // A phone and a computer read with different settings.
  'bookReaderOptions',
};

// Rows carry this device's clock and `since` the hub's, and an edit made
// during the last sync is older than its `since`: rows changed this long
// before it are sent again (the hub ignores rows it already has).
const _resendWindow = Duration(minutes: 10);

class ChangedRows {
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> manga;
  final List<Map<String, dynamic>> chapters;
  final List<Map<String, dynamic>> tracks;
  final List<Map<String, dynamic>> histories;
  final List<Map<String, dynamic>> updates;
  final List<Map<String, dynamic>> words;
  final Map<String, dynamic>? deleted;
  final Map<String, dynamic>? settings;
  final List<int> _uploadedChangeIds;

  /// Local rows left out of the upload: a value the other end would refuse,
  /// and that cannot be shortened without changing what it means.
  final List<UnsentSyncRow> unsent;

  ChangedRows._({
    required this.categories,
    required this.manga,
    required this.chapters,
    required this.tracks,
    required this.histories,
    required this.updates,
    required this.words,
    required this.deleted,
    required this.settings,
    required this._uploadedChangeIds,
    required this.unsent,
  });

  /// The rows made to fit what the other end takes (see [fitSyncRow]). A
  /// row that cannot fit is left out and listed in [unsent]: one such row
  /// would otherwise have every sync of this device refused.
  @visibleForTesting
  factory ChangedRows.fromRows({
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> manga,
    required List<Map<String, dynamic>> chapters,
    required List<Map<String, dynamic>> tracks,
    required List<Map<String, dynamic>> histories,
    required List<Map<String, dynamic>> updates,
    List<Map<String, dynamic>> words = const [],
    required Map<String, dynamic>? deleted,
    required Map<String, dynamic>? settings,
    List<int> uploadedChangeIds = const [],
  }) {
    final unsent = <UnsentSyncRow>[];
    List<Map<String, dynamic>> fit(
      String entity,
      List<Map<String, dynamic>> rows,
    ) => [
      for (final row in rows)
        if (fitSyncRow(entity, row) case (row: final fitted?, tooLong: _))
          fitted
        else
          ?_noteUnsent(unsent, entity, row),
    ];
    return ChangedRows._(
      categories: fit('categories', categories),
      manga: fit('manga', manga),
      chapters: fit('chapters', chapters),
      tracks: fit('tracks', tracks),
      histories: fit('histories', histories),
      updates: fit('updates', updates),
      words: fit('words', words),
      deleted: deleted,
      settings: settings,
      uploadedChangeIds: uploadedChangeIds,
      unsent: unsent,
    );
  }

  /// Normal incremental sync: rows changed since `since`, every entity,
  /// plus pending local deletions.
  factory ChangedRows.collect(SyncPreference prefs, Synching notifier) {
    final since = max(0, (prefs.since ?? 0) - _resendWindow.inMilliseconds);

    final deleted = <String, List<int>>{};
    final changeIds = <int>[];
    void collectDeleted(String key, ActionType action) {
      final parts = notifier.getChangedParts([action]);
      final ids = parts.map((p) => p.clientId).nonNulls.toSet().toList();
      if (ids.isNotEmpty) deleted[key] = ids;
      changeIds.addAll(parts.map((p) => p.id).nonNulls);
    }

    collectDeleted('categories', ActionType.removeCategory);
    collectDeleted('manga', ActionType.removeItem);
    collectDeleted('chapters', ActionType.removeChapter);
    collectDeleted('tracks', ActionType.removeTrack);
    collectDeleted('histories', ActionType.removeHistory);
    collectDeleted('updates', ActionType.removeUpdate);
    collectDeleted('words', ActionType.removeWord);
    final wordsSince = max(
      0,
      (prefs.wordsSince ?? 0) - _resendWindow.inMilliseconds,
    );

    Map<String, dynamic>? settingsWire;
    final current = settingsRepository.current;
    if ((current.updatedAt ?? 0) >= since) {
      settingsWire = _settingsToWire(current);
    }

    return ChangedRows.fromRows(
      categories: categoryRepository
          .getChangedSince(since)
          .map(_categoryToWire)
          .toList(),
      manga: mangaRepository
          .getChangedSince(since)
          .map((m) => _mangaToWire(m))
          .nonNulls
          .toList(),
      chapters: chapterRepository
          .getChangedSince(since)
          .map((c) => _chapterToWire(c))
          .nonNulls
          .toList(),
      tracks: trackRepository
          .getChangedSince(since)
          .map((t) => _trackToWire(t))
          .nonNulls
          .toList(),
      histories: historyRepository
          .getChangedSince(since)
          .map((h) => _historyToWire(h))
          .nonNulls
          .toList(),
      updates: updateRepository
          .getChangedSince(since)
          .map((u) => _updateToWire(u))
          .nonNulls
          .toList(),
      words: vocabularyRepository
          .getChangedSince(wordsSince)
          .map((w) => _wordToWire(w))
          .nonNulls
          .toList(),
      deleted: deleted.isEmpty ? null : deleted,
      settings: settingsWire,
      uploadedChangeIds: changeIds,
    );
  }

  /// "Upload only": every local row, every entity, with `updatedAt` forced
  /// so it wins regardless of what the server holds. No deletions - see the
  /// comment on SyncServer._forceUpload for why.
  factory ChangedRows.collectAll({required int forcedUpdatedAt}) {
    final settingsWire = _settingsToWire(
      settingsRepository.current,
      forcedUpdatedAt: forcedUpdatedAt,
    );
    return ChangedRows.fromRows(
      categories: categoryRepository.getAll().map(_categoryToWire).toList(),
      manga: mangaRepository
          .getAll()
          .map((m) => _mangaToWire(m, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      chapters: chapterRepository
          .getAll()
          .map((c) => _chapterToWire(c, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      tracks: trackRepository
          .getAll()
          .map((t) => _trackToWire(t, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      histories: historyRepository
          .getAll()
          .map((h) => _historyToWire(h, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      updates: updateRepository
          .getAll()
          .map((u) => _updateToWire(u, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      words: vocabularyRepository
          .getAll()
          .map((w) => _wordToWire(w, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      deleted: null,
      settings: settingsWire,
    );
  }

  /// Splits into requests of at most [maxRows] rows (and deleted ids) per
  /// entity. Each entity starts in the request where the previous one ends,
  /// since the hub drops a row whose manga or chapter it doesn't have yet.
  List<Map<String, dynamic>> chunked(int maxRows) {
    final chunks = <Map<String, dynamic>>[
      {'settings': ?settings},
    ];
    Map<String, dynamic> chunkAt(int i) {
      while (chunks.length <= i) {
        chunks.add({});
      }
      return chunks[i];
    }

    List<T> slice<T>(List<T> list, int i) =>
        list.sublist(i * maxRows, min((i + 1) * maxRows, list.length));

    var start = 0;
    for (final (key, rows) in [
      ('categories', categories),
      ('manga', manga),
      ('chapters', chapters),
      ('tracks', tracks),
      ('updates', updates),
      ('histories', histories),
      ('words', words),
    ]) {
      for (var i = 0; i * maxRows < rows.length; i++) {
        chunkAt(start + i)[key] = slice(rows, i);
      }
      if (rows.isNotEmpty) start += (rows.length - 1) ~/ maxRows;
    }
    deleted?.forEach((key, ids) {
      final list = ids as List;
      for (var i = 0; i * maxRows < list.length; i++) {
        final chunk = chunkAt(i);
        (chunk['deleted'] ??= <String, dynamic>{})[key] = slice(list, i);
      }
    });
    return chunks;
  }

  /// Clears the deletions this upload carried, but not ones made while it
  /// ran.
  Future<void> clearUploaded() =>
      changedPartRepository.deleteIds(_uploadedChangeIds);
}

/// A local row left out of an upload, for telling the user which one.
class UnsentSyncRow {
  const UnsentSyncRow(this.entity, this.name, this.field);

  final String entity;

  /// The row's name or title, when it has one.
  final String? name;

  /// The field over its limit.
  final String field;

  @override
  String toString() {
    final name = this.name;
    return name == null || name.isEmpty ? '$entity.$field' : '"$name" ($field)';
  }
}

/// Lists [row] in [unsent], and gives null: nothing to send for it.
Map<String, dynamic>? _noteUnsent(
  List<UnsentSyncRow> unsent,
  String entity,
  Map<String, dynamic> row,
) {
  final name = row['name'] ?? row['title'] ?? row['chapterName'];
  unsent.add(
    UnsentSyncRow(
      entity,
      name is String ? name : null,
      fitSyncRow(entity, row).tooLong!,
    ),
  );
  return null;
}

Map<String, dynamic>? _wordToWire(VocabularyWord w, {int? forcedUpdatedAt}) =>
    (w.clientId ?? 0) <= 0
    ? null
    : {
        'clientId': w.clientId,
        'word': w.word,
        'base': w.base,
        'lang': w.lang,
        'reading': w.reading,
        'meaning': w.meaning,
        'sentence': w.sentence,
        'bookTitle': w.bookTitle,
        'source': w.source,
        'link': w.link,
        'chapterUrl': w.chapterUrl,
        'cfi': w.cfi,
        'createdAt': w.createdAt,
        'updatedAt': forcedUpdatedAt ?? w.updatedAt ?? 0,
      };

Map<String, dynamic> _categoryToWire(Category c) => {
  'clientId': c.clientId,
  'name': c.name,
  'forItemType': wireItemTypes[c.forItemType.index],
  'pos': c.pos,
  'hide': c.hide ?? false,
  'shouldUpdate': c.shouldUpdate ?? true,
  'updatedAt': c.updatedAt ?? 0,
};

// Returns null when the row can't be represented on the wire (no clientId
// yet - shouldn't happen once backfill has run, but skip rather than crash
// if it somehow does).
Map<String, dynamic>? _mangaToWire(Manga m, {int? forcedUpdatedAt}) {
  if (m.clientId == null) return null;
  return {
    'clientId': m.clientId,
    'source': m.source,
    'sourceId': m.sourceId,
    'link': m.link,
    'itemType': wireItemTypes[m.itemType.index],
    'name': m.name,
    'imageUrl': m.imageUrl,
    'description': m.description,
    'author': m.author,
    'artist': m.artist,
    'status': wireStatuses[m.status.index],
    'genre': m.genre ?? [],
    'lang': m.lang,
    'lastUpdate': m.lastUpdate,
    'favorite': m.favorite ?? false,
    'dateAdded': m.dateAdded,
    'lastRead': m.lastRead,
    'isLocalArchive': m.isLocalArchive ?? false,
    'customCoverFromTracker': m.customCoverFromTracker,
    'smartUpdateDays': m.smartUpdateDays,
    'categoryClientIds': (m.categories ?? [])
        .map((id) => categoryRepository.findById(id)?.clientId)
        .nonNulls
        .toList(),
    'updatedAt': forcedUpdatedAt ?? m.updatedAt ?? 0,
  };
}

Map<String, dynamic>? _chapterToWire(Chapter c, {int? forcedUpdatedAt}) {
  final mangaClientId = c.mangaId == null
      ? null
      : mangaRepository.findById(c.mangaId!)?.clientId;
  if (c.clientId == null || mangaClientId == null) return null;
  return {
    'clientId': c.clientId,
    'mangaClientId': mangaClientId,
    'name': c.name,
    'url': c.url,
    'scanlator': c.scanlator,
    'dateUpload': int.tryParse(c.dateUpload ?? ''),
    'isFiller': c.isFiller ?? false,
    'thumbnailUrl': c.thumbnailUrl,
    'description': c.description,
    'downloadSize': int.tryParse(c.downloadSize ?? ''),
    'duration': int.tryParse(c.duration ?? ''),
    'isRead': c.isRead ?? false,
    'isBookmarked': c.isBookmarked ?? false,
    'lastPageRead': c.lastPageRead,
    // The book reader's exact position and highlights: apps before 0.9.108
    // ignore them, and older hosts and servers leave them out.
    'position': c.position,
    'annotations': c.annotations,
    'updatedAt': forcedUpdatedAt ?? c.updatedAt ?? 0,
  };
}

Map<String, dynamic>? _trackToWire(Track t, {int? forcedUpdatedAt}) {
  final mangaClientId = t.mangaId == null
      ? null
      : mangaRepository.findById(t.mangaId!)?.clientId;
  if (t.clientId == null || mangaClientId == null) return null;
  return {
    'clientId': t.clientId,
    'mangaClientId': mangaClientId,
    'syncId': t.syncId,
    'mediaId': t.mediaId,
    'libraryId': t.libraryId,
    'title': t.title,
    'lastChapterRead': t.lastChapterRead,
    'totalChapter': t.totalChapter,
    'score': t.score,
    'status': wireTrackStatuses[t.status.index],
    'startedReadingDate': t.startedReadingDate,
    'finishedReadingDate': t.finishedReadingDate,
    'trackingUrl': t.trackingUrl,
    'itemType': wireItemTypes[t.itemType.index],
    'updatedAt': forcedUpdatedAt ?? t.updatedAt ?? 0,
  };
}

Map<String, dynamic>? _historyToWire(History h, {int? forcedUpdatedAt}) {
  final mangaClientId = h.mangaId == null
      ? null
      : mangaRepository.findById(h.mangaId!)?.clientId;
  final chapterClientId = h.chapterId == null
      ? null
      : chapterRepository.getByClientId(h.chapterId!)?.clientId ??
            _chapterClientIdByLocalId(h.chapterId!);
  if (h.clientId == null || mangaClientId == null || chapterClientId == null) {
    return null;
  }
  return {
    'clientId': h.clientId,
    'mangaClientId': mangaClientId,
    'chapterClientId': chapterClientId,
    'itemType': wireItemTypes[h.itemType.index],
    'date': int.tryParse(h.date ?? ''),
    'readingTimeSeconds': h.readingTimeSeconds ?? 0,
    'updatedAt': forcedUpdatedAt ?? h.updatedAt ?? 0,
  };
}

Map<String, dynamic>? _updateToWire(Update u, {int? forcedUpdatedAt}) {
  final mangaClientId = u.mangaId == null
      ? null
      : mangaRepository.findById(u.mangaId!)?.clientId;
  if (u.clientId == null || mangaClientId == null) return null;
  return {
    'clientId': u.clientId,
    'mangaClientId': mangaClientId,
    'chapterName': u.chapterName,
    'date': int.tryParse(u.date ?? ''),
    'updatedAt': forcedUpdatedAt ?? u.updatedAt ?? 0,
  };
}

// getByClientId also falls back to matching on the local id (see the
// repositories), so a plain local-id lookup is the same query by another
// name - kept as its own function just for a clearer call site above.
int? _chapterClientIdByLocalId(int localId) =>
    chapterRepository.getByClientId(localId)?.clientId;

Map<String, dynamic> _settingsToWire(
  Settings settings, {
  int? forcedUpdatedAt,
}) {
  final json = settings.toJson();
  json['updatedAt'] = forcedUpdatedAt ?? json['updatedAt'] ?? 0;
  // Session cookies are device/login-specific, never worth syncing.
  json['cookiesList'] = [];
  for (final key in _deviceLocalSettingsKeys) {
    json.remove(key);
  }
  return {'data': json, 'updatedAt': json['updatedAt']};
}
