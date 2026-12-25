/// Bangumi (api.bgm.tv): free, without a key, and it knows Chinese shows.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mangayomi/utils/app_identity.dart';

/// Bangumi's numbers for what a subject is.
const bangumiBook = 1, bangumiAnime = 2, bangumiLive = 6;

/// A subject: its [name], in Japanese for a Japanese show, the [chinese] one,
/// and all the [others] it goes by. Each season is a subject of its own.
typedef BangumiSubject = ({
  int id,
  String name,
  String? chinese,
  List<String> others,
  int type,
  String platform,
});

/// [sort] counts through the seasons of a show, [ep] within one; [day] is the
/// one in China, null where unknown.
typedef BangumiEpisode = ({int sort, int ep, DateTime? day, String name});

const _headers = {'Content-Type': 'application/json', 'User-Agent': appName};
const _limit = Duration(seconds: 30);
const _page = 100;

Future<List<BangumiSubject>> searchBangumi(
  String keyword, {
  List<int> kinds = const [bangumiAnime, bangumiLive],
  int limit = 20,
}) async {
  final response = await http
      .post(
        Uri.https('api.bgm.tv', '/v0/search/subjects', {'limit': '$limit'}),
        headers: _headers,
        body: jsonEncode({
          'keyword': keyword,
          'sort': 'match',
          'filter': {'type': kinds},
        }),
      )
      .timeout(_limit);
  return [
    for (final show in _answer(response)['data'] as List)
      if (show case {'name': final String name})
        (
          id: show['id'] as int? ?? 0,
          name: name,
          chinese: switch (show['name_cn']) {
            final String chinese when chinese.isNotEmpty => chinese,
            _ => null,
          },
          others: [
            if (show case {'name_cn': final String chinese}) chinese,
            if (show['infobox'] case final List box)
              for (final row in box)
                if (row case {'key': '别名', 'value': final value})
                  for (final other in value is List ? value : [value])
                    if (other case String() || {'v': String()})
                      other is Map ? other['v'] as String : other as String,
          ],
          type: show['type'] as int? ?? bangumiAnime,
          platform: show['platform'] as String? ?? '',
        ),
  ];
}

/// The episodes of a subject, without its specials.
Future<List<BangumiEpisode>> episodesOfBangumi(int subjectId) async {
  final episodes = <BangumiEpisode>[];
  for (var offset = 0; ; offset += _page) {
    final response = await http
        .get(
          Uri.https('api.bgm.tv', '/v0/episodes', {
            'subject_id': '$subjectId',
            'type': '0',
            'limit': '$_page',
            'offset': '$offset',
          }),
          headers: _headers,
        )
        .timeout(_limit);
    final answer = _answer(response);
    final rows = answer['data'] as List;
    for (final row in rows) {
      if (row case {'sort': final num sort} when sort == sort.truncate()) {
        final chinese = row['name_cn'] as String? ?? '';
        episodes.add((
          sort: sort.toInt(),
          ep: (row['ep'] as num?)?.toInt() ?? 0,
          day: _day(row['airdate']),
          name: chinese.isNotEmpty ? chinese : row['name'] as String? ?? '',
        ));
      }
    }
    if (rows.isEmpty || offset + _page >= (answer['total'] as int? ?? 0)) {
      return episodes;
    }
  }
}

/// An answer with its list under "data". One that failed throws what one that
/// takes too long does, and having had enough what being offline does.
Map<Object?, Object?> _answer(http.Response response) {
  final status = response.statusCode;
  if (status >= 500) throw TimeoutException('Bangumi answered $status');
  if (status == 429) throw http.ClientException('Bangumi has had enough');
  final answer = jsonDecode(utf8.decode(response.bodyBytes));
  if (answer is! Map || answer['data'] is! List) {
    throw FormatException('Not a list from Bangumi', '$answer');
  }
  return answer;
}

/// Empty, or 2099-12-31, where no one knows.
DateTime? _day(Object? airdate) {
  final day = DateTime.tryParse('$airdate');
  return day == null || day.year >= 2099 ? null : day;
}
