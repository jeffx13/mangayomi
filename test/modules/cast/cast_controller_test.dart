import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_media.dart';
import 'package:mangayomi/modules/cast/cast_platform.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/cast/chromecast.dart';

import 'fake_receiver.dart';

const _video = CastSource(
  url: 'https://cdn.example/a.m3u8',
  headers: {'referer': 'https://site.example/'},
  container: 'hls',
  duration: Duration(minutes: 24),
);

/// The player, as far as the casting sees it.
class _Player implements CastHost {
  CastSource source = _video;
  final log = <String>[];
  Duration place = const Duration(seconds: 30);

  @override
  Future<CastSource> castSource() async => source;
  @override
  Duration get castFrom => place;
  @override
  bool get castWasPlaying => true;
  double speed = 1;
  @override
  double get castSpeed => speed;
  @override
  Future<void> castPauseHere() async => log.add('paused here');
  @override
  void castAt(CastStatus status) => place = status.position;
  @override
  void castFinished() => log.add('finished');
  @override
  void castSubtitlePicked(int? index) => log.add('subtitle $index');
  @override
  void castReturned(Duration at, {required bool play}) =>
      log.add('back at ${at.inSeconds}${play ? ' playing' : ''}');
  @override
  void castProblem(CastProblem problem) => log.add(problem.kind.name);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeReceiver tv;
  late _Player player;
  late CastController cast;
  final awake = <bool>[];

  setUp(() async {
    tv = await FakeReceiver.start();
    player = _Player();
    awake.clear();
    // As on an iPhone, where the app is kept running by its own silence.
    CastPlatform.debugSupported = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(CastPlatform.channel, (call) async {
          if (call.method == 'silence') awake.add(call.arguments as bool);
          return null;
        });
    cast = CastController(
      player,
      connect: (device, {rejoin}) => ChromecastTarget.connect(
        device,
        rejoin: rejoin,
        poll: const Duration(milliseconds: 100),
      ),
      reconnectWaits: const [
        Duration.zero,
        Duration(milliseconds: 100),
        Duration(milliseconds: 100),
      ],
    );
  });

  tearDown(() async {
    cast.dispose();
    await tv.close();
    CastPlatform.debugSupported = null;
  });

