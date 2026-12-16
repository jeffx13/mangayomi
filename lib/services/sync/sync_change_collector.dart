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
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/models/device_local_settings.dart';
import 'package:mangayomi/services/sync/sync_wire_types.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

// Rows changed this long before the last upload began are sent again (the hub
// ignores rows it already has), for an edit that landed while it ran.
const _resendWindow = Duration(minutes: 10);

/// Where to look for rows to upload, on this device's clock. Before the
/// device recorded where its last upload began, the hub's `since` stands in.
@visibleForTesting
int uploadFloor(int? uploadedFrom, int? hubSince) =>
    max(0, (uploadedFrom ?? hubSince ?? 0) - _resendWindow.inMilliseconds);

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
    final since = uploadFloor(prefs.uploadedFrom, prefs.since);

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
    final wordsSince = uploadFloor(prefs.wordsSince, null);

    Map<String, dynamic>? settingsWire;
    final current = settingsRepository.current;
    // A device with nothing in its library is a new one: its settings are
    // the defaults, newer than the ones the others were set up with.
    if ((current.updatedAt ?? 0) >= since &&
        mangaRepository.countFavorites() > 0) {
      settingsWire = _settingsToWire(current);
    }

    final outside = _localTitlesOutsideLibrary();
    final keys = localKeys(mangaRepository.getLocalArchive());
    return ChangedRows.fromRows(
      categories: categoryRepository
          .getChangedSince(since)
          .map(_categoryToWire)
          .toList(),
      manga: mangaRepository
          .getChangedSince(since)
          .where(_sendsTitle)
          .map((m) => _mangaToWire(m, keys))
          .nonNulls
          .toList(),
      chapters: chapterRepository
          .getChangedSince(since)
          .where((c) => !outside.contains(c.mangaId))
          .map((c) => _chapterToWire(c))
          .nonNulls
          .toList(),
      tracks: trackRepository
          .getChangedSince(since)
          .where((t) => !outside.contains(t.mangaId))
          .map((t) => _trackToWire(t))
          .nonNulls
          .toList(),
      histories: historyRepository
          .getChangedSince(since)
          .where((h) => !outside.contains(h.mangaId))
          .map((h) => _historyToWire(h))
          .nonNulls
          .toList(),
      updates: updateRepository
          .getChangedSince(since)
          .where((u) => !outside.contains(u.mangaId))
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
    final outside = _localTitlesOutsideLibrary();
    final keys = localKeys(mangaRepository.getLocalArchive());
    return ChangedRows.fromRows(
      categories: categoryRepository.getAll().map(_categoryToWire).toList(),
      manga: mangaRepository
          .getAll()
          .where(_sendsTitle)
          .map((m) => _mangaToWire(m, keys, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      chapters: chapterRepository
          .getAll()
          .where((c) => !outside.contains(c.mangaId))
          .map((c) => _chapterToWire(c, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      tracks: trackRepository
          .getAll()
          .where((t) => !outside.contains(t.mangaId))
          .map((t) => _trackToWire(t, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      histories: historyRepository
          .getAll()
          .where((h) => !outside.contains(h.mangaId))
          .map((h) => _historyToWire(h, forcedUpdatedAt: forcedUpdatedAt))
          .nonNulls
          .toList(),
      updates: updateRepository
          .getAll()
          .where((u) => !outside.contains(u.mangaId))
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

bool _sendsTitle(Manga m) => sendsTitle(
  isLocal: m.isLocalArchive == true,
  favorite: m.favorite == true,
  updatedAt: m.updatedAt ?? 0,
);

/// The ids of the local titles that are not in the library, whose rows stay
/// on this device.
Set<int?> _localTitlesOutsideLibrary() => {
  for (final m in mangaRepository.getLocalArchive())
    if (!sendsTitleRows(isLocal: true, favorite: m.favorite == true)) m.id,
};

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
Map<String, dynamic>? _mangaToWire(
  Manga m,
  Map<int, String> localKeys, {
  int? forcedUpdatedAt,
}) {
  if (m.clientId == null) return null;
  return {
    'clientId': m.clientId,
    'source': m.source,
    'link': m.link,
    if (isLocalTitle(m)) 'localKey': localKeys[m.id] ?? '',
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
    // Sent to win, an unread chapter counts as marked so: without a mark it
    // would give way to what the host has.
    'lastPageRead': forcedUpdatedAt != null && (c.lastPageRead ?? '').isEmpty
        ? '1'
        : c.lastPageRead,
    // The book reader's exact position and highlights: apps before 0.9.108
    // ignore them, and older hosts and servers leave them out.
    'position': c.position,
    'annotations': c.annotations,
    // Older apps ignore these, and older hosts and servers leave them out.
    'number': c.number,
    'isExtra': c.isExtra ?? false,
    // A local book's path: older apps ignore it, older hosts leave it out.
    if ((c.archivePath ?? '').isNotEmpty) 'archivePath': c.archivePath,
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
      : chapterRepository.findByIdSync(h.chapterId!)?.clientId;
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

Map<String, dynamic> _settingsToWire(
  Settings settings, {
  int? forcedUpdatedAt,
}) {
  final json = settingsToSend(settings);
  json['updatedAt'] = forcedUpdatedAt ?? json['updatedAt'] ?? 0;
  return {'data': json, 'updatedAt': json['updatedAt']};
}
