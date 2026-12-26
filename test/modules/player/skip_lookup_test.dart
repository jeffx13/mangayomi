import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/video.dart' hide Track;
import 'package:mangayomi/modules/player/find_subtitles/subtitle_providers.dart';
import 'package:mangayomi/modules/player/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:media_kit/media_kit.dart' hide Track;

import '../../support/pump_until.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
  });

  /// The third of a second cour, 24 minutes, with AniSkip on.
  Future<Chapter> openShow(
    WidgetTester tester,
    Settings settings, {
    List<String> genre = const [],
  }) async {
    final directory = Directory.systemTemp.createTempSync('skip_lookup');
    addTearDown(() => directory.deleteSync(recursive: true));
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    // A second cour, listed by its source as episodes 13 to 24.
    File('${directory.path}/episode_info/1.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        jsonEncode(
          ShowInfo(
            name: 'Show',
            fetchedAt: 0,
            malId: 5,
            episodes: [
              for (var n = 1; n <= 12; n++)
                WebEpisode(number: n, absolute: n + 12),
            ],
          ).toJson(),
        ),
      );
    isar = Isar.openSync(
      [MangaSchema, ChapterSchema, SettingsSchema, TrackSchema],
      directory: directory.path,
      name: 'skip_lookup',
    );
    final manga = Manga(
      id: 1,
      source: 'Source',
      author: '',
      artist: '',
      genre: genre,
      imageUrl: null,
      lang: 'en',
      link: '/show',
      name: 'Show',
      status: Status.ongoing,
      description: '',
      sourceId: 1,
      itemType: ItemType.anime,
    );
    final episodes = [
      for (var n = 13; n <= 24; n++)
        Chapter(id: n, mangaId: 1, name: 'Episode $n')..manga.value = manga,
    ];
    isar.writeTxnSync(() {
      isar.settings.putSync(settings..enableAniSkip = true);
      isar.mangas.putSync(manga);
      for (final episode in episodes) {
        isar.chapters.putSync(episode);
        episode.manga.saveSync();
      }
    });

    return episodes[2];
  }

  Future<_HostState> pumpHost(
    WidgetTester tester,
    Chapter episode, {
    http.Client? client,
  }) async {
    final host = GlobalKey<_HostState>();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          subtitleNetProvider.overrideWithValue(ServiceNet(client: client)),
        ],
        child: _Host(key: host, episode: episode),
      ),
    );
    final state = host.currentState!..startSkips();
    addTearDown(state.disposeSkips);
    state.seriesPicks.show = (malId: 5, title: 'Show');
    state.skipTotal.value = const Duration(minutes: 24);
    return state;
  }

  testWidgets("AniSkip is asked with the episode's number in the show", (
    tester,
  ) async {
    final state = await pumpHost(tester, await openShow(tester, Settings()));
    state.lookUpSkips();
    await pumpUntil(tester, () => state.asked.isNotEmpty);
    expect(state.asked, [(5, 3)]);
    await unmountAndClose(tester, isar);
  });

  testWidgets('with AniList away, the show found before is asked about', (
    tester,
  ) async {
    final episode = await openShow(tester, Settings());
    isar.writeTxnSync(
      () => isar.tracks.putSync(
        Track(mangaId: 1, syncId: 2, mediaId: 9, status: TrackStatus.reading),
      ),
    );
    final state = await pumpHost(tester, episode);
    state.seriesPicks
      ..show = null
      ..foundShow = (malId: 5, title: 'Show');

    http.runWithClient(
      state.lookUpSkips,
      () => MockClient((_) => throw const SocketException('offline')),
    );
    await pumpUntil(tester, () => state.asked.isNotEmpty);
    expect(state.asked, [(5, 3)]);
    await unmountAndClose(tester, isar);
  });

  testWidgets('a series that is no anime goes by its number at IMDb', (
    tester,
  ) async {
    final episode = await openShow(
      tester,
      Settings()..enableAutoSkip = true,
      genre: ['国产剧'],
    );
    final asked = <String>[];
    Object answer(Uri uri) => switch (uri) {
      Uri(host: 'v3-cinemeta.strem.io', :final path)
          when path.contains('/catalog/') =>
        {
          'metas': [
            for (final id in ['tt1', 'tt2', 'tt3'])
              {'id': id, 'type': 'series', 'name': id, 'releaseInfo': '2019-'},
          ],
        },
      // A drawn one of the same name, a short one, and the one meant, whose
      // seasons the source counts through.
      Uri(host: 'v3-cinemeta.strem.io', :final path) => {
        'meta': {
          'genres': [if (path.contains('tt1')) 'Animation' else 'Drama'],
          'runtime': path.contains('tt2') ? '2 min' : '24 min',
          'videos': [
            for (final (season, count) in [(1, 10), (2, 14)])
              for (var n = 1; n <= count; n++)
                {'season': season, 'episode': n, 'name': '$n'},
          ],
        },
      },
      Uri(host: 'api.theintrodb.org') => {
        'intro': [
          {'start_ms': null, 'end_ms': 95000},
        ],
        'credits': const [],
      },
      _ => {
        'intro': {'start_ms': 1000, 'end_ms': 60000, 'submission_count': 9},
        'outro': {
          'start_ms': 1380000,
          'end_ms': 1440000,
          'submission_count': 1,
        },
      },
    };
    final client = MockClient((request) async {
      final MapEntry(key: host, value: about) = MapEntry(
        request.url.host,
        request.url.queryParameters,
      );
      if (about['imdb_id'] case final id?) {
        asked.add('$host $id ${about['season']} ${about['episode']}');
      }
      return http.Response.bytes(
        utf8.encode(jsonEncode(answer(request.url))),
        200,
      );
    });
    final state = await pumpHost(tester, episode, client: client);
    state.seriesPicks
      ..show = null
      ..skipEnding = true
      ..endingLength = 30;
    unawaited(state.lookUpSkips());
    await pumpUntil(
      tester,
      () => state.skipReport.value.state == SkipLookup.done,
    );
    expect(state.asked, isEmpty, reason: 'AniSkip knows anime only');
    expect(asked, ['api.theintrodb.org tt3 2 5', 'api.introdb.app tt3 2 5']);
    expect(state.skipReport.value.show, 'tt3 · 2019');
    // What was marked goes before the viewer's own ending, by one person too.
    expect(state.skipRanges.value, [(0, 95000), (1380000, 1440000)]);
    final player = state.trackPlayer as _Player;
    state.followSkips(const Duration(seconds: 5));
    expect(player.seeks, [const Duration(seconds: 95)]);
    state.followSkips(const Duration(minutes: 23, seconds: 1));
    expect(state.ended, 1);

    // Kept, it needs no connection.
    final offline = await pumpHost(
      tester,
      episode,
      client: MockClient((_) => throw const SocketException('offline')),
    );
    offline.seriesPicks.show = null;
    unawaited(offline.lookUpSkips());
    await pumpUntil(tester, () => offline.skipRanges.value.length == 2);
    expect(offline.skipReport.value.show, 'tt3 · 2019');
    await unmountAndClose(tester, isar);
  });

  testWidgets('the player skips an opening once, and ends at the ending', (
    tester,
  ) async {
    final state = await pumpHost(
      tester,
      await openShow(tester, Settings()..enableAutoSkip = true),
    );
    state.found = const [
      (
        part: SkipPart.opening,
        start: Duration.zero,
        end: Duration(seconds: 90),
        mixed: false,
      ),
      (
        part: SkipPart.ending,
        start: Duration(minutes: 23),
        end: Duration(minutes: 24),
        mixed: false,
      ),
    ];
    await state.lookUpSkips();
    final player = state.trackPlayer as _Player;

    state.followSkips(const Duration(seconds: 5));
    state.followSkips(const Duration(seconds: 6));
    expect(player.seeks, [const Duration(seconds: 90)]);
    // Gone back into, it plays.
    state.followSkips(const Duration(seconds: 90));
    state.followSkips(const Duration(seconds: 30));
    expect(player.seeks, hasLength(1));

    final over = state.followSkips(const Duration(minutes: 23, seconds: 1));
    expect(state.ended, 1);
    expect(player.seeks, hasLength(1));
    expect(over, const Duration(minutes: 23));
    await unmountAndClose(tester, isar);
  });
}

