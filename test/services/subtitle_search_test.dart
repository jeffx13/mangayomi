import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/series_memory.dart';
import 'package:mangayomi/services/subtitles/opensubtitles_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_lines.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_search.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_text.dart';
import 'package:mangayomi/services/subtitles/xunlei_source.dart';

/// Twenty lines of [text], as an SRT.
String _srt(String text) =>
    [for (var i = 10; i < 30; i++) '$i\n00:00:$i,000 --> 00:00:$i,900\n$text\n']
        .join('\n');

const _chinese = '我们的时间到了，你为什么还在这里呢？';
const _japanese = 'これはテストの字幕です。どうもありがとうございます。';

/// Cinemeta, OpenSubtitles and Xunlei with invented answers.
ServiceNet _net() => ServiceNet(
  client: MockClient((request) async {
    http.Response json(Object body) =>
        http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
    final uri = request.url;
    if (uri.path.contains('/catalog/')) {
      return json({
        'metas': [
          {'id': 'tt1', 'name': 'Show', 'type': 'series'},
        ],
      });
    }
    if (uri.host.startsWith('opensubtitles')) return http.Response('no', 403);
    if (uri.host.startsWith('api-shoulei')) {
      Map<String, Object> row(String name, String language, int length) => {
        'name': name,
        'languages': [language],
        'url': 'https://files.example/${Uri.encodeComponent(name)}',
        'duration': length,
      };
      return json({
        'data': [
          row('Show 05.srt', '简体', 1400000),
          row('Show 05 (1).srt', '简体', 1400000),
          row('Show.05.eng.srt', '英语', 400000),
          row('Show 04.srt', '简体', 1400000),
          row('Other 05.srt', '简体', 1400000),
          row('Show 05.chs.srt', '简体', 400000),
        ],
      });
    }
    // The best row lies about its language.
    return http.Response.bytes(
      utf8.encode(
        _srt(uri.path.endsWith('Show%2005.srt') ? _japanese : _chinese),
      ),
      200,
    );
  }),
);

/// Keeps the names it was asked with.
class _Names extends SubtitleSource {
  List<String> names = const [];

  @override
  SubtitleSourceId get id => SubtitleSourceId.gestdown;

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    names = (await ask.ids).names;
    return const [];
  }
}

