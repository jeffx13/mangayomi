import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/marked_times.dart';

import '../support/test_db.dart';
import '../support/titles.dart';

void main() {
  late Isar db;
  late List<Uri> asked;
  late Directory kept;

  setUp(() async {
    db = await openTestDb();
    asked = [];
    kept = Directory.systemTemp.createTempSync('marked_times');
    addTearDown(() => kept.deleteSync(recursive: true));
  });

  /// Cinemeta with two films of one name, and what viewers marked in them.
  http.Response answer(http.Request request) {
    final Uri(:host, :path) = request.url;
    final said = switch (host) {
      'v3-cinemeta.strem.io' when path.contains('/catalog/movie/') => {
        'metas': [
          for (final (id, year) in [('tt21', 2021), ('tt84', 1984)])
            {'id': id, 'type': 'movie', 'name': 'Dune', 'releaseInfo': '$year'},
        ],
      },
      'v3-cinemeta.strem.io' when path.contains('/meta/movie/') => {
        'meta': {
          'genres': ['Adventure'],
          'runtime': path.contains('tt21') ? '155 min' : '137 min',
        },
      },
      // A series of that name, which says little.
      'v3-cinemeta.strem.io' when path.contains('/catalog/') => {
        'metas': [
          {'id': 'tt00', 'type': 'series', 'name': 'Dune'},
        ],
      },
      'v3-cinemeta.strem.io' => {
        'meta': {
          'videos': [
            {'season': 1, 'episode': 1},
          ],
        },
      },
      _ => {
        'intro': [
          {'start_ms': null, 'end_ms': 40000},
        ],
        'credits': [
          {'start_ms': 7920000, 'end_ms': null},
        ],
      },
    };
    if (!host.startsWith('v3')) asked.add(request.url);
    return http.Response(jsonEncode(said), 200);
  }

  Future<(SkipSeries?, List<(int, int)>)> times(
    Chapter episode,
    Duration length, {
    bool offline = false,
  }) async {
    final (film, spans) = await MarkedTimes(
      ServiceNet(
        client: MockClient(
          (request) async => offline
              ? throw const SocketException('offline')
              : answer(request),
        ),
      ),
      keptIn: kept,
    ).of(episode, length);
    return (
      film,
      [for (final s in spans) (s.start.inSeconds, s.end.inSeconds)],
    );
  }

  /// A film's only row, as sources name it.
  Chapter film(int id, {String row = 'HD', List<String>? genre}) {
    final title = testManga(
      id: id,
      name: 'Dune',
      itemType: ItemType.anime,
      genre: genre ?? ['Movie'],
    );
    final only = Chapter(id: id, mangaId: id, name: row)..manga.value = title;
    db.writeTxnSync(() {
      db.mangas.putSync(title);
      db.chapters.putSync(only);
    });
    return only;
  }

  test('a film is the one of its name that is as long as the video', () async {
    final row = film(1);
    const length = Duration(minutes: 137, seconds: 20);
    // Asked again it is what was kept, and needs no connection.
    for (final offline in [false, true]) {
      final (found, spans) = await times(row, length, offline: offline);
      expect(found, (imdb: 'tt84', title: 'Dune · 1984', film: true));
      expect(spans, [(0, 40), (7920, 8240)]);
    }
    expect(asked.single.host, 'api.theintrodb.org');
    expect(asked.single.queryParameters, {
      'imdb_id': 'tt84',
      'duration_ms': '8240000',
    });
  });

  test('an only episode as long as a film of its name is that film', () async {
    Future<String?> found(int id, int minutes) async {
      final only = film(id, row: 'Episode 1', genre: const []);
      return (await times(only, Duration(minutes: minutes))).$1?.imdb;
    }

    expect(await found(3, 155), 'tt21');
    expect(await found(4, 45), 'tt00');
  });

  test('a longer cut of a film is found, and ends later', () async {
    final (found, spans) = await times(film(2), const Duration(minutes: 184));
    expect(found?.imdb, 'tt21');
    expect(spans, [(0, 40), (9660, 11040)]);
  });
}
