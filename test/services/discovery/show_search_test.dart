import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/source_queries.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/show_search.dart';

Map<String, Object?> _show(
  int malId,
  String romaji,
  String native, [
  List<String> synonyms = const [],
]) => {
  'id': malId + 100000,
  'idMal': malId,
  'title': {'romaji': romaji, 'native': native},
  'synonyms': synonyms,
};

Map<String, Object?> _known(
  String name,
  String chinese, [
  List<String> aliases = const [],
]) => {
  'name': name,
  'name_cn': chinese,
  'infobox': [
    {'key': '中文名', 'value': chinese},
    {
      'key': '别名',
      'value': [
        for (final alias in aliases) {'v': alias},
      ],
    },
  ],
};

final _titan2 = _show(25777, 'Shingeki no Kyojin Season 2', '進撃の巨人 Season２');

void main() {
  setUp(ServiceAvailability.forget);

  /// Runs [body] against an AniList and a Bangumi that know what they are
  /// given, by the words they are asked for; returns what each was asked.
  Future<(T, List<String>)> against<T>(
    Future<T> Function() body, {
    Map<String, List<Object>> aniList = const {},
    Map<String, List<Object>> bangumi = const {},
    bool silent = false,
  }) async {
    final asked = <String>[];
    http.Response json(Object body) => http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map;
      if (request.url.host == 'api.bgm.tv') {
        asked.add('bangumi: ${body['keyword']}');
        if (silent) return http.Response('', 504);
        return json({'data': bangumi[body['keyword']] ?? const []});
      }
      final names = body['variables'] as Map;
      asked.add('anilist: ${names.values.join(', ')}');
      return json({
        'data': {
          for (final MapEntry(:key, :value) in names.entries)
            key: {'media': aniList[value] ?? const []},
        },
      });
    });
    return (await http.runWithClient(body, () => client), asked);
  }

  test('each source is searched under the name in its language', () async {
    final queries = SourceQueries(
      'Sousou no Frieren',
      const TitleNames(english: 'Frieren', native: '葬送のフリーレン'),
      itemType: ItemType.anime,
    );
    final (names, asked) = await against(
      () async => [
        for (final lang in ['zh-Hans', 'en', 'ja', 'all', 'zh'])
          await queries.forLanguage(lang),
      ],
      bangumi: {
        '葬送のフリーレン': [_known('葬送のフリーレン', '葬送的芙莉莲')],
      },
    );
    expect(names, [
      '葬送的芙莉莲',
      'Frieren',
      '葬送のフリーレン',
      'Sousou no Frieren',
      '葬送的芙莉莲',
    ]);
    expect(asked, ['bangumi: 葬送のフリーレン']);
  });

  test('a title AniList knows takes one request', () async {
    final (show, asked) = await against(
      () => findShow('Frieren: Beyond Journey’s End (Dub)'),
      aniList: {
        'Frieren: Beyond Journey’s End': [
          _show(59978, 'Sousou no Frieren 2nd Season', '葬送のフリーレン 第2期'),
          _show(52991, 'Sousou no Frieren', '葬送のフリーレン', [
            "Frieren: Beyond Journey's End",
          ]),
        ],
      },
    );
    expect(show?.idMal, 52991);
    expect(asked, ['anilist: Frieren: Beyond Journey’s End']);
  });

  test('a Chinese title is found by the names Bangumi has', () async {
    final (show, asked) = await against(
      () => findShow('进击的巨人第2季'),
      aniList: {
        '進撃の巨人 Season 2': [
          _show(38524, 'Shingeki no Kyojin Season 3 Part 2', '進撃の巨人 Season３'),
        ],
        'Shingeki no Kyojin Season 2': [_titan2],
      },
      bangumi: {
        '进击的巨人 第二季': [
          _known('進撃の巨人', '进击的巨人'),
          _known('進撃の巨人 Season 2', '进击的巨人 第二季', [
            '自由之翼',
            'Shingeki no Kyojin Season 2',
          ]),
        ],
      },
    );
    expect(show?.idMal, 25777);
    expect(asked, [
      'anilist: 进击的巨人第2季',
      'bangumi: 进击的巨人 第二季',
      'anilist: 進撃の巨人 Season 2, Shingeki no Kyojin Season 2',
    ]);
  });

  test('of several, those only Bangumi knows are left out where it does not '
      'answer', () async {
    const names = ['进击的巨人第2季', '无名', 'One Piece', 'Nobody Knows'];
    final (shows, asked) = await against(
      () => findShows(names),
      aniList: {
        'One Piece': [_show(21, 'One Piece', 'ワンピース')],
      },
      silent: true,
    );
    expect(shows.map((name, show) => MapEntry(name, show?.idMal)), {
      'One Piece': 21,
      'Nobody Knows': null,
    });
    // Not asked again for the next one.
    expect(asked.where((words) => words.startsWith('bangumi')), hasLength(1));
  });

  test("a second season with the first one's name is not it", () async {
    final (show, _) = await against(
      () => findShow('我推的孩子'),
      aniList: {
        '我推的孩子': [
          _show(55791, 'Oshi no Ko 2nd Season', '【推しの子】第2期', ['我推的孩子']),
          _show(52034, 'Oshi no Ko', '【推しの子】', ['我推的孩子']),
        ],
      },
    );
    expect(show?.idMal, 52034);
  });

  test('a season is told by its number alone where its name goes on', () async {
    final (show, _) = await against(
      () => findShow('我独自升级第2季'),
      aniList: {
        '俺だけレベルアップな件 Season 2': [
          _show(58567, 'Ore dake Level Up na Ken', '俺だけレベルアップな件 Season 2'),
        ],
      },
      bangumi: {
        '我独自升级 第二季': [
          _known('俺だけレベルアップな件', '我独自升级'),
          _known('俺だけレベルアップな件 Season 2', '我独自升级 第二季 -起于暗影-'),
        ],
      },
    );
    expect(show?.idMal, 58567);
  });

  test('another show is none, and Bangumi is asked in Chinese only', () async {
    final (show, asked) = await against(
      () => findShow('One Piece'),
      aniList: {
        'One Piece': [_show(1, 'One Piece Film: Red', 'ONE PIECE FILM RED')],
      },
    );
    expect(show, isNull);
    expect(asked, hasLength(1));
  });

  test('a search lists the shows it names first, each once', () async {
    final (shows, _) = await against(
      () => searchShows('巨人'),
      aniList: {
        '巨人': [_show(16498, 'Shingeki no Kyojin', '進撃の巨人'), _titan2],
        '進撃の巨人 Season 2': [_titan2],
        '巨人族': [_show(7, 'Kyojinzoku no Hanayome', '巨人族の花嫁')],
      },
      bangumi: {
        '巨人': [_known('進撃の巨人 Season 2', '进击的巨人 第二季'), _known('巨人族', '巨人族')],
      },
    );
    expect([for (final s in shows) s.idMal], [25777, 16498, 7]);
  });
}
