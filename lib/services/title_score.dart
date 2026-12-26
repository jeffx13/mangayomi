import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/discovery/anilist_client.dart';
import 'package:mangayomi/services/discovery/bangumi.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/trackers/anilist_values.dart';
import 'package:mangayomi/services/trackers/kitsu.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// A score out of ten as it is written everywhere.
String starScore(double outOfTen) => '★ ${outOfTen.toStringAsFixed(1)}';

/// The linked entry whose score a title shows: AniList's, else MyAnimeList's,
/// else Kitsu's, else Bangumi's.
Track? scoredLink(Iterable<Track> tracks) {
  for (final service in const [
    TrackerProviders.anilist,
    TrackerProviders.myAnimeList,
    TrackerProviders.kitsu,
    TrackerProviders.bangumi,
  ]) {
    for (final track in tracks) {
      if (track.syncId == service.syncId &&
          (track.mediaId ?? 0) > 0 &&
          (track.season ?? 1) <= 1) {
        return track;
      }
    }
  }
  return null;
}

/// The average score of each title, kept a month, and a few days where nobody
/// scores it yet.
class TitleScores {
  TitleScores({
    this._directory = getApplicationSupportDirectory,
    this._now = DateTime.now,
  });

  final Future<Directory> Function() _directory;
  final DateTime Function() _now;
  Future<Map<String, dynamic>>? _kept;

  Future<File> _file() async =>
      File(p.join((await _directory()).path, 'title_scores.json'));

  /// What [_kept] has read, to answer without a wait.
  Map<String, dynamic>? _read;

  Future<Map<String, dynamic>> _load() =>
      _kept ??= _readFile().then((read) => _read = read);

  Future<Map<String, dynamic>> _readFile() async {
    try {
      final file = await _file();
      if (await file.exists()) {
        return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      }
    } catch (e, stack) {
      AppLogger.log('scores not read: $e\n$stack', logLevel: LogLevel.warning);
    }
    return <String, dynamic>{};
  }

  // A name too: a deleted title's id can be another's later.
  static String _by(Manga manga, Track? link) =>
      link == null ? 'name:${manga.name}' : '${link.syncId}:${link.mediaId}';

  /// What [entry] says of the title known by [by]; fresh while it need not be
  /// asked again.
  ({double? score, bool fresh})? _told(Object? entry, String by) {
    if (entry
        case {'by': final String was, 'at': final int at, 'score': final score}
        when was == by) {
      final age = _now().difference(DateTime.fromMillisecondsSinceEpoch(at));
      return (
        score: (score as num?)?.toDouble(),
        fresh: age.inDays < (score == null ? 3 : 30),
      );
    }
    return null;
  }

  /// The answer already at hand; null where it has to be asked for.
  ({double? score})? kept(Manga manga, Iterable<Track> tracks) {
    final told = _told(_read?['${manga.id}'], _by(manga, scoredLink(tracks)));
    return told != null && told.fresh ? (score: told.score) : null;
  }

  /// Null where nobody scores it, or no one could be asked. [meanOfMal] is
  /// MyAnimeList's, which only its account can ask; [byName] looks a title up
  /// that has no link.
  Future<double?> scoreOf(
    Manga manga,
    Iterable<Track> tracks, {
    Future<double?> Function(int id)? meanOfMal,
    bool byName = true,
  }) async {
    final link = scoredLink(tracks);
    final by = _by(manga, link);
    final kept = await _load();
    final key = '${manga.id}';
    final told = _told(kept[key], by);
    if (told != null && told.fresh) return told.score;
    try {
      final score = await _ask(manga, link, meanOfMal, byName: byName);
      kept[key] = {
        'by': by,
        'at': _now().millisecondsSinceEpoch,
        'score': score,
      };
      await _write(kept);
      return score;
    } catch (e) {
      AppLogger.log('no score for ${manga.name}: $e');
      return told?.score;
    }
  }

  Future<void> _writing = Future.value();

  Future<void> _write(Map<String, dynamic> kept) =>
      _writing = _writing.then((_) async {
        try {
          final file = await _file();
          await file.parent.create(recursive: true);
          final temporary = File('${file.path}.tmp');
          await temporary.writeAsString(jsonEncode(kept), flush: true);
          await temporary.rename(file.path);
        } catch (e) {
          AppLogger.log('scores not kept: $e', logLevel: LogLevel.warning);
        }
      });

  Future<double?> _ask(
    Manga manga,
    Track? link,
    Future<double?> Function(int id)? meanOfMal, {
    required bool byName,
  }) async {
    final anime = manga.itemType == ItemType.anime;
    final linked = switch (link?.syncId) {
      null => null,
      final id when id == TrackerProviders.anilist.syncId => await _anilistById(
        link!.mediaId!,
      ),
      final id when id == TrackerProviders.myAnimeList.syncId =>
        await meanOfMal?.call(link!.mediaId!),
      final id when id == TrackerProviders.bangumi.syncId =>
        await scoreOfBangumi(link!.mediaId!),
      _ => await _kitsuById(link!.mediaId!, anime: anime),
    };
    if (linked != null && linked > 0) return linked;
    final name = withoutDub(manga.name ?? '');
    if (name.isEmpty || !byName) return null;
    final found = await _anilistByName(name, anime: anime);
    if (found != null) return found;
    final chinese =
        (manga.lang ?? '').startsWith('zh') &&
        RegExp(r'\p{Script=Han}', unicode: true).hasMatch(name);
    return chinese ? _bangumi(name, anime: anime) : null;
  }

  Future<double?> _anilistById(int id) async {
    final data = await anilistQuery(
      r'query($id: Int) { Media(id: $id) { averageScore } }',
      {'id': id},
    );
    return anilistAverageOutOfTen(data?['Media']?['averageScore']);
  }

  Future<double?> _anilistByName(String name, {required bool anime}) async {
    final data = await anilistQuery(
      '''
query(\$name: String) {
  Page(perPage: 8) {
    media(search: \$name, type: ${anime ? 'ANIME' : 'MANGA'}, sort: SEARCH_MATCH) {
      title { romaji english native }
      synonyms
      averageScore
    }
  }
}''',
      {'name': name},
    );
    final wanted = normalizeTitle(name);
    for (final media in data?['Page']?['media'] as List? ?? const []) {
      final names = [
        ...(media['title'] as Map? ?? const {}).values,
        ...media['synonyms'] as List? ?? const [],
      ];
      // Only the very name: a score of another show would be worse than none.
      if (names.any((n) => n is String && normalizeTitle(n) == wanted)) {
        return anilistAverageOutOfTen(media['averageScore']);
      }
    }
    return null;
  }

  Future<double?> _kitsuById(int id, {required bool anime}) async {
    final response = await http
        .get(
          Uri.https('kitsu.app', '/api/edge/${anime ? 'anime' : 'manga'}/$id'),
        )
        .timeout(const Duration(seconds: 15));
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    return kitsuRatingOutOfTen(data?['data']?['attributes']?['averageRating']);
  }

  Future<double?> _bangumi(String name, {required bool anime}) async {
    final subjects = await searchBangumi(
      name,
      kinds: anime ? const [bangumiAnime, bangumiLive] : const [bangumiBook],
      limit: 8,
    );
    final wanted = normalizeTitle(name);
    for (final subject in subjects) {
      final names = [subject.name, ?subject.chinese, ...subject.others];
      if (names.any((n) => normalizeTitle(n) == wanted)) {
        return scoreOfBangumi(subject.id);
      }
    }
    return null;
  }
}

final titleScores = TitleScores();