  Future<void> until(bool Function() done) async {
    final started = DateTime.now();
    while (!done()) {
      if (DateTime.now().difference(started) > const Duration(seconds: 8)) {
        fail('never happened: ${player.log}');
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  String loaded() => tv.said('LOAD').last['media']['contentId'] as String;

  test('the video goes to the TV through the proxy, and its place comes '
      'back', () async {
    await cast.start(tv.device);
    expect(cast.phase, CastPhase.casting);
    expect(cast.playing, isTrue);
    expect(player.log, ['paused here']);
    expect(tv.said('LOAD').single['currentTime'], 30);
    expect(loaded(), startsWith('http://127.0.0.1:'));
    expect(awake, [true]);

    tv.at(600);
    await until(() => player.place >= const Duration(seconds: 600));

    cast.pause();
    expect(cast.playing, isFalse);
    // Paused, nothing needs the app: the lock screen shows play.
    expect(awake, [true, false]);
    await until(() => tv.media!['playerState'] == 'PAUSED');

    cast.skip(const Duration(seconds: -10));
    await until(() => tv.said('SEEK').isNotEmpty);
    expect(tv.said('SEEK').single['currentTime'], closeTo(590, 3));

    await cast.stop();
    expect(cast.active, isFalse);
    // Paused on the TV, it stays paused here.
    expect(player.log.last, startsWith('back at 59'));
    expect(player.log.last, isNot(endsWith('playing')));
    expect(tv.session, isNull);
  });

  test('the speed set here goes to the TV', () async {
    player.speed = 1.5;
    await cast.start(tv.device);
    await until(() => tv.said('SET_PLAYBACK_RATE').isNotEmpty);
    expect(tv.said('SET_PLAYBACK_RATE').single['playbackRate'], 1.5);
    expect(cast.rate, 1.5);
    await cast.stop();
  });

  test('a video that ends is told once, and the next goes to the same '
      'TV', () async {
    await cast.start(tv.device);
    tv.finish();
    await until(() => player.log.contains('finished'));
    expect(cast.playing, isFalse);

    cast.changing();
    player.source = const CastSource(url: 'https://cdn.example/b.mp4');
    await cast.reload(Duration.zero);
    // It needs nothing of this device, so the TV fetches it itself.
    expect(loaded(), 'https://cdn.example/b.mp4');
    expect(cast.playing, isTrue);
    expect(tv.said('LAUNCH'), hasLength(1));
    expect(player.log.where((l) => l == 'finished'), hasLength(1));
  });

  test(
    'going on to the next video while paused keeps the app running',
    () async {
      await cast.start(tv.device);
      cast.pause();
      // Before the next video is anywhere near: iOS would suspend the app.
      cast.changing();
      expect(awake, [true, false, true]);
    },
  );

  test('the times of the video before are not shown for the next', () async {
    await cast.start(tv.device);
    cast.changing(to: Duration.zero);
    expect((cast.position, cast.duration), (Duration.zero, Duration.zero));
  });

  test('a next video that does not come leaves the TV with its own', () async {
    await cast.start(tv.device);
    cast.changing();
    cast.unchanged();
    expect((cast.loading, cast.playing), (false, true));
    cast.pause();
    await until(() => tv.media!['playerState'] == 'PAUSED');
  });

  test('one that does not come before the TV is there leaves it the video '
      'in the player', () async {
    final starting = cast.start(tv.device);
    cast.changing();
    cast.unchanged();
    await starting;
    await until(() => cast.playing);
    expect(tv.said('LOAD'), hasLength(1));
  });

  group('an episode opened before the TV is there is the one it plays', () {
    const next = CastSource(url: 'https://cdn.example/b.mp4');

    test('on the way to it', () async {
      final starting = cast.start(tv.device);
      cast.changing();
      player.source = next;
      await cast.reload(const Duration(seconds: 5));
      await starting;
      expect(cast.playing, isTrue);
      expect(loaded(), next.url);
      expect(tv.said('LOAD').single['currentTime'], 5);
    });

    test('its videos still to come', () async {
      final starting = cast.start(tv.device);
      cast.changing();
      await starting;
      expect(tv.said('LOAD'), isEmpty);
      player.source = next;
      await cast.reload(const Duration(seconds: 5));
      expect(cast.playing, isTrue);
      expect(loaded(), next.url);
    });

    test('after a dropped connection', () async {
      await cast.start(tv.device);
      var changed = false;
      cast.addListener(() {
        if (changed || cast.phase != CastPhase.reconnecting) return;
        changed = true;
        player.source = next;
        unawaited(cast.reload(const Duration(seconds: 5)));
      });
      tv.drop();
      await until(() => tv.said('LOAD').length == 2 && cast.playing);
      expect(loaded(), next.url);
      expect(tv.said('LOAD').last['currentTime'], 5);
    });
  });

  test('an address the TV refuses is offered through the proxy', () async {
    player.source = const CastSource(url: 'https://cdn.example/a.m3u8');
    tv.refuses = (media) => (media['contentId'] as String).startsWith('https');
    await cast.start(tv.device);
    expect(cast.phase, CastPhase.casting);
    expect(tv.said('LOAD'), hasLength(2));
    expect(loaded(), startsWith('http://127.0.0.1:'));
  });

  test('a video the TV refuses every way goes on here', () async {
    tv.refuses = (_) => true;
    await cast.start(tv.device);
    expect(cast.active, isFalse);
    expect(player.log, ['paused here', 'back at 30 playing', 'unplayable']);
    // HLS is tried a last time as fragmented MP4.
    expect(tv.said('LOAD').last['media']['hlsSegmentFormat'], 'fmp4');
    expect(awake.last, isFalse);
  });

  test('what cannot play there is not tried', () async {
    player.source = const CastSource(url: 'x', isTorrent: true);
    await cast.start(tv.device);
    expect(player.log, ['blocked']);
    expect(tv.received, isEmpty);
  });

  test('a connection that drops is taken up again', () async {
    await cast.start(tv.device);
    // Back within a few milliseconds here, too fast to be caught looking.
    final phases = <CastPhase>[];
    cast.addListener(() => phases.add(cast.phase));
    tv.drop();
    await until(
      () =>
          phases.contains(CastPhase.reconnecting) &&
          cast.phase == CastPhase.casting,
    );
    expect(tv.said('LAUNCH'), hasLength(1));
    expect(player.log, ['paused here']);
  });

  test('a TV that does not come back ends the cast, paused here', () async {
    await cast.start(tv.device);
    tv.at(100);
    await until(() => player.place >= const Duration(seconds: 100));
    await tv.close();
    await until(() => !cast.active);
    expect(player.log.sublist(1), [startsWith('back at 10'), 'lost']);
    expect(awake.last, isFalse);
  });

  test('stopping it on the TV ends the cast here too', () async {
    await cast.start(tv.device);
    tv.stopFromTv();
    await until(() => !cast.active);
    expect(player.log.last, 'stopped');
  });

  test('the AirPlay device picked gets the video, until it is gone', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    // As Cast.swift reports.
    Future<void> native(String method, Object? arguments) =>
        messenger.handlePlatformMessage(
          CastPlatform.channel.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          null,
        );
    Map<String, Object> playback(num position) => {
      'position': position,
      'duration': 1440.0,
      'playing': true,
      'buffering': false,
      'external': true,
      'ready': true,
    };
    final loads = <Map>[];
    messenger.setMockMethodCallHandler(CastPlatform.channel, (call) async {
      if (call.method == 'load') {
        loads.add(call.arguments as Map);
        Timer.run(() => native('playback', playback(30)));
      }
      return null;
    });
    player.source = const CastSource(url: 'https://cdn.example/a.mp4');
    final airPlay = CastController(
      player,
      airPlayAddress: () async => InternetAddress.loopbackIPv4,
    )..watchRoutes();
    addTearDown(airPlay.dispose);
    await Future<void>.delayed(Duration.zero);

    // Where the sound already goes is not a pick.
    await native('route', 'Kitchen speaker');
    expect(airPlay.active, isFalse);
    await native('route', 'Apple TV');
    await until(() => airPlay.phase == CastPhase.casting);
    expect(airPlay.device, 'Apple TV');
    expect(loads.single['url'], 'https://cdn.example/a.mp4');
    expect(loads.single['position'], 30);

    await native('playback', playback(100));
    await until(() => player.place >= const Duration(seconds: 100));
    await native('route', null);
    await until(() => !airPlay.active);
    expect(player.log.sublist(1), [startsWith('back at 10'), 'stopped']);
  });

  test('sound goes to an AirPlay speaker, which has no screen', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(CastPlatform.channel, (call) async {
      if (call.method == 'load') {
        Timer.run(
          () => messenger.handlePlatformMessage(
            CastPlatform.channel.name,
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('playback', {
                'position': 30,
                'playing': true,
                'buffering': false,
                'external': false,
                'ready': true,
              }),
            ),
            null,
          ),
        );
      }
      return null;
    });
    player.source = const CastSource(
      url: 'https://cdn.example/a.mp3',
      sound: true,
    );
    final airPlay = CastController(
      player,
      airPlayAddress: () async => InternetAddress.loopbackIPv4,
    );
    addTearDown(airPlay.dispose);
    await airPlay.startAirPlay('Kitchen speaker');
    expect(airPlay.phase, CastPhase.casting);
  });

  test(
    'the lock screen and the sleep timer see the TV as what plays',
    () async {
      await cast.start(tv.device);
      final RemotePlayback remote = cast;
      expect(remote.duration, const Duration(minutes: 24));
      remote.toggle();
      await until(() => tv.media!['playerState'] == 'PAUSED' && !cast.playing);
      remote.toggle();
      await until(() => tv.media!['playerState'] == 'PLAYING');
      remote.seek(const Duration(hours: 9));
      await until(() => tv.said('SEEK').isNotEmpty);
      expect(tv.said('SEEK').single['currentTime'], 24 * 60);
    },
  );
}
