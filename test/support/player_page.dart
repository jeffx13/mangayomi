import 'dart:async';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/services/danmaku/danmaku_search.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/main_view/widgets/listening_bar.dart';
import 'package:mangayomi/modules/player/anime_player_view.dart';
import 'package:mangayomi/modules/player/utils/player_setup.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

import 'pump_until.dart';

/// mpv as far as the player page needs it: it plays what a test says it does.
class FakeMpv extends PlatformPlayer {
  FakeMpv() : super(configuration: const PlayerConfiguration()) {
    completer.complete();
  }

  final opened = <String>[];

  /// Where each was opened, null for its beginning.
  final starts = <Duration?>[];
  final seeks = <Duration>[];

  void _set(PlayerState next) => state = next;

  /// Plays at [position] of an episode of [length].
  void plays(
    Duration position, {
    Duration length = const Duration(minutes: 24),
  }) {
    if (state.duration != length) {
      _set(state.copyWith(duration: length));
      durationController.add(length);
    }
    if (!state.playing) {
      _set(state.copyWith(playing: true));
      playingController.add(true);
    }
    _set(state.copyWith(position: position));
    positionController.add(position);
  }

  /// Stands still to load, or goes on.
  void waits(bool buffering) {
    _set(state.copyWith(buffering: buffering));
    bufferingController.add(buffering);
  }

  /// The stream is loaded up to [buffer], which mpv says at [position].
  void loads(Duration buffer, {required Duration position}) {
    _set(state.copyWith(buffer: buffer, position: position));
    positionController.add(position);
  }

  /// The file ran out.
  void ends() {
    _set(state.copyWith(completed: true, playing: false));
    playingController.add(false);
    completedController.add(true);
  }

  /// mpv says [error] and gives up.
  void says(String error) => errorController.add(error);

  /// A line of subtitles comes up.
  void reads(String line) {
    _set(state.copyWith(subtitle: [line, '']));
    subtitleController.add(state.subtitle);
  }

  void has(Tracks tracks) {
    _set(state.copyWith(tracks: tracks));
    tracksController.add(tracks);
  }

  @override
  Future<void> open(Playable playable, {bool play = true}) async {
    opened.add((playable as Media).uri);
    starts.add(playable.start);
    _set(
      state.copyWith(
        playlist: Playlist([playable]),
        playing: play,
        completed: false,
        position: Duration.zero,
        duration: Duration.zero,
      ),
    );
    completedController.add(false);
    positionController.add(Duration.zero);
    durationController.add(Duration.zero);
    playingController.add(play);
  }

  @override
  Future<void> play() async {
    _set(state.copyWith(playing: true));
    playingController.add(true);
  }

  @override
  Future<void> pause() async {
    _set(state.copyWith(playing: false));
    playingController.add(false);
  }

  /// How often it was told to play or pause.
  int toggled = 0;

  @override
  Future<void> playOrPause() {
    toggled++;
    return state.playing ? pause() : play();
  }

  @override
  Future<void> seek(Duration duration) async {
    seeks.add(duration);
    _set(state.copyWith(position: duration, completed: false));
    positionController.add(duration);
    completedController.add(false);
  }

  /// What it was given before it had opened a file, which mpv drops.
  final dropped = <String>[];

  @override
  Future<void> stop() async {
    _set(
      state.copyWith(
        playing: false,
        position: Duration.zero,
        duration: Duration.zero,
        playlist: const Playlist([]),
      ),
    );
    playingController.add(false);
    positionController.add(Duration.zero);
    durationController.add(Duration.zero);
  }

  @override
  Future<void> setRate(double rate) async {
    _set(state.copyWith(rate: rate));
    rateController.add(rate);
  }

  @override
  Future<void> setVolume(double volume) async {
    _set(state.copyWith(volume: volume));
    volumeController.add(volume);
  }

  @override
  Future<void> setVideoTrack(VideoTrack track) async {}

  @override
  Future<void> setAudioTrack(AudioTrack track) async {
    _set(state.copyWith(track: state.track.copyWith(audio: track)));
    trackController.add(state.track);
  }