class _Host extends ConsumerStatefulWidget {
  const _Host({super.key, required this.episode});

  final Chapter episode;

  @override
  ConsumerState<_Host> createState() => _HostState();
}

class _HostState extends ConsumerState<_Host>
    with AnimeTrackSelectionMixin<_Host>, AnimeSkipMixin<_Host> {
  final asked = <(int, int)>[];

  List<SkipSpan> found = const [];
  int ended = 0;

  @override
  Future<List<SkipSpan>> skipTimes(int malId, int episode, Duration length) {
    asked.add((malId, episode));
    return Future.value(found);
  }

  @override
  final skipPosition = ValueNotifier(Duration.zero);
  @override
  final skipTotal = ValueNotifier<Duration?>(null);
  @override
  void endEpisode() => ended++;
  @override
  bool get skipsNothing => false;

  @override
  final Player trackPlayer = _Player();
  @override
  Chapter get trackEpisode => widget.episode;
  @override
  List<Video> trackVideos = [Video('v', '720p', '')];
  @override
  Video get firstVideoForTracks => trackVideos.first;
  @override
  bool get isLocalForTracks => false;
  @override
  String get defaultSubtitleLanguage => 'English';
  @override
  bool get subtitlesOnByDefault => true;
  @override
  String get preferredAudioLanguagesCsv => '';
  @override
  final selectedVideoPrefs = ValueNotifier<VideoPrefs?>(null);
  @override
  final seriesPicks = SeriesPicks();
  @override
  SeriesPicks get sourcePicks => seriesPicks;
  @override
  Future<void> openMediaFromTrackSelection(
    VideoPrefs prefs, {
    bool play = true,
  }) async {}

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class _Player extends Fake implements Player {
  final seeks = <Duration>[];

  @override
  Future<void> seek(Duration duration) async => seeks.add(duration);
}
