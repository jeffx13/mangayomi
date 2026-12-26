// Local rows to upload, and clearing them once a sync confirms them.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/reading_day_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/models/device_local_settings.dart';
import 'package:mangayomi/services/sync/untold_removals.dart';
import 'package:mangayomi/services/title_choices.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

// Rows changed this long before the last upload began are sent again (the hub
// ignores rows it already has), for an edit that landed while it ran.
const _resendWindow = Duration(minutes: 10);

/// On this device's clock, else the hub's `since`. A start later than [now] was
/// by a clock since put back: nothing tells what changed after it.
@visibleForTesting
int uploadFloor(int? uploadedFrom, int? hubSince, {required int now}) {
  final from = uploadedFrom ?? hubSince ?? 0;
  return uploadedFrom != null && uploadedFrom > now
      ? 0
      : max(0, from - _resendWindow.inMilliseconds);
}

class ChangedRows {
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> manga;
  final List<Map<String, dynamic>> chapters;
  final List<Map<String, dynamic>> tracks;
  final List<Map<String, dynamic>> histories;
  final List<Map<String, dynamic>> updates;
  final List<Map<String, dynamic>> words;
  final List<Map<String, dynamic>> picks;
  final List<Map<String, dynamic>> readingDays;
  final Map<String, dynamic>? settings;

