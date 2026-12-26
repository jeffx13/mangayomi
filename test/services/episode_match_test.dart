import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/episode_match.dart';

final _now = DateTime(2026, 6, 1);

/// A show of [count] episodes; a second season's by default start at 25 from
/// the first episode ever.
ShowInfo _show(
  int count, {
  int? inSeasonFrom = 1,
  int? absoluteFrom,
  int aired = 999,
  String title = 'Show',
}) => ShowInfo(
  name: title,
  fetchedAt: 0,
  showTitle: title,
  episodes: [
    for (var i = 1; i <= count; i++)
      WebEpisode(
        number: i,
        inSeason: inSeasonFrom == null ? null : inSeasonFrom + i - 1,
        absolute: absoluteFrom == null ? null : absoluteFrom + i - 1,
        titles: {'en': 'Title $i'},
        airedAt: _now
            .add(Duration(days: i <= aired ? -10 : 10))
            .millisecondsSinceEpoch,
      ),
  ],
);

List<Chapter> _listed(Iterable<String> names, {String scanlator = ''}) => [
  for (final (i, name) in names.indexed)
    Chapter(id: i + 1, mangaId: 1, name: name, scanlator: scanlator),
];

Iterable<String> _episodes(int from, int to) => [
  for (var i = from; i <= to; i++) 'Episode $i',
];

/// The show's own number of the episode each listed one was taken for.
Map<String, int>? _match(
  ShowInfo info,
  Iterable<String> names, {
  String title = 'Show',
}) {
  final chapters = _listed(names);
  final match = matchEpisodes(title, chapters, info, now: _now);
  if (match == null) return null;
  return {
    for (final c in chapters)
      if (match.byChapter[c.id] case final found?) c.name!: found.web.number,
  };
}

void main() {
  test('tells episodes apart by number, but no trailer and no seasons', () {
    Chapter chapter(int id, String name, {bool trailer = false}) =>
        Chapter(id: id, mangaId: 1, name: name, isTrailer: trailer);
    expect(
      episodeNumbers('仙途', [
        chapter(1, '12'),
        chapter(2, '12', trailer: true),
        chapter(3, '12.5'),
      ]),
      {1: 12},
    );
    expect(
      episodeNumbers('仙途', [
        chapter(1, 'Season 1 Episode 1'),
        chapter(2, 'Season 2 Episode 1'),
      ]),
      isEmpty,
    );
  });

  test('a second season is matched as its source counts it', () {
    final second = _show(23, absoluteFrom: 25);
    expect(_match(second, _episodes(1, 3)), {
      'Episode 1': 1,
      'Episode 2': 2,
      'Episode 3': 3,
    });
    expect(_match(second, _episodes(25, 27)), {
      'Episode 25': 1,
      'Episode 26': 2,
      'Episode 27': 3,
    });
    // Its numbers go past the show: several seasons under one title.
    expect(_match(second, _episodes(1, 47)), isNull);
    final match = matchEpisodes(
      'Show',
      _listed(_episodes(25, 27)),
      second,
      now: _now,
    )!;
    expect(match.offset, 24);
    expect(match.byChapter[1]!.number, 25);
  });

  test('the second half of a split season goes on from the first', () {
    final half = _show(12, inSeasonFrom: 13, absoluteFrom: 37);
    expect(_match(half, _episodes(13, 14)), {'Episode 13': 1, 'Episode 14': 2});
    expect(_match(half, _episodes(1, 2)), {'Episode 1': 1, 'Episode 2': 2});
  });

  test('numbers that two counts both explain match nothing', () {
    // 13 to 24 are the second half, or the first half of a season that starts
    // at 13 from the first episode ever.
    expect(_match(_show(24, absoluteFrom: 13), _episodes(13, 24)), isNull);
  });

  test('seasons named in one list, or another season, match nothing', () {
    final show = _show(12);
    expect(_match(show, ['S1 E1', 'S2 E1', 'S2 E2']), isNull);
    expect(_match(show, ['S2 E1', 'S2 E2']), isNull);
    expect(
      _match(_show(12, title: 'Show Season 2'), [
        'S2 E1',
      ], title: 'Show Season 2'),
      {'S2 E1': 1},
    );
    // Two seasons numbered from 1 each, without saying so.
    expect(_match(show, [..._episodes(1, 3), ..._episodes(1, 3)]), isNull);
  });

  test('specials and halves are left alone, and a bonus episode', () {
    final show = _show(12);
    expect(
      _match(show, [
        'Episode 1',
        'Episode 1.5',
        'Special 1',
        'OVA 2',
        'Episode 13',
      ]),
      {'Episode 1': 1},
    );
    // Two past the end are no bonus.
    expect(_match(show, _episodes(1, 14)), isNull);
  });

  test('episodes not aired yet are not what a longer list holds', () {
    final running = _show(12, aired: 3);
    expect(_match(running, _episodes(1, 4)), isNotNull);
    expect(_match(running, _episodes(1, 12)), isNull);
  });

  test('a source with its own titles keeps them', () {
    final chapters = _listed([
      'Episode 1 - The Journey Ends',
      'Show Episode 2 (Dub)',
      '第3集',
      'The Fourth One',
    ]);
    final match = matchEpisodes('Show', chapters, _show(12), now: _now)!;
    String? named(Chapter c) =>
        webEpisodeName('Show', c, match.byChapter[c.id], 'en');
    expect(named(chapters[0]), isNull);
    expect(match.byChapter[1], isNotNull, reason: 'its picture and date');
    expect(named(chapters[1]), '2. Title 2');
    expect(named(chapters[2]), '3. Title 3');
    expect(match.byChapter[4], isNull);
  });

  test('a title is taken in the reader\'s language, else in English', () {
    const episode = WebEpisode(
      number: 1,
      titles: {'en': 'Departure', 'zh-Hans': '出发', 'zh-Hant': '出發'},
    );
    expect(episode.titleFor('zh'), '出发');
    expect(episode.titleFor('zh_TW'), '出發');
    expect(episode.titleFor('de'), 'Departure');
    const unnamed = WebEpisode(
      number: 2,
      titles: {'en': 'Episode 2', 'x-jat': 'TBA'},
    );
    expect(unnamed.titleFor('en'), isNull);
  });
}
