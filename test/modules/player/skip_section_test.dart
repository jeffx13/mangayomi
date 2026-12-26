// The player settings' Openings and endings. With SHOTS=<dir> the last test
// also saves the section and the search for its show as pictures.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_providers.dart';
import 'package:mangayomi/modules/player/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/skip_section_widget.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/http/service_net.dart';

import '../../support/shots.dart';
import '../../support/test_app.dart';

void main() {
  const none = (state: SkipLookup.off, found: <SkipSpan>[], show: null);
  late SeriesPicks picks;
  late ValueNotifier<SkipReport> report;
  late ValueNotifier<Duration> position;
  late ValueNotifier<Duration?> total;
  late List<SkipChoice> picked;
  http.Client? cinemeta;

  setUp(() {
    picks = SeriesPicks();
    report = ValueNotifier(none);
    position = ValueNotifier(const Duration(seconds: 65));
    total = ValueNotifier(const Duration(minutes: 24));
    picked = [];
  });

  Future<void> open(WidgetTester tester, {Key? key}) async {
    useScreen(tester, const Size(393, 852));
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            enableAutoSkipStateProvider.overrideWithBuild((_, _) => true),
            enableAniSkipStateProvider.overrideWithBuild((_, _) => true),
            defaultSkipIntroLengthStateProvider.overrideWithBuild((_, _) => 85),
            subtitleNetProvider.overrideWithValue(ServiceNet(client: cinemeta)),
          ],
          child: shotApp(
            Scaffold(
              body: SafeArea(
                child: SingleChildScrollView(
                  child: SkipSectionWidget(
                    picks: picks,
                    title: '进击的巨人',
                    report: report,
                    position: position,
                    total: total,
                    onShow: picked.add,
                    onPickOpeningLength: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("a show's own times are set from where the video is", (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Starts at'), findsNothing);
    // The Skip button's length is there without an opening of one's own.
    expect(find.text('Skip button jumps'), findsOneWidget);
    expect(find.text('1:25'), findsOneWidget);

    await tester.tap(find.text('Opening'));
    await tester.pumpAndSettle();
    expect(picks.skipOpening, isTrue);
    expect(find.text('1:25'), findsOneWidget, reason: "not shown twice");
    await tester.tap(find.text('Starts here').first);
    await tester.pumpAndSettle();
    expect(picks.openingStart, 65);
    expect(find.text('1:05'), findsOneWidget);

    position.value = const Duration(minutes: 22, seconds: 20);
    await tester.tap(find.text('Ending'));
    await tester.pumpAndSettle();
    expect(find.text('1:30'), findsOneWidget, reason: 'until it is set');
    await tester.tap(find.text('Starts here').last);
    await tester.pumpAndSettle();
    expect(picks.endingLength, 100);
    expect(find.text('1:40'), findsOneWidget);
  });

  testWidgets('the times are picked in minutes and seconds', (tester) async {
    picks.skipOpening = true;
    picks.skipEnding = true;
    await open(tester);
    // A wheel's next number is one item, 50 points, above.
    Future<void> turn(String wheel, int by) async {
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(ValueKey('$wheel-wheel'))),
      );
      // Past the slop, which tells a drag from a tap.
      await finger.moveBy(const Offset(0, -20));
      await finger.moveBy(Offset(0, -50.0 * by));
      // A frame, as on a screen, before the finger lifts.
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Starts at'));
    await tester.pumpAndSettle();
    await turn('minutes', 2);
    await turn('seconds', 5);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picks.openingStart, 125);
    expect(find.text('2:05'), findsOneWidget);

    // Past the limit, a wheel goes back to it.
    picks.endingLength = 1800;
    await tester.pumpAndSettle();
    await tester.tap(find.text('30:00'));
    await tester.pumpAndSettle();
    await turn('seconds', 7);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picks.endingLength, 1800);
  });

  testWidgets('an ending that would be half the episode says so', (
    tester,
  ) async {
    picks.skipEnding = true;
    await open(tester);
    position.value = const Duration(minutes: 5);
    await tester.pump();
    await tester.tap(find.text('Starts here').last);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Not skipped: an ending has to be shorter than half the episode',
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 11));
  });

  testWidgets('the answer is told as it comes', (tester) async {
    await open(tester);
    expect(
      find.text(
        'From AniSkip for anime, from TheIntroDB and IntroDB for other series '
        'and films',
      ),
      findsOne,
    );
    for (final (state, text) in [
      (SkipLookup.searching, 'Looking for this episode…'),
      (SkipLookup.noShow, 'Show not found'),
      (SkipLookup.failed, "The times couldn't be loaded"),
      (SkipLookup.done, 'No times for this episode'),
    ]) {
      report.value = (state: state, found: const [], show: null);
      await tester.pump();
      expect(find.text(text), findsOne);
    }
    report.value = (
      state: SkipLookup.done,
      found: const [
        (
          part: SkipPart.opening,
          start: Duration(seconds: 86),
          end: Duration(seconds: 176),
          mixed: false,
        ),
        (
          part: SkipPart.ending,
          start: Duration(seconds: 1331),
          end: Duration(seconds: 1421),
          mixed: false,
        ),
      ],
      show: 'Attack on Titan',
    );
    await tester.pump();
    expect(find.text('Opening 1:26 – 2:56 · Ending 22:11 – 23:41'), findsOne);
    expect(find.text('Attack on Titan'), findsOne);
  });

  testWidgets('another show is searched for and picked', (tester) async {
    final key = GlobalKey();
    if (shots != null) await tester.runAsync(loadShotFonts);
    http.Response json(Object body) => http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
    final client = cinemeta = MockClient((request) async {
      if (request.url.host == 'api.bgm.tv') return json({'data': const []});
      if (request.url.host == 'v3-cinemeta.strem.io') {
        final film = request.url.path.contains('/movie/');
        return json({
          'metas': [
            {
              'id': film ? 'tt2072230' : 'tt2560140',
              'type': film ? 'movie' : 'series',
              'name': 'Attack on Titan: ${film ? 'Part 1' : 'The Play'}',
              'releaseInfo': film ? '2015' : '2015-2016',
            },
          ],
        });
      }
      final asked = (jsonDecode(request.body) as Map)['variables'] as Map;
      return json({
        'data': {
          for (final name in asked.keys)
            name: {
              'media': [
                for (final (id, title, native, year) in [
                  (16498, 'Attack on Titan', '進撃の巨人', 2013),
                  (25777, 'Attack on Titan Season 2', '進撃の巨人 Season２', 2017),
                  (
                    36702,
                    'Attack on Titan: Lost Girls',
                    '進撃の巨人 LOST GIRLS',
                    2017,
                  ),
                ])
                  {
                    'id': id,
                    'idMal': id,
                    'title': {'english': title, 'native': native},
                    'seasonYear': year,
                  },
              ],
            },
        },
      });
    });
    await http.runWithClient(() async {
      await open(tester, key: key);
      picks.skipOpening = true;
      await tester.pumpAndSettle();
      if (shots case final dir?) {
        await saveShot(tester, key, '$dir/skip-section.png');
      }
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      if (shots case final dir?) {
        await saveShot(tester, key, '$dir/skip-search.png');
      }
      await tester.tap(find.text('Attack on Titan Season 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Attack on Titan: The Play'));
      await tester.pumpAndSettle();
      // Films come first for a video as long as one.
      total.value = const Duration(minutes: 98);
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(find.text('Film · 2015'), findsOneWidget);
      if (shots case final dir?) {
        await saveShot(tester, key, '$dir/skip-search-film.png');
      }
      expect(
        tester.getTopLeft(find.text('Attack on Titan: Part 1')).dy,
        lessThan(tester.getTopLeft(find.text('Attack on Titan')).dy),
      );
      await tester.tap(find.text('Attack on Titan: Part 1'));
      await tester.pumpAndSettle();
    }, () => client);
    expect(
      [
        for (final show in picked)
          show.anime?.idMal ?? (show.series!.imdb, show.series!.film),
      ],
      [25777, ('tt2560140', false), ('tt2072230', true)],
    );
  });
}
