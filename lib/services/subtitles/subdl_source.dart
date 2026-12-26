import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';

const _codes = {'zh-Hans': 'ZH', 'zh-Hant': 'ZH_BG'};

/// SubDL, with a key of one's own.
class SubdlSource extends SubtitleSource {
  SubdlSource(this.net, this.key);
  final ServiceNet net;
  final String key;

  @override
  SubtitleSourceId get id => SubtitleSourceId.subdl;

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    final imdb = (await ask.ids).imdb;
    final q = ask.episode;
    final params = {
      'api_key': key,
      'languages': [for (final l in ask.languages) _codes[l] ?? l.toUpperCase()]
          .join(','),
      'subs_per_page': '30',
      'unpack': '1',
      if (imdb != null) 'imdb_id': imdb else 'film_name': q.title,
      'type': q.film ? 'movie' : 'tv',
      if (!q.film) 'season_number': '${q.season}',
      if (!q.film && q.episode != null) 'episode_number': '${q.episode}',
    };
    Object? rows;
    // Without the episode, then without the season, where the narrow finds none.
    for (final dropped in [null, 'episode_number', 'season_number']) {
      if (dropped != null && params.remove(dropped) == null) continue;
      final j = await net.json(
        Uri.https('api.subdl.com', '/api/v1/subtitles', params),
      );
      // It tells of a bad key inside an answer that is 200.
      if (j['status'] == false) {
        final error = '${j['error'] ?? j['message']}';
        if (error.toLowerCase().contains('key')) {
          throw ServiceFailure(ServiceTrouble.keyRefused, error);
        }
      }
      rows = j['subtitles'];
      if ((rows as List?)?.isNotEmpty ?? false) break;
    }
    return [
      for (final release in rows as List? ?? const [])
        for (final f in release['unpack_files'] as List? ?? const [])
          SubtitleHit(
            source: id,
            language: languageOfLabel('${f['language']}', '${f['name']}'),
            name: '${f['name']}',
            url: Uri.parse('https://dl.subdl.com').resolve('${f['url']}'),
            hearingImpaired: f['hi'] == true,
          ),
    ];
  }
}
