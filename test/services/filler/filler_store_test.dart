import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/filler/filler_list.dart';
import 'package:mangayomi/services/filler/filler_match.dart';
import 'package:mangayomi/services/filler/filler_store.dart';

Manga _title(
  String name, {
  int id = 7,
  String source = 'Demo',
  ItemType itemType = ItemType.anime,
}) => Manga(
  id: id,
  source: source,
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
  itemType: itemType,
);

List<Chapter> _episodes(
  int last, {
  int first = 1,
  String before = 'Episode ',
}) => [
  for (var n = first; n <= last; n++)
    Chapter(mangaId: 7, name: '$before$n')..id = n,
];

const _listPage = '''
<a href="/shows/outside">Outside the list</a>
<div id="ShowList">
  <ul>
    <li><a href="/shows/detective-conan">Detective Conan</a></li>
    <li><a href="/shows/attack">Attack on Titan (Shingeki no Kyojin)</a></li>
    <li><a href="/shows/pace">One Pace (One Piece)</a></li>
    <li><a href="/shows/piece">One Piece</a></li>
    <li><a href="/shows/hunter-old">Hunter × Hunter </a></li>
    <li><a href="/shows/hunter">Hunter × Hunter (2011)</a></li>
    <li><a href="/shows/gone">Gone</a></li>
  </ul>
</div>
''';

DateTime _weeksBefore(DateTime end, int weeks) =>
    end.subtract(Duration(days: 7 * weeks));

/// Episodes 1 to [types]' length, aired weekly up to [last].
String _showPage(List<String> types, {String last = '2026-04-01'}) {
  final end = DateTime.parse(last);
  final rows = [
    for (final (i, type) in types.indexed)
      [
        '<tr><td class="Number">${i + 1}</td>',
        '<td class="Type"><span>$type</span></td>',
        '<td class="Date">${_weeksBefore(end, types.length - 1 - i)}</td></tr>',
      ].join(),
  ];
  return '''
<table class="EpisodeList">
  <thead><tr><th>#</th><th>Title</th><th>Type</th><th>Airdate</th></tr></thead>
  <tbody>
  ${rows.join()}
  </tbody>
</table>
''';
}

const _four = ['Manga Canon', 'Mixed Canon/Filler', 'Filler', 'Anime Canon'];

