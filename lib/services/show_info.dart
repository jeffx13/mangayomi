import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _limit = Duration(seconds: 20);

/// The episodes of titles' shows, from AniZip; kept on the device for a week,
/// a day while the show is running.
class ShowInfoStore {
  ShowInfoStore({
    this._directory = getApplicationCacheDirectory,
    this._now = DateTime.now,
    AiringStore? shows,
  }) : _shows = shows ?? airingStore;

  final Future<Directory> Function() _directory;
  final DateTime Function() _now;
  final AiringStore _shows;
  final _memory = <int, ShowInfo>{};
  final _asking = <int, Future<ShowInfo?>>{};

  /// What is kept is for another title under a reused id, or for a show the
  /// viewer has since replaced.
  bool _isOf(ShowInfo info, Manga manga) {
    final pick = _shows.pickOf(manga.id!);
    return info.name == manga.name &&
        (pick == null || info.malId == pick.malId);
  }

  ShowInfo? peek(Manga manga) {
    final info = _memory[manga.id];
    return info != null && _isOf(info, manga) ? info : null;
  }

  Future<File> _file(int mangaId) async =>
      File(p.join((await _directory()).path, 'episode_info', '$mangaId.json'));

  /// What is kept for [manga], however old; asks nothing.
  Future<ShowInfo?> load(Manga manga) async {
    if (peek(manga) case final info?) return info;
    try {
      final file = await _file(manga.id!);
      final info = ShowInfo.fromJson(jsonDecode(await file.readAsString()));
      if (!_isOf(info, manga)) return null;
      return _memory[manga.id!] = info;
    } catch (_) {
      // None yet, or unreadable: asked for again.
      return null;
    }
  }

  /// [load], asking the web again once that is too old or [manga] is another
  /// show by now. A failure leaves what was kept.
  Future<ShowInfo?> refresh(Manga manga) async {
    await _shows.refresh([manga]);
    final show = _shows.peek(manga)?.show;
    final kept = await load(manga);
    if (show == null) return kept;
    if (kept != null && kept.aniListId == show.id) {
      final age = _now().millisecondsSinceEpoch - kept.fetchedAt;
      if (age < Duration(days: show.over ? 7 : 1).inMilliseconds) return kept;
    }
    return _asking[manga.id!] ??= _ask(manga, show)
        .then<ShowInfo?>((info) => _keep(manga.id!, info))
        .catchError((Object error) {
          AppLogger.log('[episodes] $error', logLevel: LogLevel.warning);
          return kept;
        })
        // Not an arrow: waiting for the future it removes would never end.
        .whenComplete(() {
          _asking.remove(manga.id);
        });
  }

  Future<ShowInfo> _keep(int mangaId, ShowInfo info) async {
    _memory[mangaId] = info;
    try {
      final file = await _file(mangaId);
      await file.parent.create(recursive: true);
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode(info.toJson()), flush: true);
      await temporary.rename(file.path);
    } catch (error) {
      AppLogger.log('[episodes] $error', logLevel: LogLevel.warning);
    }
    return info;
  }

  Future<ShowInfo> _ask(Manga manga, AiringShow show) async {
    final response = await http
        .get(
          Uri.https('api.ani.zip', '/mappings', {'anilist_id': '${show.id}'}),
          headers: const {'User-Agent': metadataApiUserAgent},
        )
        .timeout(_limit);
    if (response.statusCode != 200 && response.statusCode != 404) {
      throw http.ClientException('AniZip answered ${response.statusCode}');
    }
    final answer = response.statusCode == 404
        ? const {}
        : jsonDecode(utf8.decode(response.bodyBytes)) as Map;
    return ShowInfo(
      name: manga.name!,
      fetchedAt: _now().millisecondsSinceEpoch,
      malId: show.malId ?? (answer['mappings'] as Map?)?['mal_id'] as int?,
      aniListId: show.id,
      showTitle: show.title,
      names: [...?(answer['titles'] as Map?)?.values.whereType<String>()],
      episodes: readEpisodes(answer),
    );
  }
}

/// The numbered episodes in an answer of AniZip's; its specials ("S1") are
/// left out.
List<WebEpisode> readEpisodes(Map answer) {
  final episodes = <WebEpisode>[];
  for (final MapEntry(:key, :value)
      in (answer['episodes'] as Map? ?? const {}).entries) {
    final number = int.tryParse('$key');
    if (number == null || value is! Map) continue;
    final aired = DateTime.tryParse(
      '${value['airDateUtc'] ?? value['airDate'] ?? value['airdate']}',
    );
    episodes.add(
      WebEpisode(
        number: number,
        inSeason: value['episodeNumber'] as int?,
        absolute: value['absoluteEpisodeNumber'] as int?,
        titles: {
          if (value['title'] case final Map titles)
            for (final MapEntry(:key, :value) in titles.entries)
              if (value is String) '$key': value,
        },
        image: value['image'] as String?,
        airedAt: aired?.millisecondsSinceEpoch,
      ),
    );
  }
  return episodes..sort((a, b) => a.number.compareTo(b.number));
}

final showInfoStore = ShowInfoStore();
