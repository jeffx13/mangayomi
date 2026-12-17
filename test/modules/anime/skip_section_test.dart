// The player settings' Openings and endings. With SHOTS=<dir> the last test
// also saves the section and the search for its show as pictures.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/modules/anime/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/anime/widgets/skip_section_widget.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';

import '../../support/shots.dart';

void main() {
  const none = (state: SkipLookup.off, found: <SkipSpan>[], show: null);
  late SeriesPicks picks;
  late ValueNotifier<SkipReport> report;
  late ValueNotifier<Duration> position;
  late ValueNotifier<Duration?> total;
  late List<DiscoveryMedia> picked;

  setUp(() {
    picks = SeriesPicks();
    report = ValueNotifier(none);
    position = ValueNotifier(const Duration(seconds: 65));
    total = ValueNotifier(const Duration(minutes: 24));
    picked = [];
  });

  Future<void> open(WidgetTester tester, {Key? key}) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            enableAutoSkipStateProvider.overrideWithBuild((_, _) => true),
            enableAniSkipStateProvider.overrideWithBuild((_, _) => true),
            defaultSkipIntroLengthStateProvider.overrideWithBuild((_, _) => 85),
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

    await tester.tap(find.text('Opening'));
    await tester.pumpAndSettle();
    expect(picks.skipOpening, isTrue);
    expect(find.text('01:25'), findsOneWidget, reason: "the button's length");
    await tester.tap(find.text('Starts here (01:05)'));
    await tester.pumpAndSettle();
    expect(picks.openingStart, 65);
    expect(find.text('01:05'), findsOneWidget);

    position.value = const Duration(minutes: 22, seconds: 20);
    await tester.tap(find.text('Ending'));
    await tester.pumpAndSettle();
    expect(find.text('01:30'), findsOneWidget, reason: 'until it is set');
    await tester.tap(find.text('Starts here (22:20)').last);
    await tester.pumpAndSettle();
    expect(picks.endingLength, 100);
    expect(find.text('01:40'), findsOneWidget);
  });

  testWidgets("AniSkip's answer is told as it comes", (tester) async {
    await open(tester);
    expect(find.text('Times marked by viewers, for many anime.'), findsOne);
    for (final (state, text) in [
      (SkipLookup.searching, 'Looking for this episode…'),
      (SkipLookup.noShow, 'Show not found'),
      (SkipLookup.failed, "AniSkip couldn't be reached"),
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
    expect(find.text('Opening 01:26 – 02:56 · Ending 22:11 – 23:41'), findsOne);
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
    final client = MockClient((request) async {
      if (request.url.host == 'api.bgm.tv') return json({'data': const []});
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
    }, () => client);
    expect([for (final show in picked) show.idMal], [25777]);
  });
}
