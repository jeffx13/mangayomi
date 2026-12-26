import 'package:collection/collection.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

/// Lays the chapters a source lists of [manga] onto those stored of it, inside
/// the caller's write transaction.
class ListedChapters {
  ListedChapters(
    this.manga,
    this.consolidated, {
    required this.now,
    required this.firstLoad,
  });

  final Manga manga;

  /// The stored ones, one row for each.
  final ChapterConsolidation consolidated;
  final int now;

  /// Its chapters have no added day, nor a place in Updates.
  final bool firstLoad;

  final _recognition = ChapterRecognition();

  /// In the source's order.
  final _rows = <Chapter>[];
  final _added = <Chapter>[];

  /// Trailers whose address now holds the episode.
  final _cameOut = <Chapter>[];

  /// The rows the source lists again, as they were.
  final _before = <Chapter, Object>{};

  late final _title = manga.name ?? '';

  /// Those stored, told before the source renames them.
  late final Set<Chapter> _trailers;
  late final _alreadyRead = _readElsewhere(_title, [
    for (final c in consolidated.chapters)
      if (!_trailers.contains(c)) c,
  ]);

  /// Returns the client ids of the rows that went, by their ids. [original]:
  /// the title's rows before they were consolidated.
  Future<Map<int, int?>> store(
    List<MChapter> chapters,
    List<Chapter> original,
  ) async {
    _trailers = {
      for (final c in consolidated.chapters)
        if (_namesTrailer(c.name, c.scanlator)) c,
    };
    final listed = _withoutRepeats(_title, chapters);
    final stored = _storedRows(
      _title,
      listed,
      _byAddress(original),
      consolidated.chapters,
    );
    for (final (i, chapter) in listed.indexed) {
      final row = stored[i];
      row == null ? _add(chapter) : _refresh(row, chapter);
    }
    await _markWatchedElsewhere();
    final oldestFirst = setPlaces(_title, _rows);
    final gone = await _dropTrailers();
    await _put(oldestFirst ? _added : _added.reversed.toList());
    return gone;
  }

  bool _namesTrailer(String? name, String? badge) =>
      manga.itemType == ItemType.anime &&
      ChapterRecognition.namesTrailer(_title, name ?? '', badge ?? '');

  /// Of two at one address the one with progress.
  Map<String, Chapter> _byAddress(List<Chapter> original) {
    final rows = <String, Chapter>{};
    for (final c in original) {
      final key = _urlKey(c.url);
      if (key == null) continue;
      final prior = rows[key];
      if (prior != null &&
          ((prior.isRead ?? false) || (prior.lastPageRead ?? '').isNotEmpty)) {
        continue;
      }
      rows[key] = consolidated.canonicalById[c.id] ?? c;
    }
    return rows;
  }

  void _add(MChapter chapter) {
    final isTrailer = _namesTrailer(chapter.name, chapter.scanlator);
    final isRead = isTrailer || _alreadyRead(chapter);
    final row = Chapter(
      name: chapter.name ?? '',
      url: chapter.url!.trim(),
      dateUpload: (chapter.dateUpload ?? '').isEmpty && !firstLoad
          ? now.toString()
          : chapter.dateUpload ?? '',
      scanlator: chapter.scanlator ?? '',
      mangaId: manga.id,
      updatedAt: now,
      isFiller: chapter.isFiller,
      thumbnailUrl: chapter.thumbnailUrl,
      description: chapter.description,
      downloadSize: chapter.downloadSize,
      duration: chapter.duration,
      number: chapter.number,
      isExtra: (chapter.extra ?? false) || isTrailer,
      isTrailer: isTrailer,
      isRead: isRead,
      lastPageRead: isRead && !isTrailer ? '1' : '',
    )..manga.value = manga;
    _rows.add(row);
    _added.add(row);
  }

  /// Being downloaded, or about to be.
  bool _isActive(Chapter row) =>
      consolidated.activeIds.contains(row.id) || isDownloadScheduled(row.id);

  /// Its files or a download go by what it is called.
  bool _isKept(Chapter row) =>
      consolidated.storageIds.contains(row.id) || _isActive(row);

