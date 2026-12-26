import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

bool hasWebShow(Manga manga) =>
    manga.itemType == ItemType.anime &&
    manga.id != null &&
    manga.source != 'local' &&
    !(manga.isLocalArchive ?? false) &&
    (manga.name ?? '').isNotEmpty;

/// [asked] is in epoch ms; [show] is null where AniList has none.
typedef Airing = ({String name, int asked, AiringShow? show});

/// Asked of AniList for many at once, and kept on the device.
class AiringStore extends ChangeNotifier {
  AiringStore({
    this._directory = getApplicationCacheDirectory,
    this._now = DateTime.now,
  });

  final Future<Directory> Function() _directory;
  final DateTime Function() _now;

  /// By title; null before [load].
  Map<int, Airing>? _kept;
  Future<void> _turn = Future.value();

  SkipShow? Function(int mangaId) pickOf = (_) => null;

  /// One picked that is no anime, for its openings.
  SkipSeries? Function(int mangaId) seriesOf = (_) => null;

  /// A linked tracker goes before this.
  SkipShow? Function(int mangaId) foundOf = (_) => null;
  void Function(int mangaId, SkipShow show) keepFound = (_, _) {};

  /// AniList's limit of shows an answer, and names looked up in one go.
  static const _together = 50;
  static const _namesTogether = 8;
  static const _names = 48;

  Future<File> _file() async =>
      File(p.join((await _directory()).path, 'airing_times.json'));

