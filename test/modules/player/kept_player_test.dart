import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/main_view/widgets/listening_bar.dart';
import 'package:mangayomi/modules/player/anime_stream_page.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_session_mixin.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/widgets/player_title.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/modules/player/widgets/sound_page.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/plays_on.dart';
import 'package:mangayomi/utils/sleep_timer.dart';

import '../../support/player_page.dart';
import '../../support/test_app.dart';

List<Video> _mp3(Chapter episode) => [
  Video(
    'https://v.test/${episode.id}.${episode.mangaId == 1 ? 'mp3' : 'mp4'}',
    'one',
    '',
  ),
];

/// A film beside the book of the player's page.
void _film() {
  final film = isar.mangas.getSync(1)!
    ..id = 2
    ..name = 'Film';
  isar.mangas.putSync(film);
  final reel = Chapter(id: 11, mangaId: 2, name: 'Film', url: '/11');
  isar.chapters.putSync(reel..manga.value = film);
  reel.manga.saveSync();
}

Future<PlayerPage> _book(
  WidgetTester tester, {
  List<Video> Function(Chapter episode) videos = _mp3,
  void Function()? seed,
  int episodes = 3,
}) async {
  useScreen(tester, const Size(393, 852));
  final page = await PlayerPage.open(
    tester,
    videos: videos,
    picture: false,
    episodes: episodes,
    seed: seed,
    settings: Settings()..playerGestureHintSeen = true,
  );
  page.mpv.has(soundTracks);
  page.mpv.plays(const Duration(minutes: 5));
  await page.settle();
  return page;
}

const _lockScreen = MethodChannel('com.kodjodevf.mangayomi.now_playing');

/// A button of the lock screen or the headphones.
Future<void> _press(WidgetTester tester, String command) =>
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _lockScreen.name,
      _lockScreen.codec.encodeMethodCall(
        MethodCall('command', {'name': command}),
      ),
      (_) {},
    );

final _player = find.byType(AnimeStreamPage);
Finder _inBar(Finder what) =>
    find.descendant(of: find.byType(ListeningBar), matching: what);

