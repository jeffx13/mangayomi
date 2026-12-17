import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/title_match.dart';

/// A show as Bangumi has it: its [name], in Japanese for a Japanese one, and
/// the [others] it goes by.
typedef _Known = ({String name, List<String> others});

final _han = RegExp(r'\p{Script=Han}', unicode: true);
final _latin = RegExp(r'^[\x20-\x7e‐-”]{5,}$');

/// The anime that [title] names, or null where none goes by exactly that.
///
/// AniList has few shows under their Chinese names; Bangumi has nearly all,
/// with the Japanese one that AniList goes by.
Future<DiscoveryMedia?> findShow(String title) async {
  final name = withoutDub(title);
  final hits = (await searchAnime([name])).single;
  if (_named(name, hits) case final show?) return show;
  if (!_han.hasMatch(name)) return null;
  final known = _knownAs(name, await _bangumi(name));
  if (known == null) return null;
  final names = _aniListNames(known, 2);
  for (final (i, hits) in (await searchAnime(names)).indexed) {
    if (_named(names[i], hits) case final show?) return show;
  }
  return null;
}

/// The anime a viewer may mean by [query]: those called just that, or what
/// Bangumi has for it, then everything else that was found.
Future<List<DiscoveryMedia>> searchShows(String query) async {
  final names = [
    query,
    if (_han.hasMatch(query))
      for (final show in (await _bangumi(query)).take(3))
        ..._aniListNames(show, 1),
  ];
  final found = await searchAnime(names);
  return {
    for (final show in [
      for (final (i, hits) in found.indexed) ?_named(names[i], hits),
      ...found.expand((hits) => hits),
    ])
      if (show.idMal != null) show.id: show,
  }.values.toList();
}

/// What AniList may have [show] under: its own name, and up to [others] in
/// Latin letters, which its search finds better.
List<String> _aniListNames(_Known show, int others) => [
  show.name,
  ...show.others.where(_latin.hasMatch).take(others),
];

/// The one of [hits] called [title]. A name it only also goes by is not
/// enough where its own is of another season: a second season is often given
/// the first one's name as well.
DiscoveryMedia? _named(String title, List<DiscoveryMedia> hits) {
  final key = showKey(title);
  List<ShowKey> own(DiscoveryMedia m) => [
    for (final name in [?m.romaji, ?m.english, ?m.native]) showKey(name),
  ];
  for (final m in hits) {
    if (own(m).contains(key)) return m;
  }
  for (final m in hits) {
    if (m.synonyms.any((name) => showKey(name) == key) &&
        own(m).every(
          (k) =>
              (k.season == 1 || k.season == key.season) &&
              (k.part == 1 || k.part == key.part),
        )) {
      return m;
    }
  }
  return null;
}

/// The one of [shows] called [title], or the only one whose name goes on
/// after it: "我独自升级 第二季" is "我独自升级 第二季 -起于暗影-".
_Known? _knownAs(String title, List<_Known> shows) {
  final key = showKey(title);
  Iterable<ShowKey> names(_Known show) =>
      [show.name, ...show.others].map(showKey);
  for (final show in shows) {
    if (names(show).contains(key)) return show;
  }
  if (key.season == 1) return null;
  final longer = [
    for (final show in shows)
      if (names(show).any(
        (k) =>
            k.season == key.season &&
            k.part == key.part &&
            k.name.startsWith(key.name),
      ))
        show,
  ];
  return longer.length == 1 ? longer.single : null;
}

/// Bangumi's shows for [title], asked for as it writes seasons: "第3季" as
/// "第三季", and the first one without.
Future<List<_Known>> _bangumi(String title) async {
  final keyword = title.replaceAllMapped(
    RegExp(r'\s*第\s*([0-9]+|[一二三四五六七八九十]+)\s*季'),
    (m) {
      final season = ordinalIn(m);
      final digits = season <= 10 ? '零一二三四五六七八九十'[season] : '$season';
      return season == 1 ? '' : ' 第$digits季';
    },
  );
  final response = await http
      .post(
        Uri.https('api.bgm.tv', '/v0/search/subjects', {'limit': '8'}),
        headers: const {
          'Content-Type': 'application/json',
          'User-Agent': 'Mangayomi',
        },
        body: jsonEncode({
          'keyword': keyword.trim(),
          'sort': 'match',
          'filter': {
            'type': [2],
          },
        }),
      )
      .timeout(const Duration(seconds: 30));
  final answer = jsonDecode(utf8.decode(response.bodyBytes));
  if (answer is! Map || answer['data'] is! List) {
    throw FormatException('Not a list of shows', '$answer');
  }
  return [
    for (final show in answer['data'] as List)
      if (show case {'name': final String name})
        (
          name: name,
          others: [
            if (show case {'name_cn': final String chinese}) chinese,
            if (show['infobox'] case final List box)
              for (final row in box)
                if (row case {'key': '别名', 'value': final value})
                  for (final other in value is List ? value : [value])
                    if (other case String() || {'v': String()})
                      other is Map ? other['v'] as String : other as String,
          ],
        ),
  ];
}
