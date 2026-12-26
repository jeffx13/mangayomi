import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/player/mixins/anime_stall_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:media_kit/media_kit.dart' hide Track;

const _connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');
const _changes = 'dev.fluttercommunity.plus/connectivity_status';

void main() {
  var online = true;

  Future<_HostState> pump(WidgetTester tester, {bool torrent = false}) async {
    online = true;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      _connectivity,
      (_) async => [online ? 'wifi' : 'none'],
    );
    addTearDown(() => messenger.setMockMethodCallHandler(_connectivity, null));
    const changes = MethodChannel(_changes);
    messenger.setMockMethodCallHandler(changes, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(changes, null));
    final host = GlobalKey<_HostState>();
    await tester.pumpWidget(
      ProviderScope(
        child: _Host(key: host, torrent: torrent),
      ),
    );
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    return host.currentState!;
  }

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets('a video standing still offers the next server, once a minute', (
    tester,
  ) async {
    final host = await pump(tester);
    await wait(tester, 20);
    expect(host.stall.value, isNull);
    await wait(tester, 2);
    var offer = host.stall.value! as StallOffer;
    expect(offer.other, 'Vid 720p');
    expect(host.opened, isEmpty, reason: 'it never switches by itself');

    offer.keepWaiting();
    await wait(tester, 50);
    expect(host.stall.value, isNull);
    await wait(tester, 15);
    offer = host.stall.value! as StallOffer;

    // It moves again: the offer goes.
    host.player.at(const Duration(minutes: 5, seconds: 1));
    await wait(tester, 1);
    expect(host.stall.value, isNull);
  });

  testWidgets('the server taken plays where this one stood, the pick kept', (
    tester,
  ) async {
    final host = await pump(tester);
    host.seriesPicks.quality = 'Kwik 720p';
    host.activeSubtitleTrack = SubtitleTrack.uri(
      'http://kwik/en.vtt',
      title: 'English',
      language: 'English',
    );
    await wait(tester, 22);
    (host.stall.value! as StallOffer).go();
    expect(host.opened, ['vid-720']);
    expect(host.serverQuality, 'Vid 720p');
    expect(host.seriesPicks.quality, 'Kwik 720p');
    expect(host.activeSubtitleTrack!.id, 'http://vid/en.vtt');
  });

  /// The system's word that the network is now [kind].
  Future<void> network(WidgetTester tester, String kind) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _changes,
      const StandardMethodCodec().encodeSuccessEnvelope([kind]),
      (_) {},
    );
    await tester.pump();
  }

  testWidgets('nothing while paused, offline or expected to stand', (
    tester,
  ) async {
    final host = await pump(tester);
    host.player.state = host.player.state.copyWith(playing: false);
    await wait(tester, 30);
    expect(host.stall.value, isNull, reason: 'paused');

    host.player.state = host.player.state.copyWith(playing: true);
    host.expected = true;
    await wait(tester, 30);
    expect(host.stall.value, isNull, reason: 'off screen');

    host.expected = false;
    online = false;
    await wait(tester, 30);
    expect(host.stall.value, isNull, reason: 'offline');
    expect(host.offline.value, isTrue);
    expect(host.opened, isEmpty);
    online = true;
    await network(tester, 'wifi');
    expect(host.offline.value, isFalse);
    expect(host.opened, ['kwik-720'], reason: 'the same one again, once');
    await network(tester, 'mobile');
    expect(host.opened, hasLength(1));
  });

  testWidgets('a torrent says what it waits for until all of it is here', (
    tester,
  ) async {
    final host = await pump(tester, torrent: true);
    await wait(tester, 22);
    var waiting = host.stall.value! as StallTorrent;
    expect((waiting.peers, waiting.done), (3, 0.25));

    host.torrent = (peers: 0, done: 1);
    await wait(tester, 6);
    expect((host.stall.value! as StallOffer).other, isNull);
  });
}

class _Host extends ConsumerStatefulWidget {
  const _Host({super.key, required this.torrent});

  final bool torrent;

  @override
  ConsumerState<_Host> createState() => _HostState();
}

class _HostState extends ConsumerState<_Host>
    with
        AnimeTrackSelectionMixin<_Host>,
        AnimePlaybackFailureMixin<_Host>,
        AnimeStallMixin<_Host> {
  final player = _Player();
  final opened = <String>[];
  bool expected = false;
  ({int peers, double done}) torrent = (peers: 3, done: 0.25);

  @override
  void initState() {
    super.initState();
    startStallWatch();
  }

  @override
  void dispose() {
    stopStallWatch();
    super.dispose();
  }

  @override
  Player get trackPlayer => player;
  @override
  bool get stallExpected => expected;
  @override
  bool get stallIsTorrent => widget.torrent;
  @override
  Future<({int peers, double done})?> torrentProgress(Uri stream) async =>
      torrent;
  @override
  final trackEpisode = Chapter(mangaId: 1, name: 'Episode 1');
  @override
  List<Video> trackVideos = [
    Video('kwik-720', 'Kwik 720p', ''),
    Video(
      'vid-720',
      'Vid 720p',
      '',
      subtitles: [Track(file: 'http://vid/en.vtt', label: 'English')],
    ),
  ];
  @override
  Video get firstVideoForTracks => trackVideos.first;
  @override
  bool get isLocalForTracks => false;
  @override
  int get heightCap => 0;
  @override
  String get defaultSubtitleLanguage => 'English';
  @override
  bool get subtitlesOnByDefault => true;
  @override
  String get preferredAudioLanguagesCsv => '';
  @override
  final selectedVideoPrefs = ValueNotifier(
    VideoPrefs(
      videoTrack: const VideoTrack('kwik-720', 'Kwik 720p', 'Kwik 720p'),
    ),
  );
  @override
  final seriesPicks = SeriesPicks();
  @override
  SeriesPicks get sourcePicks => seriesPicks;

  @override
  Future<void> openMediaFromTrackSelection(
    VideoPrefs prefs, {
    bool play = true,
  }) async => opened.add(prefs.videoTrack!.id);

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// Playing, and standing still five minutes in.
class _Player extends Fake implements Player {
  @override
  PlayerState state = const PlayerState(
    playing: true,
    position: Duration(minutes: 5),
  );

  void at(Duration position) => state = state.copyWith(position: position);

  @override
  PlatformPlayer? get platform => null;
  @override
  Future<void> stop() async {}
}
