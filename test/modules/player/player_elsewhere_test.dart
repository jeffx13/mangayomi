import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/anime_stream_page.dart';
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/search.dart';

import '../../support/player_page.dart';

void main() {
  setUpAll(initPlayerPageTests);

  List<vid.Video> twoServers(_) => [
    for (final name in ['Kwik 1080p', 'Vid 1080p', 'Kwik 720p'])
      vid.Video('https://v.test/${name.replaceAll(' ', '-')}', name, ''),
  ];

  AnimePlaybackFailureMixin host(WidgetTester tester) =>
      tester.state(find.byType(AnimeStreamPage)) as AnimePlaybackFailureMixin;

  testWidgets('with the switch on the next server starts by itself, and none '
      'a second time', (tester) async {
    final page = await PlayerPage.open(
      tester,
      videos: twoServers,
      settings: Settings()
        ..playerGestureHintSeen = true
        ..autoServer = true,
    );
    page.mpv.plays(const Duration(seconds: 3));
    await page.settle();
    host(tester).reportPlaybackFailure('gone');
    await page.settle();
    // What played is loaded again first.
    host(tester).reportPlaybackFailure('gone');
    await page.settle();
    expect(page.mpv.opened.last, 'https://v.test/Vid-1080p');
    expect(host(tester).playbackFailure.value, isNull);

    host(tester).reportPlaybackFailure('gone too');
    await page.settle();
    expect(page.mpv.opened.last, 'https://v.test/Vid-1080p');
    expect(host(tester).playbackFailure.value, isNotNull);
    await tester.pump(const Duration(seconds: 5));
    await page.close();
  });

  testWidgets('the next one is asked for once all of this one is here, but '
      'not while paused', (tester) async {
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    const length = Duration(minutes: 24);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    expect(page.asked, [1]);

    await page.mpv.pause();
    page.mpv.loads(length, position: const Duration(minutes: 1, seconds: 1));
    await page.settle();
    expect(page.asked, [1]);

    page.mpv.plays(const Duration(minutes: 2));
    await page.settle();
    expect(page.asked, [1, 2]);
    await page.close();
  });

  testWidgets(
    'the server gone on to by itself keeps to the mobile data limit',
    (tester) async {
      final page = await PlayerPage.open(
        tester,
        videos: (_) => [
          for (final name in ['Kwik 720p', 'Vid 1080p', 'Vid 480p'])
            vid.Video('https://v.test/${name.replaceAll(' ', '-')}', name, ''),
        ],
        connections: const ['mobile'],
        settings: Settings()
          ..playerGestureHintSeen = true
          ..autoServer = true
          ..mobileDataHeight = 720,
      );
      expect(page.mpv.opened.last, 'https://v.test/Kwik-720p');
      host(tester).reportPlaybackFailure('gone');
      await page.settle();
      expect(page.mpv.opened.last, 'https://v.test/Vid-480p');
      await tester.pump(const Duration(seconds: 5));
      await page.close();
    },
  );

  testWidgets('videos asked ahead too long ago are asked for again', (
    tester,
  ) async {
    var now = DateTime(2026);
    playerClock = () => now;
    addTearDown(() => playerClock = DateTime.now);
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.plays(const Duration(minutes: 22));
    await page.settle();
    expect(page.asked, [1, 2]);

    now = now.add(const Duration(minutes: 11));
    page.mpv.plays(const Duration(minutes: 22, seconds: 1));
    await page.settle();
    expect(page.asked, [1, 2, 2]);
    await page.close();
  });

  testWidgets('another source plays from the same place, and the next time '
      'too', (tester) async {
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
      seed: () {
        for (final (id, name) in ['Site', 'Has'].indexed) {
          isar.sources.putSync(
            Source(
              id: id + 1,
              name: name,
              lang: 'en',
              isAdded: true,
              itemType: ItemType.anime,
            ),
          );
        }
      },
      overrides: [
        searchProvider.overrideWith(
          (ref, args) async => MPages(
            list: [MManga(name: 'Show', link: '/there')],
          ),
        ),
        getDetailProvider.overrideWith(
          (ref, args) async => MManga(
            name: 'Show',
            link: '/there',
            chapters: [
              for (var n = 3; n > 0; n--)
                MChapter(name: 'Episode $n', url: '/there/$n'),
            ],
          ),
        ),
      ],
    );
    page.mpv.plays(const Duration(minutes: 5));
    await page.settle();
    SeriesPicks.of(1)
      ..speed = 1.25
      ..quality = '720p';
    host(tester).playbackFailure.value = (
      reason: 'gone',
      said: 'gone',
      retry: () {},
      other: null,
      playOther: null,
    );
    await page.settle();
    await tester.tap(find.text('Other sources'));
    await page.until(() => find.text('Has episode 1').evaluate().isNotEmpty);
    await tester.tap(find.text('Has episode 1'));
    await page.until(() => page.players.length == 2);
    await page.until(() => page.mpv.opened.isNotEmpty);
    expect(page.mpv.starts.single, const Duration(minutes: 5));
    final copy = SeriesPicks.of(1).elsewhere!;
    expect(page.saved(page.asked.last).mangaId, copy);
    // What was chosen for the show holds there; a quality is each source's.
    expect(SeriesPicks.of(copy).speed, 1.25);
    expect(SeriesPicks.ofSource(copy).quality, isNot('720p'));

    // Episode 2 of the title itself comes from there.
    page.router.pop();
    await page.settle();
    page.router.push('/animePlayerView', extra: 2);
    await page.until(() => page.players.length == 3);
    expect(page.saved(page.asked.last).mangaId, copy);
    expect(page.saved(page.asked.last).name, 'Episode 2');
    await page.close();
  });
}