void main() {
  test('the list has the shows inside it', () {
    final shows = parseShowList(_listPage);
    expect(shows, hasLength(7));
    expect(shows.first, (slug: 'detective-conan', name: 'Detective Conan'));
    expect(shows[4].name, 'Hunter × Hunter');
  });

  test('a show\'s filler and mixed episodes are told apart', () {
    final show = parseShow(_showPage(_four))!;
    expect(show.filler, {3});
    expect(show.mixed, {2});
    expect(show.count, 4);
    expect(show.lastAired, DateTime(2026, 4, 1));
    expect(parseShow('<p>Just a moment...</p>'), isNull);
  });

  group('matching', () {
    final shows = parseShowList(_listPage);
    List<String> slugs(List<String> names) => [
      for (final show in fillerCandidates(names, shows)) show.slug,
    ];

    test('by any of the names, never by a likeness', () {
      expect(slugs(['名侦探柯南', 'Detective Conan']), ['detective-conan']);
      expect(slugs(['进击的巨人', 'Shingeki no Kyojin']), ['attack']);
      expect(slugs(['Attack on Titan (Dub)']), ['attack']);
      expect(slugs(['Detective Conan: The Movie']), isEmpty);
      expect(slugs(['名侦探柯南']), isEmpty);
    });

    test('a main name goes before one in brackets', () {
      expect(slugs(['One Piece']), ['piece']);
    });

    test('another season is another show', () {
      expect(slugs(['Attack on Titan Season 2']), isEmpty);
      // Another name without the season is the first season's.
      expect(slugs(['进击的巨人 第二季', 'Attack on Titan']), isEmpty);
    });

    test('a bare name may be either year\'s, a dated one is one', () {
      expect(slugs(['Hunter x Hunter']), ['hunter-old', 'hunter']);
      expect(slugs(['Hunter x Hunter', 'HUNTER×HUNTER (2011)']), ['hunter']);
    });

    final now = DateTime(2026, 4, 3);
    bool fits(List<Chapter> chapters, {String title = 'Show', int count = 24}) {
      final numbers = titleNumbers(title, chapters);
      return numbers != null &&
          fillerFits(numbers, (
            filler: const {},
            mixed: const {},
            count: count,
            lastAired: DateTime(2020),
          ), now: now);
    }

    test('the numbers have to be the show\'s', () {
      expect(fits(_episodes(24)), isTrue);
      expect(fits(_episodes(10)), isTrue);
      expect(fits(_episodes(25)), isTrue);
      expect(fits(_episodes(26)), isFalse);
      expect(fits(_episodes(60, first: 40)), isFalse);
      expect(titleNumbers('Show', const []), isNull);
      // Specials and halves count for nothing.
      expect(
        titleNumbers('Show', [
          ..._episodes(2),
          Chapter(mangaId: 7, name: 'Special 9'),
          Chapter(mangaId: 7, name: 'Episode 2.5'),
        ])!.numbers,
        {1, 2},
      );
    });

    test('a season or a count from 0 needs the whole count', () {
      final second = _episodes(12, before: 'Season 2 Episode ');
      expect(fits(second), isFalse);
      expect(fits(second, count: 12), isTrue);
      expect(fits(_episodes(12), title: 'Show Season 2'), isFalse);
      expect(fits(_episodes(23, first: 0)), isFalse);
      expect(fits(_episodes(24, first: 0)), isTrue);
    });

    test('seasons that start over are refused, a few doubles are not', () {
      expect(
        titleNumbers('Show', [
          ..._episodes(12, before: 'S1 Episode '),
          ..._episodes(12, before: 'S2 Episode '),
        ]),
        isNull,
      );
      expect(
        titleNumbers('Show', [..._episodes(12), ..._episodes(12)]),
        isNull,
      );
      expect(
        titleNumbers('Show', [..._episodes(1232 - 8), ..._episodes(8)]),
        isNotNull,
      );
    });

    test('a running show may be a few episodes ahead of the list', () {
      final numbers = titleNumbers('Show', _episodes(27))!;
      FillerEpisodes show(DateTime aired) =>
          (filler: const {}, mixed: const {}, count: 24, lastAired: aired);
      expect(
        fillerFits(numbers, show(DateTime(2026, 3, 20)), now: now),
        isTrue,
      );
      expect(fillerFits(numbers, show(DateTime(2025)), now: now), isFalse);
    });
  });

  group('the store', () {
    late Directory dir;
    late DateTime now;
    late bool offline;
    late bool on;
    late String aired;
    final asked = <String>[];
    final pauses = <Duration>[];

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('filler-');
      now = DateTime(2026, 4, 3);
      offline = false;
      on = true;
      aired = '2026-04-01';
      asked.clear();
      pauses.clear();
    });
    tearDown(() => dir.delete(recursive: true));

    FillerStore store() => FillerStore(
      directory: () async => dir,
      now: () => now,
      pause: (wait) async {
        pauses.add(wait);
        now = now.add(wait);
      },
      allowed: () => on,
    );

    Future<T> onSite<T>(Future<T> Function() ask) => http.runWithClient(
      ask,
      () => MockClient((request) async {
        asked.add(request.url.path);
        if (offline) throw const SocketException('offline');
        final page = switch (request.url.path) {
          '/shows' => _listPage,
          '/shows/gone' => null,
          _ => _showPage(_four, last: aired),
        };
        return http.Response.bytes(
          utf8.encode(page ?? ''),
          page == null ? 404 : 200,
        );
      }),
    );

    Future<Set<int>> refresh(
      FillerStore store, [
      String name = 'Detective Conan',
    ]) => onSite(() => store.refresh(_title(name), const [], _episodes(4)));

    void later(int days) => now = now.add(Duration(days: days));

    test('gives the pure filler, and reads it back offline', () async {
      expect(await refresh(store()), {3});
      expect(asked, ['/shows', '/shows/detective-conan']);
      offline = true;
      final next = store();
      expect(
        await next.load(_title('Detective Conan'), const [], _episodes(4)),
        {3},
      );
      expect(next.peek(_title('Detective Conan')), {3});
      expect(next.peek(_title('Another')), isEmpty);
      expect(asked, hasLength(2));
    });

    test('waits 10 seconds between two requests, one at a time', () async {
      final one = store();
      await Future.wait([refresh(one), refresh(one, 'One Piece')]);
      expect(asked.first, '/shows');
      // Either may be first: each looks for its file before it takes a turn.
      expect(
        asked.skip(1),
        unorderedEquals(['/shows/detective-conan', '/shows/piece']),
      );
      expect(pauses, List.filled(2, const Duration(seconds: 10)));
    });

    test('a show for two weeks, the list for a month', () async {
      final one = store();
      await refresh(one);
      later(13);
      await refresh(one);
      expect(asked, hasLength(2));
      later(2);
      await refresh(one);
      expect(asked.last, '/shows/detective-conan');
      expect(asked, hasLength(3));
      later(16);
      await refresh(one);
      expect(asked.skip(3), ['/shows', '/shows/detective-conan']);
    });

    test('a finished show for half a year', () async {
      aired = '2024-04-01';
      final one = store();
      await refresh(one);
      later(181);
      await refresh(one);
      expect(asked.where((path) => path != '/shows'), hasLength(1));
      later(2);
      await refresh(one);
      expect(asked.where((path) => path != '/shows'), hasLength(2));
    });

    test('what the site does not have is left for a month', () async {
      final one = store();
      expect(await refresh(one, 'Unheard Of'), isEmpty);
      expect(await refresh(one, 'Gone'), isEmpty);
      later(29);
      await refresh(one, 'Unheard Of');
      await refresh(one, 'Gone');
      expect(asked, ['/shows', '/shows/gone']);
      later(2);
      await refresh(one, 'Gone');
      expect(asked, hasLength(4));
    });

    test('a failure leaves what is kept, and waits an hour', () async {
      final one = store();
      offline = true;
      expect(await refresh(one), isEmpty);
      await refresh(one);
      expect(asked, hasLength(1));
      offline = false;
      now = now.add(const Duration(hours: 2));
      expect(await refresh(one), {3});
      offline = true;
      later(40);
      expect(await refresh(one), {3});
      expect(await refresh(store()), {3});
    });

    test('nothing is asked with the setting off', () async {
      on = false;
      expect(await refresh(store()), isEmpty);
      expect(asked, isEmpty);
    });

    test('nothing is asked for what is no web show', () async {
      final one = store();
      for (final title in [
        _title('Detective Conan', itemType: ItemType.manga),
        _title('Detective Conan', source: 'local'),
      ]) {
        await onSite(() => one.refresh(title, const [], _episodes(4)));
      }
      expect(asked, isEmpty);
    });
  });
}