void main() {
  late Directory cache;
  final memory = <String, Map<String, dynamic>>{};

  setUp(() {
    cache = Directory.systemTemp.createTempSync('subtitles_test');
    memory.clear();
    SeriesMemory.read = (series, kind) => memory['$series $kind'];
    SeriesMemory.write = (series, kind, value) =>
        memory['$series $kind'] = value!;
  });
  tearDown(() => cache.deleteSync(recursive: true));

  SubtitleSearch search(int episode) {
    final net = _net();
    return SubtitleSearch(
      episode: EpisodeQuery(
        names: const ['Show'],
        episode: episode,
        seriesId: 1,
      ),
      length: const Duration(seconds: 1420),
      languages: const ['zh-Hans', 'en'],
      sources: [XunleiSource(net), OpenSubtitlesSource(net)],
      net: net,
      cache: () async => cache,
      options: const SubtitleOptions(),
    );
  }

  test('rows are ranked, a failing source is told on its own', () async {
    final found = search(5);
    await found.search();
    expect(found.hits.map((h) => h.name), [
      'Show 05.srt',
      'Show 05.chs.srt',
      'Show.05.eng.srt',
    ]);
    expect(found.sources.first.state, SubtitleSourceState.done);
    expect(found.sources.last.failure!.trouble, ServiceTrouble.keyRefused);
  });

  test('a file in another language is said so and the next taken', () async {
    final found = search(5);
    await found.search();
    final wrong = found.hits.first;
    final file = await found.take(wrong);
    expect(wrong.problem, SubtitleProblem.otherLanguage);
    expect(file!.hit.name, 'Show 05.chs.srt');
    expect(file.lines, hasLength(20));
    expect(File(file.path).readAsStringSync(), contains(_chinese));
    expect(memory['1 subtitles']!['source'], 'xunlei');
    expect(memory['1 subtitles']!['language'], 'zh-Hans');
  });

  SubtitleSearch one(
    Future<http.Response> Function(http.Request request) answer, {
    int episode = 5,
  }) {
    final net = ServiceNet(client: MockClient(answer));
    return SubtitleSearch(
      episode: EpisodeQuery(
        names: const ['Show'],
        episode: episode,
        seriesId: 1,
      ),
      languages: const ['en'],
      sources: const [],
      net: net,
      cache: () async => cache,
      options: const SubtitleOptions(),
    );
  }

  SubtitleHit hit(String name) => SubtitleHit(
    source: SubtitleSourceId.openSubtitles,
    language: 'en',
    name: name,
    url: Uri.parse('https://files.example/$name'),
  );

  test('a broken archive is passed over, and can be tapped again', () async {
    var down = true;
    final found = one((request) async {
      if (request.url.path.endsWith('bad.srt.gz')) {
        return http.Response.bytes([0x1F, 0x8B, 1, 2, 3], 200);
      }
      if (down) throw http.ClientException('offline', request.url);
      return http.Response(_srt('the words'), 200);
    });
    final bad = hit('bad.srt.gz'), good = hit('good.srt');
    found.hits.addAll([bad, good]);
    expect(await found.take(bad), isNull);
    expect(bad.problem, SubtitleProblem.broken);
    down = false;
    expect((await found.take(good))!.hit, good);
  });

  test('a pack without the episode is not taken for it', () async {
    final zip = ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile.string('Show.S01E01.srt', _srt('a')))
        ..addFile(ArchiveFile.string('Show.S01E02.srt', _srt('b'))),
    );
    final found = one((_) async => http.Response.bytes(zip, 200));
    final pack = hit('pack.zip');
    found.hits.add(pack);
    expect(await found.take(pack), isNull);
  });

  test(
    'the next episode still knows the name the title was found by',
    () async {
      Future<List<String>> names(int episode) async {
        final asked = _Names();
        final net = _net();
        final search = SubtitleSearch(
          episode: EpisodeQuery(
            names: const ['节目'],
            episode: episode,
            seriesId: 1,
          ),
          languages: const ['en'],
          sources: [asked],
          net: net,
          cache: () async => cache,
          options: const SubtitleOptions(),
        );
        await search.search();
        await search.remember(hit('x.srt'));
        return asked.names;
      }

      expect(await names(1), contains('Show'));
      expect(await names(2), contains('Show'));
    },
  );

  test('the next episode goes on from one picked in another list', () async {
    final net = _net();
    SubtitleSearch asking(
      EpisodeQuery episode, {
      EpisodeQuery? playing,
      String? imdb,
    }) => SubtitleSearch(
      episode: episode,
      playing: playing,
      imdb: imdb,
      languages: const ['en'],
      sources: const [],
      net: net,
      cache: () async => cache,
      options: const SubtitleOptions(),
    );
    (int, int?) at(SubtitleSearch search) =>
        (search.episode.season, search.episode.episode);

    const playing = EpisodeQuery(
      names: ['Show: The Fifth Arc'],
      episode: 3,
      seriesId: 1,
    );
    final picked = asking(
      const EpisodeQuery(names: ['Show'], season: 5, episode: 4, seriesId: 1),
      playing: playing,
      imdb: 'tt5',
    );
    await picked.search();
    await picked.remember(hit('x.srt'));

    final next = asking(playing.shifted(1));
    expect(at(next), (5, 5));
    expect(next.show!.imdb, 'tt5');
    await next.search();
    await next.remember(hit('y.srt'));
    expect(at(asking(playing.shifted(2))), (5, 6));
    // Another season of the source is not the one picked.
    expect(at(asking(playing.shifted(0, season: 2))), (2, 3));
  });

  test('only an answer without the episode counts as one it lacks', () async {
    var down = true;
    SubtitleSearch found() {
      final net = ServiceNet(
        client: MockClient((request) async {
          if (down) throw http.ClientException('offline', request.url);
          return http.Response('{}', 200);
        }),
      );
      return SubtitleSearch(
        episode: const EpisodeQuery(names: ['Show'], episode: 5, seriesId: 1),
        languages: const ['en'],
        sources: [OpenSubtitlesSource(net)],
        net: net,
        cache: () async => cache,
        options: const SubtitleOptions(),
      );
    }

    memory['1 subtitles'] = {'language': 'en', 'season': 1, 'imdb': 'tt1'};
    expect(await found().auto(), isNull);
    expect(found().wantedByItself, 'en');
    down = false;
    expect(await found().auto(), isNull);
    expect(found().wantedByItself, isNull);
  });

  test('a key in an address never reaches the log', () {
    final failure = ServiceFailure.of(
      http.ClientException(
        'refused',
        Uri.parse('https://api.example/s?api_key=SECRET&q=1'),
      ),
    );
    expect('$failure', isNot(contains('SECRET')));
  });

  test('the language of a text is told by its letters', () {
    expect(languageOfText(_japanese * 5), 'ja');
    expect(languageOfText('我們的時間到了你為什麼' * 20), 'zh-Hant');
  });

  test('subtitle files come out of a zip, a 7z gives none', () async {
    final zip = ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile.string('a/x.srt', _srt('a')))
        ..addFile(ArchiveFile.string('readme.txt', 'no')),
    );
    expect((await subtitleFilesIn(zip, 'x.zip')).map((f) => f.name), [
      'a/x.srt',
    ]);
    expect(await subtitleFilesIn([0x37, 0x7A, 0xBC, 0xAF, 0], 'x.7z'), isEmpty);
  });

  test('lines of SRT, VTT and ASS, two languages told apart', () {
    final srt = parseSubtitleLines(
      '1\n00:00:01,500 --> 00:00:02,000\n<i>你好</i>\nHello\n',
    );
    expect(srt.single.start, const Duration(milliseconds: 1500));
    expect((srt.single.text, srt.single.second), ('你好', 'Hello'));
    final vtt = parseSubtitleLines(
      'WEBVTT\n\n00:01.000 --> 00:02.000 line:0\nOne,\ntwo\n',
    );
    expect((vtt.single.text, vtt.single.second), ('One,\ntwo', null));
    final ass = parseSubtitleLines(
      '[Events]\n'
      'Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, '
      'Effect, Text\n'
      'Dialogue: 0,0:00:03.00,0:00:04.00,D,,0,0,0,,{\\pos(1,2)}Yes, sir\\N是的\n'
      'Dialogue: 0,0:00:01.00,0:00:02.00,D,,0,0,0,,{\\p1}m 0 0 l 9 9{\\p0}\n',
    );
    expect((ass.single.text, ass.single.second), ('Yes, sir', '是的'));
  });

  test('a title that names its season is asked for without it', () {
    expect(XunleiSource.queryOf('庆余年 第二季', 2, 10, false), '庆余年 第2季 10');
  });

  test('a name says its season and episode', () {
    expect(numbersIn('Show.S02E05.720p.srt'), (2, 5));
    expect(numbersIn('[Group] Show - 05 [1080p].ass'), (null, 5));
    expect(numbersIn('庆余年 第二季 第10集.srt'), (2, 10));
    expect(numbersIn('葬送的芙莉莲 05.srt'), (null, 5));
    expect(numbersIn('Film (2023).srt'), (null, null));
    expect(namesShow('葬送的芙莉蓮 05.srt', const ['葬送的芙莉莲']), isTrue);
  });
}