  void _refresh(Chapter row, MChapter chapter) {
    final url = chapter.url!.trim();
    final isTrailer = _namesTrailer(chapter.name, chapter.scanlator);
    final active = _isActive(row);
    final kept = _isKept(row);
    if (!active && row.url != url) ChapterCache().remove(row);
    final synced = _syncedChapter(row);
    _before[row] = _fromSource(row);
    row
      ..name = kept ? row.name : chapter.name
      ..url = active ? row.url : url
      ..scanlator = kept ? row.scanlator : chapter.scanlator
      ..isFiller = chapter.isFiller
      ..thumbnailUrl = chapter.thumbnailUrl
      ..description = chapter.description
      ..downloadSize = chapter.downloadSize
      // What the player measured, in milliseconds, stays.
      ..duration = int.tryParse(row.duration ?? '') == null
          ? chapter.duration ?? row.duration
          : row.duration
      ..dateUpload = dateToKeep(row.dateUpload, chapter.dateUpload, now)
      ..number = chapter.number
      ..isExtra = (chapter.extra ?? false) || isTrailer
      ..isTrailer = isTrailer;
    if (isTrailer) {
      row.isRead = true;
    } else if (_trailers.contains(row)) {
      // As marked unread by hand, or a sync would keep the trailer's mark.
      row
        ..isRead = false
        ..lastPageRead = '1'
        ..dateUpload = (chapter.dateUpload ?? '').isEmpty
            ? '$now'
            : chapter.dateUpload;
      _cameOut.add(row);
    }
    if (_syncedChapter(row) != synced) row.updatedAt = now;
    _rows.add(row);
  }

  /// What was watched in another source's copy before this one listed it.
  Future<void> _markWatchedElsewhere() async {
    if (_added.isEmpty) return;
    final added = _added.toSet();
    for (final other in await mangaRepository.standingFor(manga.id!)) {
      for (final watched in await chapterRepository.getAllByMangaIds([
        other.id,
      ])) {
        if (!(watched.isRead ?? false)) continue;
        for (final c in _recognition.sameAs(
          watched,
          other.name ?? '',
          _title,
          _rows,
          seasons: manga.itemType == ItemType.anime,
        )) {
          if (!added.contains(c)) continue;
          c
            ..isRead = true
            ..lastPageRead = '1';
        }
      }
    }
  }

  Future<Map<int, int?>> _dropTrailers() async {
    final over = _overTrailers(_title, _rows, _trailers)..removeWhere(_isKept);
    if (over.isEmpty) return const {};
    _added.removeWhere(over.contains);
    _before.removeWhere((row, _) => over.contains(row));
    final gone = {
      for (final c in consolidated.chapters)
        if (over.contains(c)) c.id!: c.clientId,
    };
    await chapterRepository.removeAllAsync([...gone.keys]);
    return gone;
  }

  Future<void> _put(List<Chapter> added) async {
    // Most titles come back as they were, some with thousands of chapters.
    final changed = [
      for (final MapEntry(key: row, value: before) in _before.entries)
        if (_fromSource(row) != before) row,
    ];
    if (changed.isNotEmpty) await chapterRepository.putAllAsync(changed);
    if (consolidated.updates.isNotEmpty) {
      for (final update in consolidated.updates) {
        update.chapterName = update.chapter.value?.name;
      }
      await updateRepository.putAllAsync(consolidated.updates);
    }
    if (added.isNotEmpty) {
      await chapterRepository.putAllAsync(added);
      // All links at once: a long series has thousands of chapters.
      await manga.chapters.update(link: added);
    }
    if (firstLoad) return;
    final updates = [
      for (final row in [...added, ..._cameOut])
        if (!(row.isRead ?? false))
          Update(
            mangaId: manga.id,
            chapterName: row.name,
            date: now.toString(),
            updatedAt: now,
          )..chapter.value = row,
    ];
    if (updates.isEmpty) return;
    await updateRepository.putAllAsync(updates);
    for (final update in updates) {
      await update.chapter.save();
    }
  }
}

String? _urlKey(String? url) {
  final trimmed = url?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed.getUrlWithoutDomain;
}

/// The number alone tells nothing: "Side Story 1" is not "Chapter 1".
List<MChapter> _withoutRepeats(String title, List<MChapter> chapters) {
  final recognition = ChapterRecognition();
  final seen = <String>{};
  return chapters.where((c) {
    final url = _urlKey(c.url);
    if (url == null || !seen.add(url)) return false;
    // The source's own number is a position in its list, not an identity.
    if (c.number != null) return true;
    final same = recognition.sameChapterKey(title, c.name ?? '', c.scanlator);
    return same == null || seen.add('c:$same');
  }).toList();
}