  /// What was deleted here, or null where the upload deletes nothing.
  final UntoldRemovals? removals;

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
    required this.picks,
    required this.readingDays,
    required this.settings,
    required this.removals,
    required this.unsent,
  });

  /// Fitted to what the other end takes; a row that can't is left out into
  /// [unsent], or it would have every sync refused.
  @visibleForTesting
  factory ChangedRows.fromRows({
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> manga,
    required List<Map<String, dynamic>> chapters,
    required List<Map<String, dynamic>> tracks,
    required List<Map<String, dynamic>> histories,
    required List<Map<String, dynamic>> updates,
    List<Map<String, dynamic>> words = const [],
    List<Map<String, dynamic>> picks = const [],
    List<Map<String, dynamic>> readingDays = const [],
    required Map<String, dynamic>? settings,
    UntoldRemovals? removals,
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
      picks: fit('picks', picks),
      readingDays: fit('readingDays', readingDays),
      settings: settings,
      removals: removals,
      unsent: unsent,
    );
  }

  /// What changed here since the last upload began, by this device's clock,
  /// and what was deleted.
  factory ChangedRows.collect(SyncPreference prefs) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final since = uploadFloor(prefs.uploadedFrom, prefs.since, now: now);
    final chapters = chapterRepository.getChangedSince(since);
    final tracks = trackRepository.getChangedSince(since);
    final histories = historyRepository.getChangedSince(since);
    final updates = updateRepository.getChangedSince(since);
    final picks =
        TitleChoices.store?.changedSince(
          uploadFloor(prefs.picksSince, null, now: now),
        ) ??
        const {};
    // A host that doesn't have a title drops what hangs on it, so each goes
    // along, changed or not.
    final titles = {
      for (final m in mangaRepository.getChangedSince(since)) m.id: m,
    };
    final parents = {
      for (final c in chapters) ?c.mangaId,
      for (final t in tracks) ?t.mangaId,
      for (final h in histories) ?h.mangaId,
      for (final u in updates) ?u.mangaId,
      ...picks.keys,
    }.difference(titles.keys.toSet());
    final settings = settingsRepository.current;
    return ChangedRows._of(
      categories: categoryRepository.getChangedSince(since),
      manga: [
        ...titles.values,
        ...mangaRepository.getAllByIds([...parents]).nonNulls,
      ],
      chapters: chapters,
      tracks: tracks,
      histories: histories,
      updates: updates,
      words: vocabularyRepository.getChangedSince(
        uploadFloor(prefs.wordsSince, null, now: now),
      ),
      picks: picks,
      readingDays: readingDayRepository.getChangedSince(
        uploadFloor(prefs.daysSince, null, now: now),
      ),
      // A device with nothing in its library is a new one: its settings are
      // the defaults, newer than the ones the others were set up with.
      settings:
          (settings.updatedAt ?? 0) >= since &&
              mangaRepository.countFavorites() > 0
          ? settings
          : null,
      removals: UntoldRemovals.read(),
    );
  }

  /// Every row, dated [from] at the earliest, so that it wins over what the
  /// other end has from before. No deletions: see SyncServer._uploadAll.
  factory ChangedRows.collectAll({required int from}) => ChangedRows._of(
    categories: categoryRepository.getAll(),
    manga: mangaRepository.getAll(),
    chapters: chapterRepository.getAll(),
    tracks: trackRepository.getAll(),
    histories: historyRepository.getAll(),
    updates: updateRepository.getAll(),
    words: vocabularyRepository.getAll(),
    picks: TitleChoices.store?.changedSince(0) ?? const {},
    readingDays: readingDayRepository.getAll(),
    settings: settingsRepository.current,
    from: from,
  );

  factory ChangedRows._of({
    required List<Category> categories,
    required List<Manga> manga,
    required List<Chapter> chapters,
    required List<Track> tracks,
    required List<History> histories,
    required List<Update> updates,
    required List<VocabularyWord> words,
    required Map<int, TitleChoice> picks,
    required List<ReadingDay> readingDays,
    required Settings? settings,
    UntoldRemovals? removals,
    int? from,
  }) {
    final outside = _localTitlesOutsideLibrary();
    final keys = localKeys(mangaRepository.getLocalArchive());
    return ChangedRows.fromRows(
      categories: [for (final c in categories) _categoryToWire(c, from: from)],
      manga: [
        for (final m in manga)
          if (_sendsTitle(m)) ?_mangaToWire(m, keys, from: from),
      ],
      chapters: [
        for (final c in chapters)
          if (!outside.contains(c.mangaId)) ?_chapterToWire(c, from: from),
      ],
      tracks: [
        for (final t in tracks)
          if (!outside.contains(t.mangaId)) ?_trackToWire(t, from: from),
      ],
      histories: [
        for (final h in histories)
          if (!outside.contains(h.mangaId)) ?_historyToWire(h, from: from),
      ],
      updates: [
        for (final u in updates)
          if (!outside.contains(u.mangaId)) ?_updateToWire(u, from: from),
      ],
      words: [for (final w in words) ?_wordToWire(w, from: from)],
      picks: [
        for (final MapEntry(:key, :value) in picks.entries)
          if (!outside.contains(key)) ?_picksToWire(key, value, from: from),
      ],
      readingDays: [for (final d in readingDays) ?_dayToWire(d, from: from)],
      settings: settings == null ? null : _settingsToWire(settings, from: from),
      removals: removals,
    );
  }

  /// One request each, of at most [maxRows] of a kind and about [maxBytes]:
  /// the other end refuses a body over 25 MiB. In order, as it drops a row
  /// whose manga or chapter it doesn't have yet.
  List<Map<String, dynamic>> chunked(int maxRows, {int maxBytes = 8 << 20}) {
    final encoder = JsonUtf8Encoder();
    var chunk = <String, dynamic>{'settings': ?settings};
    var bytes = settings == null ? 0 : encoder.convert(settings).length;
    final chunks = [chunk];
    for (final (key, rows) in [
      ('categories', categories),
      ('manga', manga),
      ('chapters', chapters),
      ('tracks', tracks),
      ('updates', updates),
      ('histories', histories),
      ('words', words),
      ('picks', picks),
      ('readingDays', readingDays),
    ]) {
      for (final row in rows) {
        final size = encoder.convert(row).length;
        final full = (chunk[key] as List?)?.length == maxRows;
        if (full || chunk.isNotEmpty && bytes + size > maxBytes) {
          chunks.add(chunk = {});
          bytes = 0;
        }
        ((chunk[key] ??= <Map<String, dynamic>>[]) as List).add(row);
        bytes += size;
      }
    }
    return chunks;
  }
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

int _dated(int? own, int? from) => max(own ?? 0, from ?? 0);

