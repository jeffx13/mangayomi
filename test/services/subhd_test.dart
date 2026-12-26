import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/series_memory.dart';
import 'package:mangayomi/services/subtitles/subhd_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_search.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';

/// A row of SubHD's search.
String _row(String id, String show, String name, List<String> tags) =>
    '''
<div class="bg-white shadow-sm rounded-3 mb-4"><div class="clearfix">
  <div class="float-start f16 fw-bold">
    <a class="link-dark align-middle" href='/a/$id'>$show</a></div>
  <div class="view-text text-secondary">
    <a href='/a/$id' class='link-dark'>
      $name
    </a></div>
  <div class="text-truncate py-2 f11">
    <span class="rounded text-white">其他来源</span>
    ${[for (final tag in tags) '<span class="p-1">$tag</span>'].join()}
    <span class="ps-1">3</span></div>
  <div class="pt-2 text-secondary f12"><svg></svg>
    <span class='align-text-top me-3'>543k</span><svg></svg>
    <span class="align-text-top me-3">102</span></div>
</div></div>''';

String _srt(String text) =>
    [for (var i = 10; i < 30; i++) '$i\n00:00:$i,000 --> 00:00:$i,900\n$text\n']
        .join('\n');

void main() {
  late Directory cache;
  late List<Uri> asked;
  final memory = <String, Map<String, dynamic>>{};

  setUp(() {
    cache = Directory.systemTemp.createTempSync('subhd_test');
    asked = [];
    memory.clear();
    SeriesMemory.read = (series, kind) => memory['$series $kind'];
    SeriesMemory.write = (series, kind, value) =>
        memory['$series $kind'] = value!;
  });
  tearDown(() => cache.deleteSync(recursive: true));

  final pack = ZipEncoder().encode(
    Archive()
      ..addFile(ArchiveFile.string('Show S02/1/chs.srt', _srt('第一集的字幕在这里')))
      ..addFile(
        ArchiveFile.string('Show S02/2/eng.srt', _srt('The second one')),
      )
      ..addFile(ArchiveFile.string('Show S02/2/chs.srt', _srt('第二集的字幕在这里')))
      ..addFile(ArchiveFile.string('Show S02/3/chs.srt', _srt('第三集的字幕在这里'))),
  );

  SubtitleSearch search(int episode) {
    final net = ServiceNet(
      client: MockClient((request) async {
        asked.add(request.url);
        if (request.url.host == 'subhd.tv') {
          throw http.ClientException('blocked', request.url);
        }
        if (request.url.host == 'files.example') {
          return http.Response.bytes(pack, 200);
        }
        return http.Response.bytes(
          utf8.encode(
            [
              _row('pack', '节目 第二季', 'Show.S02.1080p', ['双语', '简体', 'SRT']),
              _row('all', '节目 第一季', '全三季 Show S01-S03', ['双语', '简体', 'ASS']),
              _row('first', '节目 第一季', 'Show.S01.1080p', ['简体', 'SRT']),
              _row('other', '节目 第二季', 'Show.S02E09', ['简体', 'SRT']),
              _row('english', '节目 第二季', 'Show.S02.WEB', ['英语', 'SRT']),
            ].join(),
          ),
          200,
        );
      }),
    );
    return SubtitleSearch(
      episode: EpisodeQuery(
        names: const ['节目', 'Show'],
        season: 2,
        episode: episode,
        seriesId: 1,
      ),
      imdb: 'tt1',
      languages: const ['zh-Hans'],
      sources: [SubhdSource(net)],
      net: net,
      cache: () async => cache,
      options: const SubtitleOptions(),
    );
  }

  test(
    'its rows are of the season, and the site has another address',
    () async {
      final found = search(2);
      await found.search();
      expect(found.hits.map((hit) => hit.name), [
        'Show.S02.1080p',
        '全三季 Show S01-S03',
      ]);
      final hit = found.hits.first;
      expect(hit.url, Uri.parse('https://subhd.me/a/pack'));
      expect((hit.note, hit.downloads), ('双语 简体 SRT', 102));
      expect(asked.map((uri) => uri.pathSegments.last).toSet(), {
        'Show S02E02',
        '节目 第2季',
        'tt1',
      });
    },
  );

  test('a pack handed over on its page has the next episode too', () async {
    var opened = 0;
    Future<Uri?> page(SubtitleHit hit) async {
      opened++;
      return Uri.parse('https://files.example/x.zip?token=1');
    }

    final found = search(2)..openPage = page;
    await found.search();
    final file = await found.take(found.hits.first);
    expect(File(file!.path).readAsStringSync(), contains('第二集'));

    final next = search(3);
    final third = await next.auto();
    expect(File(third!.path).readAsStringSync(), contains('第三集'));
    expect(opened, 1);
  });

  test('a page left without the file opens no other', () async {
    var opened = 0;
    final found = search(2)
      ..openPage = (_) async {
        opened++;
        return null;
      };
    await found.search();
    expect(await found.take(found.hits.first), isNull);
    expect(found.hits.first.problem, isNull);
    expect(opened, 1);
    // Nor is one opened for the next episode.
    memory['1 subtitles'] = {
      'season': 2,
      'language': 'zh-Hans',
      'source': 'subhd',
      'pattern': 'shows1080p',
    };
    expect(await (search(3)..openPage = found.openPage).auto(), isNull);
    expect(opened, 1);
  });
}