/// The trailers of [rows], as the source lists them, whose episode or a later
/// one is there, and those of [stored] that it no longer lists.
Set<Chapter> _overTrailers(
  String title,
  List<Chapter> rows,
  Set<Chapter> stored,
) {
  final listed = {
    for (final c in rows)
      if (c.isTrailer ?? false) c,
  };
  final over = stored.difference(rows.toSet());
  if (listed.isEmpty) return over;
  final recognition = ChapterRecognition();
  final episodes = [
    for (final c in rows)
      if (!(c.isExtra ?? false)) c,
  ];
  final newest = episodes.map((c) => c.place!).maxOrNull ?? -1;
  final numbers = {
    for (final c in episodes) recognition.seasonAndNumberOf(title, c),
  };
  bool isHere((int, double?) episode) =>
      episode.$2 != null && numbers.contains(episode);
  return over..addAll([
    for (final c in listed)
      if (c.place! < newest || isHere(recognition.seasonAndNumberOf(title, c)))
        c,
  ]);
}

/// By season: episode 1 of season 2 is not that of season 1.
bool Function(MChapter) _readElsewhere(String title, List<Chapter> stored) {
  final recognition = ChapterRecognition();
  String? episode(String? name, double? number) =>
      number != null ? null : recognition.chapterIdentityKey(title, name ?? '');
  late final read = stored
      .where((c) => c.isRead ?? false)
      .groupListsBy((c) => episode(c.name, c.number));
  return (chapter) {
    final copies = switch (episode(chapter.name, chapter.number)) {
      null => null,
      final key => read[key],
    };
    final name = ChapterRecognition.plainName(chapter.name ?? '');
    return copies?.any(
          (c) =>
              (c.scanlator ?? '') != (chapter.scanlator ?? '') ||
              ChapterRecognition.plainName(c.name ?? '') == name,
        ) ??
        false;
  };
}

/// By address, else name, else number; never a choice between two, which could
/// hand one chapter's progress to another.
List<Chapter?> _storedRows(
  String title,
  List<MChapter> listed,
  Map<String, Chapter> byUrl,
  List<Chapter> stored,
) {
  final recognition = ChapterRecognition();
  String? byName(String name, String scanlator) =>
      recognition.sameChapterKey(title, name, scanlator) ??
      '$scanlator::${ChapterRecognition.plainName(name)}';
  String? byNumber(String name, String scanlator) =>
      recognition.chapterIdentityKey(title, name, scanlator);

  final claimed = <int?>{};
  final rows = [
    for (final c in listed)
      if (byUrl[_urlKey(c.url)] case final row? when claimed.add(row.id))
        row
      else
        null,
  ];
  if (!rows.contains(null)) return rows;
  final urls = {for (final c in listed) _urlKey(c.url)};
  final gone = [
    for (final c in stored)
      if (!urls.contains(_urlKey(c.url))) c,
  ];
  for (final keyOf in [byName, byNumber]) {
    final left = gone
        .where((c) => !claimed.contains(c.id))
        .groupListsBy((c) => keyOf(c.name ?? '', c.scanlator ?? ''));
    final open =
        [
          for (final (i, row) in rows.indexed)
            if (row == null) i,
        ].groupListsBy(
          (i) => keyOf(listed[i].name ?? '', listed[i].scanlator ?? ''),
        );
    for (final MapEntry(:key, value: places) in open.entries) {
      if (key == null || places.length > 1) continue;
      if (left[key] case [final row]) {
        rows[places.single] = row;
        claimed.add(row.id);
      }
    }
  }
  return rows;
}

// A newer timestamp would carry this device's marks over newer ones elsewhere,
// so what a site rewords at every visit doesn't count.

Object _syncedChapter(Chapter c) => (
  c.name,
  c.url,
  c.scanlator,
  c.isFiller,
  c.description,
  c.duration,
  c.isRead,
);

Object _fromSource(Chapter c) => (
  _syncedChapter(c),
  c.thumbnailUrl,
  c.downloadSize,
  c.dateUpload,
  c.number,
  c.isExtra,
  c.isTrailer,
  c.place,
);