void main() {
  setUpAll(initPlayerPageTests);
  tearDown(() => playsOn.value = null);

  testWidgets('a chapter tapped on the title page plays from there, in a new '
      'player and in the one that plays on', (tester) async {
    useScreen(tester, const Size(393, 852));
    tappedPlace = (1, const Duration(minutes: 2));
    final page = await PlayerPage.open(
      tester,
      videos: _mp3,
      picture: false,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.has(soundTracks);
    await page.settle();
    expect(page.mpv.starts.single, const Duration(minutes: 2));
    expect(page.mpv.state.playing, isTrue);

    page.mpv.plays(const Duration(minutes: 3));
    await page.settle();
    await page.leave();
    await _press(tester, 'pause');
    await page.settle();
    tappedPlace = (1, const Duration(minutes: 7));
    unawaited(page.router.push('/animePlayerView', extra: 1));
    await page.settle();
    expect(page.players, hasLength(1));
    expect(page.mpv.seeks.last, const Duration(minutes: 7));
    expect(page.mpv.state.playing, isTrue);
    await page.close();
  });

  testWidgets(
    'a book that plays goes on after Back, until the small bar closes '
    'it; the bar brings its page back',
    (tester) async {
      final page = await _book(tester);
      final screen = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          screen.add(call.method);
          return null;
        },
      );
      await page.leave();
      expect(find.text('Title page'), findsOneWidget);
      expect(find.byType(SoundPage), findsNothing);
      expect(page.mpv.state.playing, isTrue);
      expect(_inBar(find.text('Episode 1')), findsOneWidget);
      expect(_inBar(find.text('Show')), findsOneWidget);
      // Written down as it was left.
      expect(page.saved(1).lastPageRead, '300000');
      expect(isar.historys.countSync(), 1);

      screen.clear();
      await tester.tap(find.byTooltip('Pause'));
      await page.settle();
      expect(page.mpv.state.playing, isFalse);
      expect(find.byTooltip('Play'), findsOneWidget);
      await tester.tap(_inBar(find.text('10')));
      await page.settle();
      expect(page.mpv.seeks.last, const Duration(minutes: 4, seconds: 50));
      await tester.tap(find.byTooltip('Play'));
      await page.settle();
      expect(page.mpv.state.playing, isTrue);
      // The screen is another page's.
      expect(screen.where((call) => call.startsWith('SystemChrome')), isEmpty);

      await tester.tap(_inBar(find.text('Episode 1')));
      await page.settle();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SoundPage), findsOneWidget);
      expect(page.players, hasLength(1));
      expect(page.mpv.opened, hasLength(1));
      expect(playsOn.value, isNull);
      page.mpv.plays(const Duration(minutes: 6));
      await page.settle();
      expect(find.text('6:00'), findsOneWidget);

      await page.leave();
      expect(page.mpv.state.playing, isTrue);
      await tester.tap(find.byTooltip('Stop'));
      await page.settle();
      expect(page.mpv.state.playing, isFalse);
      expect(_inBar(find.text('Episode 1')), findsNothing);
      expect(_player, findsNothing);
      expect(page.saved(1).lastPageRead, '360000');
      await page.close();
    },
  );

  testWidgets('swiped away it plays on as well, and a swipe let go changes '
      'nothing', (tester) async {
    final page = await _book(tester);
    Future<void> swipe(double by) async {
      final finger = await tester.startGesture(const Offset(5, 400));
      await finger.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 100));
      await finger.moveBy(Offset(by, 0));
      // Still, so that only the way counts.
      await tester.pump(const Duration(milliseconds: 500));
      await finger.up();
      await page.settle();
      await tester.pump(const Duration(seconds: 1));
    }

    await swipe(60);
    expect(find.byType(SoundPage), findsOneWidget);
    expect(playsOn.value, isNull);
    await swipe(300);
    expect(find.byType(SoundPage), findsNothing);
    expect(page.mpv.state.playing, isTrue);
    expect(_inBar(find.text('Episode 1')), findsOneWidget);
    await page.close();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('paused, or a video, it ends with its page', (tester) async {
    final page = await _book(tester, seed: _film);
    await page.leave(paused: true);
    expect(_player, findsNothing);
    expect(_inBar(find.byTooltip('Stop')), findsNothing);

    unawaited(page.router.push('/animePlayerView', extra: 11));
    await page.until(() => page.players.length == 2);
    page.mpv.has(videoTracks);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await page.leave();
    expect(_player, findsNothing);
    expect(_inBar(find.byTooltip('Stop')), findsNothing);
    expect(page.mpv.state.playing, isTrue, reason: 'only its player went');
    await page.close();
  });

  testWidgets(
    'without its page it goes from file to file and says why one does '
    'not come; after the last it is gone',
    (tester) async {
      var there = false;
      final page = await _book(
        tester,
        videos: (episode) => episode.id == 3 && !there
            ? throw 'The file is not in “Books”.'
            : _mp3(episode),
      );
      await page.leave();
      page.mpv.plays(const Duration(minutes: 24));
      await page.settle();
      page.mpv.ends();
      await page.until(() => page.mpv.opened.length == 2);
      expect(page.players, hasLength(1));
      expect(find.text('Title page'), findsOneWidget);
      expect(_inBar(find.text('Episode 2')), findsOneWidget);
      expect(page.saved(1).isRead, isTrue);

      page.mpv.plays(const Duration(minutes: 24));
      await page.settle();
      page.mpv.ends();
      await page.until(
        () =>
            _inBar(find.text('The file is not in “Books”.'))
                .evaluate()
                .isNotEmpty,
      );
      there = true;
      await tester.tap(find.byTooltip('Play'));
      await page.until(() => page.mpv.opened.length == 3);
      expect(_inBar(find.text('Episode 3')), findsOneWidget);

      page.mpv.plays(const Duration(minutes: 24));
      await page.settle();
      page.mpv.ends();
      await page.until(() => playsOn.value == null);
      expect(_player, findsNothing);
      expect(page.saved(3).isRead, isTrue);
      await page.close();
    },
  );

  testWidgets('its last file over with the phone locked, the lock screen '
      'starts it no more', (tester) async {
    final page = await _book(tester, episodes: 1);
    await page.leave();
    final told = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _lockScreen,
      (call) async {
        told.add(call.method);
        return null;
      },
    );
    await page.away();
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => playsOn.value == null);
    expect(told, contains('clear'));
    await _press(tester, 'play');
    await page.settle();
    expect(page.mpv.state.playing, isFalse);
    await page.back();
    expect(_player, findsNothing);
    expect(page.saved(1).isRead, isTrue);
    await page.close();
  });

  testWidgets(
    'the next file on its way, Play does not start the one that ended '
    'over, and Pause waits with the next',
    (tester) async {
      final page = await _book(tester);
      await page.leave();
      final arrive = page.holdVideos();
      page.mpv.plays(const Duration(minutes: 24));
      await page.settle();
      page.mpv.ends();
      await page.settle();
      await _press(tester, 'play');
      await page.settle();
      expect(page.mpv.state.playing, isFalse);
      expect(page.mpv.opened, hasLength(1));

      await tester.tap(find.byTooltip('Pause'));
      await page.settle();
      expect(find.byTooltip('Play'), findsOneWidget);
      arrive();
      await page.settle();
      expect(page.mpv.opened, hasLength(1));
      await tester.tap(find.byTooltip('Play'));
      await page.until(() => page.mpv.opened.length == 2);
      expect(page.mpv.opened.last, 'https://v.test/2.mp3');
      await page.close();
    },
  );

  testWidgets('another file of the book opens in the player that plays on, its '
      'sleep timer with it; another title ends it', (tester) async {
    final page = await _book(tester, seed: _film);
    playerSleep.set(const Sleep.after(Duration(minutes: 30)));
    await page.leave();
    unawaited(page.router.push('/animePlayerView', extra: 3));
    await page.until(() => page.mpv.opened.length == 2);
    expect(page.players, hasLength(1));
    expect(page.mpv.opened.last, 'https://v.test/3.mp3');
    expect(find.byType(SoundPage), findsOneWidget);
    expect(find.text('Episode 3'), findsOneWidget);
    expect(playerSleep.value?.minutes, 30);
    page.mpv.plays(const Duration(minutes: 7));
    await page.settle();
    await page.leave();
    expect(_inBar(find.text('Episode 3')), findsOneWidget);

    final book = page.mpv;
    unawaited(page.router.push('/animePlayerView', extra: 11));
    await page.until(() => page.players.length == 2);
    await page.settle();
    expect(book.state.playing, isFalse);
    expect(page.saved(3).lastPageRead, '420000');
    expect(playsOn.value, isNull);
    page.mpv.has(videoTracks);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await page.leave();
    expect(_inBar(find.byTooltip('Stop')), findsNothing);
    await page.close();
  });

  testWidgets('it ends as another sound takes over', (tester) async {
    final page = await _book(tester);
    await page.leave();
    page.mpv.plays(const Duration(minutes: 8));
    await page.settle();
    NowPlaying.claim('a voice', (_, _) {});
    await page.settle();
    expect(page.mpv.state.playing, isFalse);
    expect(_player, findsNothing);
    expect(_inBar(find.byTooltip('Stop')), findsNothing);
    expect(page.saved(1).lastPageRead, '480000');
    NowPlaying.release('a voice');
    await page.close();
  });

  testWidgets('a title deleted while it plays on takes it along, and stays '
      'deleted', (tester) async {
    final page = await _book(tester);
    await page.leave();
    isar.writeTxnSync(() {
      isar.chapters.clearSync();
      isar.mangas.clearSync();
    });
    await page.until(() => playsOn.value == null);
    expect(_player, findsNothing);
    expect(isar.chapters.countSync(), 0);
    await page.close();
  });

  testWidgets("a tap on the book's name leaves it playing over the title's "
      'page', (tester) async {
    final page = await _book(tester);
    await tester.tap(find.byType(PlayerTitle));
    await page.until(() => find.text('Page of 1').evaluate().isNotEmpty);
    await tester.pump(const Duration(seconds: 1));
    await page.settle();
    expect(find.byType(SoundPage), findsNothing);
    expect(page.mpv.state.playing, isTrue);
    expect(playsOn.value?.playing, isTrue);
    page.router.pop();
    await page.settle();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Stop'));
    await page.settle();
    expect(_player, findsNothing);
    await page.close();
  });

  testWidgets('a notification that leads to a tab leaves it playing', (
    tester,
  ) async {
    final page = await _book(tester);
    page.router.go('/');
    await page.settle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Title page'), findsOneWidget);
    expect(find.byType(SoundPage), findsNothing);
    expect((playsOn.value?.playing, playerOpen.value), (true, false));
    expect(VolumeKeys.heard.value, isTrue);
    playsOn.value!.end();
    await page.settle();
    expect(_player, findsNothing);
    expect(VolumeKeys.heard.value, isFalse);
    await page.close();
  });

  testWidgets('the sleep timer stops it without its page, and Play in the bar '
      'sets it again', (tester) async {
    final page = await _book(tester);
    playerSleep.set(const Sleep.after(Duration(minutes: 30)));
    await page.leave();
    await tester.pump(const Duration(minutes: 30));
    await page.settle();
    expect((page.mpv.state.playing, playerSleep.value), (false, null));
    await tester.tap(find.byTooltip('Play'));
    await page.settle();
    expect(page.mpv.state.playing, isTrue);
    expect(playerSleep.value?.length, const Duration(minutes: 30));
    await tester.pump(const Duration(seconds: 11));
    await page.close();
  });

  testWidgets('asleep at the end of a file, the bar is there with the next one '
      'after a restart, and gone once it is stopped', (tester) async {
    final page = await _book(tester);
    playerSleep.set(const Sleep.at(SleepEnd.file));
    await page.leave();
    final memory = ProviderScope.containerOf(
      tester.element(find.byType(ListeningBar)),
      listen: false,
    ).read(listeningMemoryProvider.notifier);
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    expect(memory.state.last?.chapterId, 1);
    page.mpv.ends();
    await page.until(() => page.saved(1).isRead ?? false);
    await page.settle();
    expect(page.mpv.opened, hasLength(1));
    expect(_inBar(find.text('Episode 1')), findsOneWidget);
    expect(memory.state.last?.chapterId, 2);

    await tester.tap(find.byTooltip('Stop'));
    await page.settle();
    expect(memory.state.last, isNull);
    await page.close();
  });

  testWidgets('what another device heard since it was paused is not undone', (
    tester,
  ) async {
    final page = await _book(tester);
    await page.leave();
    await tester.tap(find.byTooltip('Pause'));
    await page.settle();
    // Not known here yet: this place, written again, would be the newer one.
    (int?, String?) written() =>
        (page.saved(1).updatedAt, isar.historys.where().findFirstSync()!.date);
    final paused = written();
    await page.away();
    await page.back();
    expect(written(), paused);
    await tester.runAsync(
      () => chapterRepository.saveProgress(
        page.saved(1)
          ..lastPageRead = '900000'
          ..updatedAt = DateTime.now().millisecondsSinceEpoch + 1000,
      ),
    );
    await page.settle();
    await tester.tap(find.byTooltip('Stop'));
    await page.settle();
    expect(page.saved(1).lastPageRead, '900000');
    await page.close();
  });

  testWidgets('heard on a TV it is written down as it is paused there, and '
      'no time counts once the TV lets go of it', (tester) async {
    final page = await _book(tester);
    await page.leave();
    final host = tester.state(_player) as CastHost;
    Future<void> at(int minutes, {required bool playing}) async {
      host.castAt(
        CastStatus(
          position: Duration(minutes: minutes),
          playing: playing,
        ),
      );
      await page.settle();
    }

    await at(8, playing: true);
    await at(9, playing: false);
    expect(page.saved(1).lastPageRead, '540000');

    final watched = (host as AnimePlayerSessionMixin).record.watched;
    await at(10, playing: true);
    expect(watched.isRunning, isTrue);
    host.castReturned(const Duration(minutes: 10), play: false);
    await page.settle();
    expect(watched.isRunning, isFalse);
    await page.close();
  });

  testWidgets('a page closed by another way than Back takes a paused book '
      'along', (tester) async {
    final page = await _book(tester);
    page.mpv.pause();
    await page.settle();
    page.router.go('/');
    await page.settle();
    await tester.pump(const Duration(seconds: 1));
    expect(_player, findsNothing);
    expect(_inBar(find.byTooltip('Stop')), findsNothing);
    await page.close();
  });

  testWidgets('from the bar, a file still on its way gives way to a voice, and '
      '× forgets it', (tester) async {
    final page = await _book(tester);
    await page.leave(paused: true);
    final memory = ProviderScope.containerOf(
      tester.element(find.byType(ListeningBar)),
      listen: false,
    ).read(listeningMemoryProvider.notifier);
    memory.keepLast((chapterId: 2, place: const {}));
    await page.settle();
    final arrive = page.holdVideos();
    await tester.tap(find.byTooltip('Play'));
    await page.settle();
    expect(find.byTooltip('Pause'), findsOneWidget);
    NowPlaying.claim('a voice', (_, _) {});
    await page.settle();
    expect(playsOn.value, isNull);
    expect(find.byTooltip('Play'), findsOneWidget);
    NowPlaying.release('a voice');

    await tester.tap(find.byTooltip('Play'));
    await page.settle();
    await tester.tap(find.byTooltip('Stop'));
    await page.settle();
    expect((playsOn.value, memory.state.last), (null, null));
    expect(_inBar(find.byTooltip('Stop')), findsNothing);
    arrive();
    await page.settle();
    expect(page.players, hasLength(1));
    await page.close();
  });

  testWidgets('after the app was closed the bar is there, paused, and plays on '
      'without a page', (tester) async {
    final page = await _book(tester, seed: _film);
    await page.leave(paused: true);
    final memory = ProviderScope.containerOf(
      tester.element(find.byType(ListeningBar)),
      listen: false,
    ).read(listeningMemoryProvider.notifier);
    memory.keepLast((chapterId: 2, place: const {}));
    await page.settle();
    expect(_inBar(find.text('Episode 2')), findsOneWidget);
    expect(page.players, hasLength(1));

    await tester.tap(find.byTooltip('Play'));
    await page.until(() => page.players.length == 2);
    page.mpv.has(soundTracks);
    page.mpv.plays(const Duration(minutes: 2));
    await page.settle();
    expect(find.text('Title page'), findsOneWidget);
    expect(page.mpv.opened, ['https://v.test/2.mp3']);
    expect(find.byTooltip('Pause'), findsOneWidget);

    // Its page comes up in the same player.
    await tester.tap(_inBar(find.text('Episode 2')));
    await page.settle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SoundPage), findsOneWidget);
    expect(page.players, hasLength(2));
    await page.leave(paused: true);
    expect(_inBar(find.byTooltip('Stop')), findsNothing);

    // Closed there, it is forgotten.
    memory.keepLast((chapterId: 3, place: const {}));
    await page.settle();
    await tester.tap(find.byTooltip('Stop'));
    await page.settle();
    expect(memory.state.last, isNull);
    await page.close();
  });
}
