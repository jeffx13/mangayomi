import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/discovery/bangumi.dart';
import 'package:mangayomi/services/discovery/bangumi_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final _han = RegExp(r'\p{Script=Han}', unicode: true);

/// The numbers of a title's episodes, and for some the day in China each came.
({Set<int> numbers, Map<int, DateTime> days}) episodesHere(
  String title,
  Iterable<Chapter> chapters, {
  required DateTime now,
}) {
  final recognition = ChapterRecognition();
  final numbers = <int>{};
  final came = <int, int>{};
  final at = <int, Set<int>>{};
  for (final chapter in chapters) {
    if ((chapter.isExtra ?? false) ||
        (chapter.isTrailer ?? false) ||
        ChapterRecognition.namesSpecial(title, chapter.name ?? '')) {
      continue;
    }
    final (_, number) = recognition.seasonAndNumberOf(title, chapter);
    if (number == null ||
        number <= 0 ||
        number >= ChapterRecognition.largestChapterNumber ||
        number != number.truncate()) {
      continue;
    }
    final n = number.toInt();
    numbers.add(n);
    final date = int.tryParse(chapter.dateUpload ?? '') ?? 0;
    if (date <= 0 || date > now.millisecondsSinceEpoch) continue;
    (at[date] ??= {}).add(n);
    if (toldRoughly(date, chapter)) continue;
    if (date < (came[n] ?? date + 1)) came[n] = date;
  }
  return (
    numbers: numbers,
    days: {
      // Several episodes at the very same moment: when the list was loaded.
      for (final MapEntry(key: number, value: date) in came.entries)
        if (at[date]!.length == 1) number: _inChina(date),
    },
  );
}

DateTime _inChina(int millis) {
  final there = DateTime.fromMillisecondsSinceEpoch(
    millis,
    isUtc: true,
  ).add(const Duration(hours: 8));
  return DateTime(there.year, there.month, there.day);
}

/// [asked] is in epoch ms; [days] is empty where Bangumi has no sure match,
/// [undated] says an episode of it has no day yet.
typedef _Kept = ({
  String name,
  int asked,
  List<BangumiShow> shows,
  Map<int, BangumiDay> days,
  bool undated,
});

/// On which day each episode of a title came or will come, from Bangumi, kept
/// on the device.
class BangumiStore extends ChangeNotifier {
  BangumiStore({
    this._directory = getApplicationCacheDirectory,
    this._now = DateTime.now,
    this._pause = Future<void>.delayed,
  });

  final Future<Directory> Function() _directory;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _pause;

  /// By title; null before [load].
  Map<int, _Kept>? _kept;

  /// The titles to ask about, the next one first.
  final _waiting = <(Manga, Completer<bool>)>[];
  bool _asking = false;

  Future<File> _file() async =>
      File(p.join((await _directory()).path, 'bangumi_episodes.json'));

  /// Reads what is kept, which [peek] knows nothing of before.
  Future<void> load() async {
    if (_kept != null) return;
    var kept = <int, _Kept>{};
    try {
      final json = jsonDecode(await (await _file()).readAsString()) as Map;
      kept = {
        for (final MapEntry(:key, :value) in json.entries)
          int.parse('$key'): _read(value as Map),
      };
    } catch (_) {
      // None yet, or unreadable: asked for again.
    }
    if (_kept != null) return;
    _kept = kept;
    if (kept.isNotEmpty) notifyListeners();
  }

  _Kept? _of(Manga manga) {
    final kept = _kept?[manga.id];
    return kept?.name == manga.name ? kept : null;
  }

  /// The episodes of [manga] by its own numbers; empty where Bangumi does not
  /// have it, null where it was not asked.
  Map<int, BangumiDay>? peek(Manga manga) => _of(manga)?.days;

