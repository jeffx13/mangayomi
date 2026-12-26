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

  /// The name with the year it began.
  String get label =>
      [name, ?RegExp(r'\d{4}').firstMatch(years ?? '')?[0]].join(' · ');
}

typedef CinemetaEpisode = ({int season, int episode, String name});

/// What a series is: its [episodes] in order, whether it is [drawn], and how
/// many [minutes] an episode takes. A film has no episodes, and takes those
/// itself.
typedef CinemetaAbout = ({
  List<CinemetaEpisode> episodes,
  bool drawn,
  int? minutes,
});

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

  Future<Map?> _meta(String imdb, {bool film = false}) async =>
      (await net.json(
            Uri.parse('$_host/meta/${film ? 'movie' : 'series'}/$imdb.json'),
          ))['meta']
          as Map?;

  Future<List<CinemetaEpisode>> episodes(String imdb) async =>
      (await about(imdb, film: false)).episodes;

  Future<CinemetaAbout> about(String imdb, {required bool film}) async {
    final meta = await _meta(imdb, film: film);
    final time = RegExp(r'(?:(\d+)\s*h)?\s*(?:(\d+)\s*min)?')
        .firstMatch('${meta?['runtime'] ?? ''}');
    final minutes =
        60 * int.parse(time?[1] ?? '0') + int.parse(time?[2] ?? '0');
    return (
      episodes:
          [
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
          ),
      drawn: _isDrawn(meta),
      minutes: minutes > 0 ? minutes : null,
    );
  }

  static bool _isDrawn(Map? meta) => '${meta?['genres']}'.contains('Animation');

  /// The title [q] means. Where several shows share a name, the one that has
  /// the episode, and is drawn or not as the source says.
  Future<CinemetaTitle?> find(EpisodeQuery q) async {
    final found = await search(q.title, film: q.film);
    if (found.isEmpty) return null;
    final drawn = q.isAnime;
    final number = q.episode ?? 0;
    if (q.film || drawn == null && number <= 30) return found.first;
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
      if (regular >= number && (drawn == null || _isDrawn(meta) == drawn)) {
        return some[i];
      }
    }
    return found.first;
  }
}
