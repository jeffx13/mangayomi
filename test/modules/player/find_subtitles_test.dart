import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/modules/player/find_subtitles/find_subtitles_panel.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_providers.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/opensubtitles_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_search.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import '../../support/player_page.dart';
import '../../support/shots.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

const _subtitles = ['fre', 'eng', 'chi', 'spa', 'eng'];

Object _answer(Uri url) => switch (url.pathSegments.first) {
  'catalog' => {
    'metas': [
      if (url.pathSegments[1] == 'series')
        {'id': 'tt1', 'name': 'The Show', 'type': 'series'},
    ],
  },
  'meta' => {
    'meta': {
      'videos': [
        for (var season = 1; season <= 2; season++)
          for (var n = 1; n <= 20; n++)
            {'season': season, 'episode': n, 'name': 'Part $season.$n'},
      ],
    },
  },
  _ => {
    'subtitles': [
      for (final (i, code) in _subtitles.indexed)
        {
          'url': 'https://subs.test/$i',
          'lang': code,
          'subtitleFileName':
              'S${url.pathSegments.last.split(':')[1]}E'
              '${url.pathSegments.last.split(':')[2].split('.').first} file $i',
        },
    ],
  },
};

void main() {
  setUp(openTestDb);

  Future<void> open(WidgetTester tester, String episode) async {
    useScreen(tester, const Size(393, 852));
    final chapter = Chapter(mangaId: 1, name: episode)
      ..manga.value = testManga(id: 1, name: 'The Show');
    final net = ServiceNet(
      client: MockClient(
        (request) async => http.Response(jsonEncode(_answer(request.url)), 200),
      ),
    );
    final player = Player(platformPlayer: FakeMpv());
    final lines = PlayerLines(
      player: player,
      picks: SeriesPicks(),
      useLibass: true,
      learning: LearningOptions.new,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          subtitleSearchProvider.overrideWithValue(
            (query, {playing, length, imdb, options}) => SubtitleSearch(
              episode: query,
              playing: playing,
              imdb: imdb,
              languages: const ['fr', 'en', 'zh-Hans'],
              sources: [OpenSubtitlesSource(net)],
              net: net,
              options: options,
            ),
          ),
          subtitleNetProvider.overrideWithValue(net),
        ],
        child: shotApp(
          Material(
            child: FindSubtitlesPanel(
              episode: chapter,
              isLocal: false,
              player: player,
              lines: lines,
              onFirst: (_) async {},
            ),
          ),
        ),
      ),
    );
    await settle(tester, times: 8);
  }

  testWidgets('it opens at the files of the episode playing, the wanted '
      'languages first, each with its two lines', (tester) async {
    await open(tester, 'Season 2 Episode 13');
    expect(find.text('S2 · E13'), findsOneWidget);
    double top(int file) => tester.getTopLeft(find.text('S2E13 file $file')).dy;
    expect(top(0), lessThan(top(1)));
    expect(top(1), lessThan(top(2)));
    // A language nobody asked for is not listed.
    expect(find.text('S2E13 file 3'), findsNothing);
    expect(find.byTooltip('Second line'), findsNWidgets(4));

    // The place is the list of episodes, at the one playing.
    await tester.tap(find.text('S2 · E13'));
    await settle(tester, times: 8);
    expect(find.text('Part 2.13'), findsOneWidget);
    expect(find.text('Part 1.1'), findsNothing);
    await tester.tap(find.text('Part 2.14'));
    await settle(tester, times: 8);
    expect(find.text('S2E14 file 0'), findsOneWidget);
  });

  testWidgets('a source switched off does not take back that the next '
      'episode asks for nothing by itself', (tester) async {
    await open(tester, 'Season 2 Episode 13');
    const asks = "Find the next episode's subtitles automatically";
    await tester.scrollUntilVisible(
      find.text(asks),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(asks));
    await settle(tester, times: 8);
    await tester.drag(find.text(asks), const Offset(0, 600));
    await settle(tester, times: 8);
    await tester.tap(find.widgetWithText(TextButton, 'OpenSubtitles'));
    await settle(tester, times: 8);
    await tester.tap(find.text('Switch off'));
    await settle(tester, times: 8);
    final kept = SubtitleOptions.read();
    expect(kept.off, {SubtitleSourceId.openSubtitles});
    expect(kept.byItself, isFalse);
  });
}