Map<String, dynamic>? _wordToWire(VocabularyWord w, {int? from}) =>
    (w.clientId ?? 0) <= 0
    ? null
    : {
        'clientId': w.clientId,
        'word': w.word,
        'base': w.base,
        'lang': w.lang,
        'reading': w.reading,
        'meaning': w.meaning,
        'dictionary': w.dictionary,
        'note': w.note,
        'sentence': w.sentence,
        'bookTitle': w.bookTitle,
        'source': w.source,
        'link': w.link,
        'chapterUrl': w.chapterUrl,
        'archivePath': ?w.archivePath,
        'cfi': w.cfi,
        'createdAt': w.createdAt,
        ...w.progress,
        'updatedAt': _dated(w.updatedAt, from),
      };

Map<String, dynamic>? _picksToWire(
  int mangaId,
  TitleChoice picks, {
  int? from,
}) {
  final title = mangaRepository.findById(mangaId);
  final clientId = title?.clientId;
  if (title == null || clientId == null || !_sendsTitle(title)) return null;
  return {
    'clientId': clientId,
    'mangaClientId': clientId,
    'data': picks.data,
    'updatedAt': _dated(picks.at, from),
  };
}

Map<String, dynamic>? _dayToWire(ReadingDay d, {int? from}) =>
    (d.clientId ?? 0) <= 0
    ? null
    : {
        ...d.toJson(),
        'itemType': wireItemTypes[d.itemType.index],
        'updatedAt': _dated(d.updatedAt, from),
      };

Map<String, dynamic> _categoryToWire(Category c, {int? from}) => {
  'clientId': c.clientId,
  'name': c.name,
  'forItemType': wireItemTypes[c.forItemType.index],
  'pos': c.pos,
  'hide': c.hide ?? false,
  'shouldUpdate': c.shouldUpdate ?? true,
  'updatedAt': _dated(c.updatedAt, from),
};

// Null without a clientId: skipped rather than a crash.
Map<String, dynamic>? _mangaToWire(
  Manga m,
  Map<int, String> localKeys, {
  int? from,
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
    // Older apps ignore these, and older hosts and servers leave them out.
    'releasePlan': m.releasePlan,
    'trackerIds': m.trackerIds,
    'seasons': m.seasons,
    'categoryClientIds': (m.categories ?? [])
        .map((id) => categoryRepository.findById(id)?.clientId)
        .nonNulls
        .toList(),
    'updatedAt': _dated(m.updatedAt, from),
  };
}

Map<String, dynamic>? _chapterToWire(Chapter c, {int? from}) {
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
    'lastPageRead':
        from != null &&
            from >= (c.updatedAt ?? 0) &&
            (c.lastPageRead ?? '').isEmpty
        ? '1'
        : c.lastPageRead,
    // Older apps ignore these, and older hosts and servers leave them out.
    'position': c.position,
    'annotations': c.annotations,
    // Older apps ignore these, and older hosts and servers leave them out.
    'number': c.number,
    'isExtra': c.isExtra ?? false,
    // A local book's path: older apps ignore it, older hosts leave it out.
    if ((c.archivePath ?? '').isNotEmpty) 'archivePath': c.archivePath,
    'updatedAt': _dated(c.updatedAt, from),
  };
}

Map<String, dynamic>? _trackToWire(Track t, {int? from}) {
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
    'unlisted': t.unlisted,
    'season': t.season,
    'itemType': wireItemTypes[t.itemType.index],
    'updatedAt': _dated(t.updatedAt, from),
  };
}

Map<String, dynamic>? _historyToWire(History h, {int? from}) {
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
    'offContinue': h.offContinue ?? false,
    'updatedAt': _dated(h.updatedAt, from),
  };
}

Map<String, dynamic>? _updateToWire(Update u, {int? from}) {
  final mangaClientId = u.mangaId == null
      ? null
      : mangaRepository.findById(u.mangaId!)?.clientId;
  if (u.clientId == null || mangaClientId == null) return null;
  return {
    'clientId': u.clientId,
    'mangaClientId': mangaClientId,
    'chapterName': u.chapterName,
    'date': int.tryParse(u.date ?? ''),
    'updatedAt': _dated(u.updatedAt, from),
  };
}

Map<String, dynamic> _settingsToWire(Settings settings, {int? from}) {
  final json = settingsToSend(settings);
  json['updatedAt'] = _dated(json['updatedAt'] as int?, from);
  return {'data': json, 'updatedAt': json['updatedAt']};
}
