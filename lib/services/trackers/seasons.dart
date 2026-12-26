import 'dart:math';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// Whether [track]'s entry is a whole show, all its seasons counted through.
bool countsAllSeasons(Track track) =>
    track.syncId == TrackerProviders.trakt.syncId ||
    track.syncId == TrackerProviders.local.syncId ||
    (track.syncId == TrackerProviders.simkl.syncId &&
        (track.trackingUrl?.startsWith('https://simkl.com/tv/') ?? false));

/// The numbers a stretch of episodes is listed under, and the one they count on
/// from.
typedef _Listed = ({int first, int last, int from});

/// How the episodes of a title count on its trackers, where an entry is one
/// season or the whole show. A comic's or a novel's runs through all of it.
///
/// A source's own seasons are told by the episodes' names. A tracker's, where
/// the title counts on through them, are its [listed] ones.
class TitleSeasons {
  /// [listed] stands for what the title has stored, where it is not yet.
  TitleSeasons.of(this._manga, {List<ListedSeason>? listed}) : _given = listed {
    if (_manga.itemType != ItemType.anime) return;
    final ranges = <int, (int first, int last)>{};
    for (final chapter in chapters) {
      if (chapter.isExtra ?? false) continue;
      final (season, number) = _read(chapter);
      if (season == _special || number == null || number < 1) continue;
      final at = number.toInt();
      final (first, last) = ranges[season] ?? (at, at);
      ranges[season] = (min(first, at), max(last, at));
    }
    final marked = ranges.keys.where((season) => season > 0).toList()..sort();
    // Only the later ones are marked: the others are the first.
    if (marked.isNotEmpty && marked.first > 1 && ranges.containsKey(0)) {
      _unmarked = 1;
      ranges[1] = ranges[0]!;
      marked.insert(0, 1);
    }
    if (marked.length < 2) {
      for (final (first, last) in ranges.values) {
        _whole = _whole.last == 0
            ? (first: first, last: last, from: 0)
            : (
                first: min(first, _whole.first),
                last: max(last, _whole.last),
                from: 0,
              );
      }
      return;
    }
    var before = 0, lastNumber = 0;
    for (final season in marked) {
      final (first, last) = ranges[season]!;
      // Its numbers start again, or go on from the season before.
      final from = first > lastNumber ? lastNumber : 0;
      _seasons[season] = (
        listed: (first: first, last: last, from: from),
        before: before,
      );
      before += last - from;
      lastNumber = last;
    }
    _whole = (first: ranges[marked.first]!.$1, last: before, from: 0);
  }

  final Manga _manga;
  final List<ListedSeason>? _given;
  final _recognition = ChapterRecognition();
  late final List<Chapter> chapters = chapterRepository.getAllByMangaId(
    _manga.id!,
  );

  /// Each season, and how many episodes the show has before it.
  final _seasons = <int, ({_Listed listed, int before})>{};

  /// The title from its first episode to its last, all seasons counted through.
  _Listed _whole = (first: 1, last: 0, from: 0);

  static const _special = -1;

  /// The season of an episode that names none.
  int _unmarked = 0;

  /// From the first on; empty unless there are two or more.
  Iterable<int> get all => _seasons.keys;

  /// The season [chapter] names or is taken to be of, where there is one.
  int? seasonOf(Chapter chapter) {
    final (season, _) = _read(chapter);
    return season > 0 ? season : null;
  }

  /// The entries it was lined up with, if it was.
  late final List<ListedSeason> listed = _given ?? _manga.listedSeasons;

  /// The number of [chapter] counted from the first season's first on; null for
  /// what is no episode.
  double? through(Chapter chapter) {
    if (chapter.isExtra ?? false) return null;
    final (season, number) = _read(chapter);
    if (season == _special || number == null || number <= 0) return null;
    if (_seasons.isEmpty) return number;
    final counted = _seasons[season];
    return counted == null
        ? null
        : number + counted.before - counted.listed.from;
  }

  /// The numbers of all its episodes, counted [through].
  late final Set<int> here = {
    for (final chapter in chapters) ?through(chapter)?.toInt(),
  };

  /// The last episode watched, counted [through]; 0 where none is.
  late final int watched = chapters
      .where((chapter) => chapter.isRead ?? false)
      .fold(0.0, (last, chapter) => max(last, through(chapter) ?? 0))
      .toInt();

  /// The place among the [listed] ones of the season one is in.
  int get placeNow => max(0, listed.placeOf(watched));

  ListedSeason? listedFor(Track row) =>
      listed.firstWhereOrNull((s) => s.isEntry(row.syncId, row.mediaId));

  /// Whether every episode here of the season at [place] is watched.
  bool isWatched(int place) {
    var any = false;
    for (final chapter in chapters) {
      final number = through(chapter);
      if (number == null || listed.placeOf(number) != place) continue;
      if (!(chapter.isRead ?? false)) return false;
      any = true;
    }
    return any;
  }

  /// What the entry of [row] calls [chapter]; null where it is not of that
  /// entry. The one linked without a season is the first season's.
  double? numberOn(Track row, Chapter chapter) {
    if (listedFor(row) case final entry?) {
      final number = through(chapter);
      return number == null || listed.placeOf(number) != listed.indexOf(entry)
          ? null
          : number - entry.begins + 1;
    }
    if (chapter.isExtra ?? false) return null;
    var (season, number) = _read(chapter);
    if (number == null || number <= 0) return null;
    final counted = _seasons[season];
    if (_seasons.isEmpty) {
      if (row.season != null && row.season != season) return null;
    } else if (counted == null) {
      return null;
    } else if (countsAllSeasons(row)) {
      number += counted.before - counted.listed.from;
    } else if ((row.season ?? all.first) != season) {
      return null;
    }
    return number - _start(_listedOn(row), row.totalChapter ?? 0);
  }

  /// What [read] on [row] is once its entry turns out to be [total] long.
  int recount(Track row, int read, int total) {
    if (listedFor(row) != null) return read;
    final listed = _listedOn(row);
    final number = read + _start(listed, row.totalChapter ?? 0);
    return number < listed.first || number > listed.last
        ? read
        : number - _start(listed, total);
  }

  _Listed _listedOn(Track row) => _seasons.isEmpty || countsAllSeasons(row)
      ? _whole
      : _seasons[row.season ?? all.first]?.listed ?? _whole;

  /// What the numbers of an entry [total] long begin after. A season may be
  /// listed on from another that is not there, 13 to 24 of 12.
  static int _start(_Listed listed, int total) =>
      total > 0 && listed.last - listed.from > total
      ? listed.first - 1
      : listed.from;

  /// What is read or watched, in the numbers the entry of [row] counts in.
  int readOn(Track row) => chapters
      .where((chapter) => chapter.isRead ?? false)
      .fold(0.0, (read, chapter) => max(read, numberOn(row, chapter) ?? 0))
      .toInt();

  (int, double?) _read(Chapter chapter) {
    final (season, number) = _recognition.seasonAndNumberOf(
      _manga.name ?? '',
      chapter,
    );
    if (season > 0) return (season, number);
    final special = ChapterRecognition.namesSpecial(
      _manga.name ?? '',
      chapter.name ?? '',
    );
    return (special ? _special : _unmarked, number);
  }
}
