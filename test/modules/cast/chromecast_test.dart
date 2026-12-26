import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/cast/cast_channel.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/cast/chromecast.dart';
import 'package:mangayomi/modules/cast/mdns.dart';

import 'fake_receiver.dart';

const _load = CastLoad(
  url: 'http://10.0.0.2:1/a/playlist.m3u8',
  contentType: 'application/vnd.apple.mpegurl',
  tracks: [CastTextTrack(url: 'http://10.0.0.2:1/b/s.vtt', name: 'English')],
  track: 0,
);

/// A DNS name as it is written into a packet.
List<int> _name(String name) => [
  for (final label in name.split('.')) ...[label.length, ...label.codeUnits],
  0,
];

List<int> _record(List<int> name, int type, List<int> data) => [
  ...name,
  0, type, 0x80, 0x01, 0, 0, 0, 120, // class IN, two minutes
  data.length >> 8, data.length & 0xFF, ...data,
];

void main() {
  late FakeReceiver tv;
  ChromecastTarget? target;
  final events = <CastEvent>[];

  setUp(() async {
    tv = await FakeReceiver.start();
    events.clear();
  });
  tearDown(() async {
    await target?.close();
    target = null;
    await tv.close();
  });

  Future<ChromecastTarget> connect({
    String? rejoin,
    // Long, or a busy machine is taken for a TV that left.
    Duration heartbeat = const Duration(seconds: 3),
  }) async {
    final connected = target = await ChromecastTarget.connect(
      tv.device,
      rejoin: rejoin,
      heartbeat: heartbeat,
      poll: const Duration(milliseconds: 100),
    );
    connected.events.listen(events.add);
    return connected;
  }

  Future<void> until(bool Function() done) async {
    final started = DateTime.now();
    while (!done()) {
      if (DateTime.now().difference(started) > const Duration(seconds: 5)) {
        fail('never happened');
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  test('a message survives the wire, however it is cut up', () {
    final sent = CastMessage('sender-0', 'receiver-0', 'urn:x', {
      'type': 'LOAD',
      'title': 'x' * 300,
    }).encode();
    final framer = CastFramer();
    final frames = [
      ...framer.add(sent.sublist(0, 3)),
      ...framer.add(sent.sublist(3, 100)),
      ...framer.add([...sent.sublist(100), ...sent]),
    ];
    expect(frames, hasLength(2));
    final message = CastMessage.decode(frames.last)!;
    expect(message.destination, 'receiver-0');
    expect(message.payload['title'], 'x' * 300);
  });

  test('a load starts the media receiver and says where the TV is', () async {
    final cast = await connect();
    await cast.load(_load, start: const Duration(seconds: 90));

    final load = tv.said('LOAD').single;
    expect(load['currentTime'], 90);
    expect(load['media']['contentId'], _load.url);
    expect(load['media']['tracks'].single['trackContentType'], 'text/vtt');
    expect(load['activeTrackIds'], [1]);
    expect(cast.volume, 0.5);

    tv.at(125);
    await until(
      () => events.whereType<CastProgress>().any(
        (e) =>
            e.status.position == const Duration(seconds: 125) &&
            e.status.playing,
      ),
    );

    await cast.pause();
    await cast.seek(const Duration(seconds: 7));
    await until(
      () => events.whereType<CastProgress>().any(
        (e) =>
            e.status.position == const Duration(seconds: 7) &&
            !e.status.playing,
      ),
    );

    tv.finish();
    await until(() => events.whereType<CastFinished>().isNotEmpty);
    expect(events.whereType<CastEnded>(), isEmpty);
  });

  test('an answer older than the last command does not undo it', () async {
    final cast = await connect();
    await cast.load(_load);
    await cast.pause();
    await until(
      () => events.whereType<CastProgress>().any((e) => !e.status.playing),
    );
    events.clear();
    tv.answerLate(tv.said('LOAD').single['requestId']);
    tv.at(3);
    await until(
      () => events.whereType<CastProgress>().any(
        (e) => e.status.position == const Duration(seconds: 3),
      ),
    );
    expect(
      events.whereType<CastProgress>().where((e) => e.status.playing),
      isEmpty,
    );
  });

  test('a refused load fails as one the TV cannot play', () async {
    final cast = await connect();
    tv.refuses = (_) => true;
    await expectLater(
      cast.load(_load),
      throwsA(
        isA<CastException>().having((e) => e.unplayable, 'unplayable', true),
      ),
    );
    // Another try on the same connection goes through.
    tv.refuses = (_) => false;
    await cast.load(_load);
  });

  test('a second load replaces the first without ending the cast', () async {
    final cast = await connect();
    await cast.load(_load);
    await cast.load(_load, start: const Duration(seconds: 1));
    await until(() => events.whereType<CastProgress>().length > 2);
    expect(events.whereType<CastEnded>(), isEmpty);
  });

  test('stopping from the TV ends the cast', () async {
    final cast = await connect();
    await cast.load(_load);
    tv.stopFromTv();
    await until(() => events.whereType<CastEnded>().isNotEmpty);
    expect(events.whereType<CastEnded>().single.reason, CastEnd.stopped);
  });

  test('a TV that stops answering is lost', () async {
    final cast = await connect(heartbeat: const Duration(milliseconds: 500));
    await cast.load(_load);
    tv.silent = true;
    await until(() => events.whereType<CastEnded>().isNotEmpty);
    expect(events.whereType<CastEnded>().single.reason, CastEnd.lost);
  });

  test('a lost session is rejoined while the TV still has it', () async {
    final first = await connect();
    await first.load(_load);
    final session = first.sessionId;
    tv.drop();
    await until(() => events.whereType<CastEnded>().isNotEmpty);

    final again = await connect(rejoin: session);
    expect(again.hasMedia, isTrue);
    expect(tv.said('LAUNCH'), hasLength(1));

    tv.session = null;
    await expectLater(
      connect(rejoin: session),
      throwsA(isA<CastSessionGone>()),
    );
  });

  test("the TV's volume, tracks and speed are set and followed", () async {
    tv.muted = true;
    tv.commands = 1;
    final tvTarget = await connect();
    await tvTarget.load(_load);
    expect(tvTarget.volume, 0);
    await until(() => !tvTarget.takesRate);
    await tvTarget.setVolume(0.8);
    await until(() => tv.level == 0.8 && !tv.muted);
    events.clear();
    tv.turn(0.2);
    await until(() => tvTarget.volume == 0.2);
    expect(events.whereType<CastVolumeChanged>(), isNotEmpty);
    await tvTarget.showTrack(null);
    await tvTarget.setRate(3);
    await until(() => tv.speed == 2 && tv.tracks != null);
    expect(tv.tracks, isEmpty);
  });

  test('closing stops what the TV plays', () async {
    final cast = await connect();
    await cast.load(_load);
    await cast.close();
    await until(() => tv.session == null);
  });

  test('the answer to a search names the TV and where it is', () {
    final instance = _name('Chromecast-abc._googlecast._tcp.local');
    final host = _name('abc.local');
    final packet = Uint8List.fromList([
      0, 0, 0x84, 0, 0, 0, 0, 1, 0, 0, 0, 3,
      ..._record(_name(castService), 12, instance),
      // The later names point back at the first record's.
      ..._record(
        [0xC0, 12 + _name(castService).length + 10],
        33,
        [
          0, 0, 0, 0, 0x1F, 0x49, ...host, //
        ],
      ),
      ..._record(instance, 16, [
        for (final entry in [
          'id=abc',
          'fn=Living room TV',
          'md=Chromecast',
        ]) ...[entry.length, ...entry.codeUnits],
      ]),
      ..._record(host, 1, [192, 168, 1, 20]),
    ]);
    final device = parseMdns(packet, '192.168.1.99').single;
    expect(device.name, 'Living room TV');
    expect(device.model, 'Chromecast');
    expect((device.host, device.port), ('192.168.1.20', 8009));

    expect(parseMdns(mdnsQuery(), 'x'), isEmpty);
    expect(parseMdns(packet.sublist(0, 60), 'x'), isEmpty);
  });
}