  /// Reads what is kept, which [peek] knows nothing of before.
  Future<void> load() async {
    if (_kept != null) return;
    var kept = <int, Airing>{};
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

  /// What is kept for [manga], unless that was for another title under its id.
  Airing? peek(Manga manga) {
    final kept = _kept?[manga.id];
    return kept?.name == manga.name ? kept : null;
  }

  /// [peek] by the numbers [manga] has them under, where it counts through
  /// several of AniList's shows.
  Airing? peekCounted(Manga manga) {
    final kept = peek(manga);
    final show = kept?.show;
    final before = switch (show) {
      null => 0,
      _ =>
        (manga.listedSeasons
                    .firstWhereOrNull(
                      (season) =>
                          season.aniListId == show.id ||
                          season.malId != null && season.malId == show.malId,
                    )
                    ?.begins ??
                1) -
            1,
    };
    if (show == null || before == 0) return kept;
    return (
      name: kept!.name,
      asked: kept.asked,
      show: (
        id: show.id,
        malId: show.malId,
        title: show.title,
        total: show.total == null ? null : show.total! + before,
        over: show.over,
        ahead: [
          for (final (:episode, :at) in show.ahead)
            (episode: episode + before, at: at),
        ],
      ),
    );
  }

  /// Daily, a finished one weekly, one AniList has not monthly.
  Future<bool> refresh(Iterable<Manga> shows) {
    final asked = _turn.then((_) => whenAnilistIsFree(() => _refresh(shows)));
    _turn = asked;
    return asked;
  }

  Future<bool> _refresh(Iterable<Manga> shows) async {
    await load();
    final aniList = trackRepository.mediaIdsBySyncId(2);
    final mal = trackRepository.mediaIdsBySyncId(1);
    final byAniList = <Manga, int>{};
    final byMal = <Manga, int>{};
    final byName = <Manga>[];
    for (final show in shows.where(hasWebShow)) {
      final id = show.id!;
      final kept = peek(show);
      final known = kept?.show;
      final picked = pickOf(id)?.malId;
      final linked = picked == null ? aniList[id] : null;
      final linkedMal = picked ?? (linked == null ? mal[id] : null);
      if ((linked == null || linked == known?.id) &&
          (linkedMal == null || linkedMal == known?.malId) &&
          !_isOld(kept)) {
        continue;
      }
      final own = linkedMal == null
          ? linked ?? show.idsOnTrackers[2] ?? known?.id
          : null;
      final ownMal = linkedMal ?? show.idsOnTrackers[1] ?? foundOf(id)?.malId;
      if (own != null) {
        byAniList[show] = own;
      } else if (ownMal != null) {
        byMal[show] = ownMal;
      } else {
        byName.add(show);
      }
    }
    var answered = false;
    try {
      for (final (asked, mal) in [(byAniList, false), (byMal, true)]) {
        for (final some in asked.entries.slices(_together)) {
          final found = await fetchAirings([
            for (final MapEntry(value: id) in some) id,
          ], mal: mal);
          await _keep({
            for (final MapEntry(key: show, value: id) in some) show: found[id],
          });
          answered = true;
        }
      }
      for (final some in byName.take(_names).slices(_namesTogether)) {
        final named = await findShows([for (final show in some) show.name!]);
        final found = await fetchAirings([
          for (final show in named.values) ?show?.id,
        ]);
        await _keep({
          for (final show in some)
            if (named.containsKey(show.name)) show: found[named[show.name]?.id],
        });
        answered = answered || named.isNotEmpty;
      }
    } catch (error) {
      AppLogger.log('[airing] $error', logLevel: LogLevel.warning);
    }
    return answered;
  }

  bool _isOld(Airing? kept) {
    if (kept == null) return true;
    final age = _now().millisecondsSinceEpoch - kept.asked;
    final days = switch (kept.show) {
      null => 30,
      final show => show.over ? 7 : 1,
    };
    return age >= Duration(days: days).inMilliseconds ||
        // One has aired since.
        (kept.show?.ahead.any(
              (e) => e.at < kept.asked + age && e.at > kept.asked,
            ) ??
            false);
  }

  Future<void> _keep(Map<Manga, AiringShow?> answers) async {
    final asked = _now().millisecondsSinceEpoch;
    for (final MapEntry(key: manga, value: show) in answers.entries) {
      _kept![manga.id!] = (
        name: manga.name!,
        asked: asked,
        show: _withAired(show, peek(manga)?.show, asked),
      );
    }
    notifyListeners();
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.parent.create(recursive: true);
    await temporary.writeAsString(
      jsonEncode({
        for (final MapEntry(:key, :value) in _kept!.entries)
          '$key': _write(value),
      }),
      flush: true,
    );
    await temporary.rename(file.path);
  }

  /// AniList names only what is to come, and one just aired is still waited for.
  static AiringShow? _withAired(AiringShow? show, AiringShow? kept, int now) {
    if (show == null || kept?.id != show.id) return show;
    final aired = [
      for (final e in kept!.ahead)
        if (e.at <= now &&
            now - e.at < const Duration(days: 3).inMilliseconds &&
            show.ahead.every((other) => other.episode != e.episode))
          e,
    ];
    return (
      id: show.id,
      malId: show.malId,
      title: show.title,
      total: show.total,
      over: show.over,
      ahead: [...aired, ...show.ahead],
    );
  }

  static Airing _read(Map json) => (
    name: json['name'] as String,
    asked: json['asked'] as int,
    show: switch (json['show']) {
      final Map show => (
        id: show['id'] as int,
        malId: show['malId'] as int?,
        title: show['title'] as String,
        total: show['total'] as int?,
        over: show['over'] == true,
        ahead: [
          for (final [episode as int, at as int]
              in (show['ahead'] as List).cast<List>())
            (episode: episode, at: at),
        ],
      ),
      _ => null,
    },
  );

  static Map<String, dynamic> _write(Airing airing) => {
    'name': airing.name,
    'asked': airing.asked,
    if (airing.show case final show?)
      'show': {
        'id': show.id,
        'malId': ?show.malId,
        'title': show.title,
        'total': ?show.total,
        'over': show.over,
        'ahead': [
          for (final (:episode, :at) in show.ahead) [episode, at],
        ],
      },
  };
}

final airingStore = AiringStore();