  /// The one subject that surely has [manga]'s episodes under the numbers here,
  /// which a link with Bangumi can be made to without asking.
  ({int id, String name})? subjectFor(Manga manga) {
    final kept = _of(manga);
    if (kept == null || kept.days.isEmpty) return null;
    final here = episodesHere(
      manga.name!,
      chapterRepository.getAllByMangaId(manga.id),
      now: _now(),
    );
    final match = matchBangumi(
      manga.name!,
      here.numbers,
      here.days,
      kept.shows,
      today: _now(),
    );
    if (match == null || match.subjects.length != 1) return null;
    final show = kept.shows.firstWhereOrNull(
      (show) => show.subject.id == match.subjects.single,
    );
    if (show == null || show.episodes.isEmpty) return null;
    // Counted from its first, or the title's numbers are not the entry's.
    final numbers = [
      for (final episode in show.episodes)
        match.byEp ? episode.ep : episode.sort,
    ];
    if (numbers.min != 1 || here.numbers.max > numbers.max + 2) return null;
    return (
      id: show.subject.id,
      name: show.subject.chinese ?? show.subject.name,
    );
  }

  /// Whether Bangumi lists an episode of [manga] without a day.
  bool undated(Manga manga) => _of(manga)?.undated ?? false;

  /// Daily while episodes are still to come, else weekly, one Bangumi does not
  /// have monthly. [first] goes before those that wait: its page is open.
  Future<bool> refresh(Iterable<Manga> titles, {bool first = false}) async {
    final asked = [
      for (final manga in titles)
        _waiting.firstWhereOrNull((other) => other.$1.id == manga.id) ??
            (manga, Completer<bool>()),
    ];
    if (first) _waiting.removeWhere(asked.contains);
    _waiting.insertAll(first ? 0 : _waiting.length, [
      for (final one in asked)
        if (!_waiting.contains(one)) one,
    ]);
    if (!_asking) unawaited(_askAll());
    final answered = await Future.wait([
      for (final (_, answer) in asked) answer.future,
    ]);
    return answered.contains(true);
  }

  Future<void> _askAll() async {
    _asking = true;
    await load();
    var unwritten = 0;
    var slow = 0;
    while (_waiting.isNotEmpty) {
      final (manga, answer) = _waiting.removeAt(0);
      var answered = false;
      try {
        answered = await _refresh(manga);
        if (answered) slow = 0;
      } catch (error) {
        _log(error);
        // Offline, or Bangumi has had enough: so it is for the others. One
        // answer that failed says nothing of them.
        if (error is! TimeoutException || ++slow == 3) {
          for (final (_, other) in _waiting) {
            other.complete(false);
          }
          _waiting.clear();
        }
      }
      if (answered) unwritten++;
      // Not for each: the file holds them all.
      if (unwritten >= 10 || unwritten > 0 && _waiting.isEmpty) {
        await _write();
        unwritten = 0;
      }
      answer.complete(answered);
    }
    _asking = false;
  }

  Future<bool> _refresh(Manga manga) async {
    if (!hasWebShow(manga) || !_han.hasMatch(manga.name!)) return false;
    final kept = _of(manga);
    if (!_isOld(kept)) return false;
    final here = episodesHere(
      manga.name!,
      chapterRepository.getAllByMangaId(manga.id),
      now: _now(),
    );
    // Not loaded yet: nothing to tell which count it goes by.
    if (here.numbers.isEmpty) return false;
    final List<BangumiShow> shows;
    try {
      shows = await _ask(manga.name!, kept);
    } on FormatException catch (error) {
      _log(error);
      return false;
    }
    final match = matchBangumi(
      manga.name!,
      here.numbers,
      here.days,
      shows,
      today: _now(),
    );
    final days = match?.days ?? const <int, BangumiDay>{};
    final last = days.keys.maxOrNull ?? 0;
    // A season yet to come holds none of the numbers here.
    bool toCome(BangumiShow show, BangumiEpisode e) =>
        e.day == null &&
        (match!.subjects.contains(show.subject.id) ||
            !match.byEp && e.sort > last);
    _kept![manga.id!] = (
      name: manga.name!,
      asked: _now().millisecondsSinceEpoch,
      shows: shows,
      days: days,
      undated:
          match != null &&
          shows.any((show) => show.episodes.any((e) => toCome(show, e))),
    );
    notifyListeners();
    // A title whose entry is known now is linked, as by a source's own id.
    await linkBySourceIds([manga]);
    return true;
  }

  static void _log(Object error) =>
      AppLogger.log('[bangumi] $error', logLevel: LogLevel.warning);