  @override
  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    if (state.playlist.medias.isEmpty) dropped.add(track.id);
    _set(state.copyWith(track: state.track.copyWith(subtitle: track)));
    trackController.add(state.track);
  }

  @override
  Future<Uint8List?> screenshot({
    String? format = 'image/jpeg',
    bool includeLibassSubtitles = false,
  }) async => Uint8List(1);

  // Never answered: there is no picture to make a texture for.
  @override
  Future<int> get handle => Completer<int>().future;
}

/// What mpv tells of a file with a picture and one sound, and of sound alone.
final videoTracks = _tracks(const [VideoTrack('1', null, null)]);
final soundTracks = _tracks(const []);

Tracks _tracks(List<VideoTrack> video) => Tracks(
  video: [VideoTrack.auto(), VideoTrack.no(), ...video],
  audio: [
    AudioTrack.auto(),
    AudioTrack.no(),
    const AudioTrack('1', null, null),
  ],
);

Future<void> initPlayerPageTests() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final overrides = HttpOverrides.current;
  HttpOverrides.global = null;
  try {
    await Isar.initializeIsarCore(download: true);
  } finally {
    HttpOverrides.global = overrides;
  }
}

/// The player of a series with [episodes] episodes, on [platform], playing
/// what [videos] says each has.
class PlayerPage {
  PlayerPage._(this.tester, this.router);

  final WidgetTester tester;
  final GoRouter router;

  /// Every mpv made, one for each page.
  final players = <FakeMpv>[];
  FakeMpv get mpv => players.last;

  /// The episodes whose videos were asked for.
  final asked = <int>[];

  /// What the next videos wait for.
  Future<void>? _held;

  /// Lets the source take its time over the next videos; gives the call that
  /// has it answer.
  VoidCallback holdVideos() {
    final answer = Completer<void>();
    _held = answer.future;
    return answer.complete;
  }

  static List<vid.Video> oneVideo(Chapter episode) => [
    vid.Video('https://v.test/${episode.id}', '1080p', ''),
  ];

