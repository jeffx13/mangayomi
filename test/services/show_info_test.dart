import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/show_info.dart';

Manga _title(String name) => Manga(
  id: 7,
  source: 'Demo',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/show',
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: null,
  itemType: ItemType.anime,
);

final _aniZip = {
  'mappings': {'anilist_id': 100, 'mal_id': 200},
  'titles': {'en': 'A Show', 'ja': 'ある番組'},
  'episodes': {
    '1': {
      'episodeNumber': 1,
      'absoluteEpisodeNumber': 25,
      'title': {'en': 'Hidden Inventory', 'ja': '懐玉'},
      'airDate': '2026-04-02',
      'airDateUtc': '2026-04-01T15:30:00Z',
      'image': 'https://pictures.test/1.jpg',
    },
    'S1': {
      'episodeNumber': 3,
      'title': {'en': 'Recap'},
    },
  },
};

/// Knows of one show at once.
class _Shows extends AiringStore {
  AiringShow? show;

  @override
  Future<bool> refresh(Iterable<Manga> shows) async => false;

  @override
  Airing? peek(Manga manga) => (name: manga.name!, asked: 0, show: show);
}

AiringShow _show(int id, {bool over = false}) => (
  id: id,
  malId: id * 2,
  title: 'Show $id',
  total: null,
  over: over,
  ahead: const [],
);

void main() {
  late Directory dir;
  late _Shows shows;
  var now = DateTime.utc(2026, 4, 3);
  final asked = <String>[];
  var offline = false;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('show-info-');
    shows = _Shows()..show = _show(100);
    now = DateTime.utc(2026, 4, 3);
    asked.clear();
    offline = false;
  });
  tearDown(() => dir.delete(recursive: true));

  final title = _title('A Show');
  Future<ShowInfo?> refresh(ShowInfoStore store) => http.runWithClient(
    () => store.refresh(title),
    () => MockClient((request) async {
      asked.add(request.url.queryParameters['anilist_id']!);
      if (offline) throw const SocketException('offline');
      return http.Response.bytes(utf8.encode(jsonEncode(_aniZip)), 200);
    }),
  );

  ShowInfoStore store() =>
      ShowInfoStore(directory: () async => dir, now: () => now, shows: shows);

  test(
    'the episodes are kept, a day while the show runs, else a week',
    () async {
      final info = (await refresh(store()))!;
      expect(info.episodes.single.titles['en'], 'Hidden Inventory');
      expect(info.episodes.single.absolute, 25);
      expect(info.names, ['A Show', 'ある番組']);
      expect(
        (info.aniListId, info.malId, info.showTitle),
        (100, 200, 'Show 100'),
      );
      expect(asked, ['100']);

      // Another run of the app reads them back and asks nothing within the day.
      final next = store();
      now = now.add(const Duration(hours: 23));
      final again = (await refresh(next))!;
      expect(again.names, info.names);
      expect(again.episodes.single.image, 'https://pictures.test/1.jpg');
      expect(asked, ['100']);
      now = now.add(const Duration(hours: 2));
      await refresh(next);
      expect(asked, ['100', '100']);

      shows.show = _show(100, over: true);
      now = now.add(const Duration(days: 6));
      await refresh(next);
      expect(asked, hasLength(2));
      now = now.add(const Duration(days: 2));
      await refresh(next);
      expect(asked, hasLength(3));
    },
  );

  test('another show has other episodes, and what was kept goes', () async {
    final one = store();
    await refresh(one);
    shows.show = _show(101);
    expect((await refresh(one))!.aniListId, 101);
    expect(asked, ['100', '101']);
    // Picked by the viewer, and not asked about yet.
    shows.pickOf = (_) => (malId: 300, title: 'Another');
    expect(one.peek(title), isNull);
    expect(await one.load(title), isNull);
    // Under the id of a deleted title, another one gets nothing of it.
    shows.pickOf = (_) => null;
    expect(await one.load(_title('Else')), isNull);
  });

  test('offline, what was kept stays and nothing is thrown', () async {
    final one = store();
    offline = true;
    expect(await refresh(one), isNull);
    offline = false;
    await refresh(one);
    offline = true;
    now = now.add(const Duration(days: 9));
    expect((await refresh(one))!.episodes, hasLength(1));
  });

  test('a title that is no show asks nothing', () async {
    shows.show = null;
    expect(await refresh(store()), isNull);
    expect(asked, isEmpty);
  });
}