  bool _isOld(_Kept? kept) {
    if (kept == null) return true;
    final now = _now();
    final age = now.millisecondsSinceEpoch - kept.asked;
    if (kept.days.isEmpty) {
      return age >= const Duration(days: 30).inMilliseconds;
    }
    final newest = kept.days.values.map((e) => dayNumber(e.day)).max;
    final toCome = newest >= dayNumber(now);
    final passed =
        !toCome &&
        newest >= dayNumber(DateTime.fromMillisecondsSinceEpoch(kept.asked));
    return passed || age >= Duration(days: toCome ? 1 : 7).inMilliseconds;
  }

  /// While a season of [kept] runs, that one alone; else the search, and the
  /// seasons that were not over.
  Future<List<BangumiShow>> _ask(String name, _Kept? kept) async {
    final today = dayNumber(_now());
    bool runs(BangumiShow show) => show.episodes.any(
      (e) => e.day != null && dayNumber(e.day!) >= today - 7,
    );
    // Single answers fail or take too long while the others come.
    Future<T> twice<T>(Future<T> Function() ask) async {
      try {
        return await ask();
      } on TimeoutException {
        await _pause(const Duration(seconds: 2));
        return ask();
      }
    }

    Future<BangumiShow> read(BangumiSubject subject) async => (
      subject: subject,
      episodes: await twice(() => episodesOfBangumi(subject.id)),
    );
    if (kept != null && kept.days.isNotEmpty && kept.shows.any(runs)) {
      return [
        for (final show in kept.shows)
          runs(show) ? await read(show.subject) : show,
      ];
    }
    final over = {
      for (final show in kept?.shows ?? const <BangumiShow>[])
        if (!runs(show) &&
            show.episodes.isNotEmpty &&
            show.episodes.every((e) => e.day != null))
          show.subject.id: show,
    };
    final found = await twice(() => searchBangumi(bangumiKeyword(name)));
    return [
      for (final subject in subjectsOfShow(name, found))
        over[subject.id] ?? await read(subject),
    ];
  }

  Future<void> _write() async {
    try {
      final file = await _file();
      final temporary = File('${file.path}.tmp');
      await temporary.parent.create(recursive: true);
      await temporary.writeAsString(
        jsonEncode({
          for (final MapEntry(:key, :value) in _kept!.entries)
            '$key': _json(value),
        }),
        flush: true,
      );
      await temporary.rename(file.path);
    } catch (error) {
      _log(error);
    }
  }

  static _Kept _read(Map json) => (
    name: json['name'] as String,
    asked: json['asked'] as int,
    shows: [
      for (final show in (json['shows'] as List).cast<Map>())
        (
          subject: (
            id: show['id'] as int,
            name: show['name'] as String,
            chinese: show['chinese'] as String?,
            others: (show['others'] as List).cast<String>(),
            type: show['type'] as int,
            platform: show['platform'] as String,
          ),
          episodes: [
            for (final [sort as int, ep as int, day as String?, name as String]
                in (show['episodes'] as List).cast<List>())
              (
                sort: sort,
                ep: ep,
                day: day == null ? null : DateTime.parse(day),
                name: name,
              ),
          ],
        ),
    ],
    days: {
      for (final [number as int, day as String, name as String]
          in (json['days'] as List).cast<List>())
        number: (day: DateTime.parse(day), name: name),
    },
    undated: json['undated'] == true,
  );

  static Map<String, dynamic> _json(_Kept kept) => {
    'name': kept.name,
    'asked': kept.asked,
    'shows': [
      for (final (:subject, :episodes) in kept.shows)
        {
          'id': subject.id,
          'name': subject.name,
          'chinese': ?subject.chinese,
          'others': subject.others,
          'type': subject.type,
          'platform': subject.platform,
          'episodes': [
            for (final e in episodes)
              [e.sort, e.ep, e.day == null ? null : _date(e.day!), e.name],
          ],
        },
    ],
    'days': [
      for (final MapEntry(:key, value: (:day, :name)) in kept.days.entries)
        [key, _date(day), name],
    ],
    'undated': kept.undated,
  };

  static String _date(DateTime day) => day.toIso8601String().substring(0, 10);
}

final bangumiStore = BangumiStore();