  static Future<PlayerPage> open(
    WidgetTester tester, {
    int episodes = 3,
    int episode = 1,
    List<vid.Video> Function(Chapter episode) videos = oneVideo,
    List<Override> overrides = const [],
    Settings? settings,
    bool picture = true,
    void Function()? seed,
    List<String>? connections,
    TargetPlatform platform = TargetPlatform.iOS,
  }) async {
    debugPlatformOverride = platform;
    addTearDown(() => debugPlatformOverride = null);
    for (final channel in const [
      'com.kodjodevf.mangayomi.now_playing',
      'com.kodjodevf.mangayomi.screen_brightness',
      'com.alexmercerind/media_kit_video',
      'dev.fluttercommunity.plus/connectivity_status',
      'com.alexmercerind/media_kit_video/pip',
      'com.kurenai7968.volume_controller.method',
      'dev.fluttercommunity.plus/connectivity',
      'dev.fluttercommunity.plus/wakelock',
      'plugins.flutter.io/path_provider',
    ]) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(channel),
        (call) async => null,
      );
    }
    final directory = Directory.systemTemp.createTempSync('player_page');
    addTearDown(() {
      // A test that failed left the database open.
      if (!isar.isOpen) directory.deleteSync(recursive: true);
    });
    isar = Isar.openSync(
      [
        MangaSchema,
        ChapterSchema,
        SettingsSchema,
        HistorySchema,
        SourceSchema,
        DownloadSchema,
        TrackSchema,
        TrackPreferenceSchema,
        CustomButtonSchema,
        UpdateSchema,
        VocabularyWordSchema,
      ],
      directory: directory.path,
      name: 'player_page',
    );
    isar.writeTxnSync(() {
      isar.settings.putSync((settings ?? Settings())..webEpisodeInfo = false);
      final manga = Manga(
        id: 1,
        source: 'Site',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: null,
        lang: 'en',
        link: '/show',
        name: 'Show',
        status: Status.ongoing,
        description: '',
        sourceId: 1,
        itemType: ItemType.anime,
      )..lastUpdate = 1;
      isar.mangas.putSync(manga);
      for (var i = 1; i <= episodes; i++) {
        final chapter = Chapter(
          id: i,
          mangaId: 1,
          name: 'Episode $i',
          url: '/$i',
        );
        isar.chapters.putSync(chapter..manga.value = manga);
        chapter.manga.saveSync();
      }
      seed?.call();
    });

    late final PlayerPage page;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (call) async => page.connections,
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: Text('Title page'),
            bottomNavigationBar: ListeningBar(),
          ),
        ),
        GoRoute(
          path: '/manga-reader/detail',
          pageBuilder: (_, state) => transitionPage(
            key: state.pageKey,
            child: Material(child: Text('Page of ${state.extra}')),
          ),
        ),
        GoRoute(
          path: '/animePlayerView',
          pageBuilder: (_, state) => transitionPage(
            key: state.pageKey,
            child: AnimePlayerView(
              key: ValueKey('animePlayer-${state.extra}'),
              episodeId: state.extra! as int,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    page = PlayerPage._(tester, router)..connections = connections;
    await tester.runAsync(
      () => SeriesPicks.load(File('${directory.path}/series_picks.json')),
    );
    debugPlatformPlayer = () {
      final mpv = FakeMpv();
      page.players.add(mpv);
      return mpv;
    };
    addTearDown(() => debugPlatformPlayer = null);
    addTearDown(() => playerSleep.set(null));

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          getVideoListProvider.overrideWith((ref, chapter) async {
            page.asked.add(chapter.id!);
            await page._held;
            return (videos(chapter), false, <String>[], null);
          }),
          getDanmakuProvider.overrideWith((ref, _) async => const []),
          danmakuSearchFactoryProvider.overrideWithValue((chapter) {
            page.searched.add(chapter.id!);
            return DanmakuSearch(
              query: () async => const EpisodeQuery(names: []),
              platforms: const [],
            );
          }),
          ...overrides,
        ],
        child: MaterialApp.router(
          theme: buildShioriTheme(
            brightness: Brightness.dark,
            colors: FlexColor.schemesList[2].dark,
            tintSurfaces: false,
            blendLevel: 10,
            density: ShioriDensity.phone,
          ),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => Stack(
            children: [const KeptPlayer(), BotToastInit()(context, child)],
          ),
          routerConfig: router,
        ),
      ),
    );
    unawaited(router.push('/animePlayerView', extra: episode));
    await pumpUntil(tester, () => page.players.isNotEmpty);
    await page.settle();
    if (picture) {
      page.mpv.has(videoTracks);
      await page.settle();
    }
    return page;
  }

  /// The episodes whose comments can be looked for.
  final searched = <int>[];

  /// What the phone says it is connected by; null for nothing said.
  List<String>? connections;

  /// The network comes back.
  Future<void> connect() async {
    connections = const ['wifi'];
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'dev.fluttercommunity.plus/connectivity_status',
      const StandardMethodCodec().encodeSuccessEnvelope(connections),
      (_) {},
    );
    await settle();
  }

  /// Lets what the database and the streams owe arrive.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Chapter saved(int id) => isar.chapters.getSync(id)!;

  /// Pumps until [done]; then lets what follows it arrive.
  Future<void> until(bool Function() done) async {
    await pumpUntil(tester, done, step: const Duration(milliseconds: 100));
    await settle();
  }

  /// The app leaves the screen, and comes back.
  Future<void> away() => _app(const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]);
  Future<void> back() => _app(const [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]);

  Future<void> _app(List<AppLifecycleState> states) async {
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
    await settle();
  }

  /// Back to the title's page, as the viewer leaves. [paused] first, a book
  /// ends with its page.
  Future<void> leave({bool paused = false}) async {
    if (paused) await mpv.pause();
    router.pop();
    await settle();
    await tester.pump(const Duration(seconds: 1));
    await settle();
  }

  /// Leaves the player and closes everything.
  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    // The players go once their listeners have, and on Windows a moment later.
    await settle();
    await tester.pump(const Duration(seconds: 1));
    await handOverQueue(tester);
    await settle();
    await handOverQueue(tester);
    await unmountAndClose(tester, isar);
  }
}
