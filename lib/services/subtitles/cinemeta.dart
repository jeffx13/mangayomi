import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';

const _host = 'https://v3-cinemeta.strem.io';

/// A show or film of Cinemeta, under its IMDb id.
class CinemetaTitle {
  const CinemetaTitle({
    required this.imdb,
    required this.name,
    required this.film,
    this.poster,
    this.years,
  });

  factory CinemetaTitle.fromJson(Map json) => CinemetaTitle(
    imdb: '${json['id']}',
    name: '${json['name']}',
    film: json['type'] == 'movie',
    poster: json['poster'] as String?,
    years: json['releaseInfo'] as String?,
  );

  final String imdb, name;
  final bool film;
  final String? poster, years;
}

typedef CinemetaEpisode = ({int season, int episode, String name});

/// Titles and episodes by name, in any language, with no key.
class Cinemeta {
  Cinemeta(this.net);
  final ServiceNet net;

  Future<List<CinemetaTitle>> search(String name, {required bool film}) async {
    // It lists a show once, with all its seasons.
    final (_, show) = seasonIn(name);
    final j = await net.json(
      Uri.parse(
        '$_host/catalog/${film ? 'movie' : 'series'}/top/'
        'search=${Uri.encodeComponent(show)}.json',
      ),
    );
    return [
      for (final m in j['metas'] as List? ?? const [])
        CinemetaTitle.fromJson(m as Map),
    ];
  }

  Future<Map?> _meta(String imdb) async =>
      (await net.json(Uri.parse('$_host/meta/series/$imdb.json')))['meta']
          as Map?;

  Future<List<CinemetaEpisode>> episodes(String imdb) async {
    final meta = await _meta(imdb);
    return [
      for (final v in meta?['videos'] as List? ?? const [])
        if (v['season'] is int && v['episode'] is int)
          (
            season: v['season'] as int,
            episode: v['episode'] as int,
            name: '${v['name'] ?? v['title'] ?? ''}',
          ),
    ]..sort(
      (a, b) => a.season != b.season
          ? a.season.compareTo(b.season)
          : a.episode.compareTo(b.episode),
    );
  }

  /// The title [q] means. Where several shows share a name, the one that has
  /// the episode, and for anime the drawn one.
  Future<CinemetaTitle?> find(EpisodeQuery q) async {
    final found = await search(q.title, film: q.film);
    if (found.isEmpty) return null;
    final anime = q.malId != null || q.aniListId != null;
    final number = q.episode ?? 0;
    if (q.film || !(anime || number > 30)) return found.first;
    final some = found.take(3).toList();
    final metas = await Future.wait([
      for (final title in some)
        _meta(title.imdb).then<Map?>((m) => m, onError: (_) => null),
    ]);
    for (var i = 0; i < some.length; i++) {
      final meta = metas[i];
      if (meta == null) continue;
      final regular = (meta['videos'] as List? ?? const [])
          .where((v) => (v['season'] ?? 0) > 0)
          .length;
      final drawn = '${meta['genres']}'.contains('Animation');
      if (regular >= number && (!anime || drawn)) return some[i];
    }
    return found.first;
  }
}
