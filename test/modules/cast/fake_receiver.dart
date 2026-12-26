import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/modules/cast/cast_channel.dart';
import 'package:mangayomi/modules/cast/casting.dart';

// A certificate of its own, as a Cast device's is; it guards nothing.
const _certificate = '''
-----BEGIN CERTIFICATE-----
MIIBfDCCASOgAwIBAgIUYd9ZhjTFWIXJOlgqgkVVu5xYesEwCgYIKoZIzj0EAwIw
FDESMBAGA1UEAwwJY2FzdCB0ZXN0MB4XDTI2MTIyMjE5MDg1MFoXDTQ2MTIxNzE5
MDg1MFowFDESMBAGA1UEAwwJY2FzdCB0ZXN0MFkwEwYHKoZIzj0CAQYIKoZIzj0D
AQcDQgAEwP80Gc5Jr4WanlPaNXOitraZKaqz7ffenSGub5o/+hYtpg9GLPdz92Vp
2tf6pOYdq/0MHHKPc21mXpjodEfwPaNTMFEwHQYDVR0OBBYEFBUqqjRzMm0Ob4it
0ezQCMmsatmvMB8GA1UdIwQYMBaAFBUqqjRzMm0Ob4it0ezQCMmsatmvMA8GA1Ud
EwEB/wQFMAMBAf8wCgYIKoZIzj0EAwIDRwAwRAIgRrirQBR2c7YnmrwTmr+04XMP
9wTVG4CGY21RhQrAbpoCIGDcYHut4k7LGJrp7TvLRK+pd6wcMXDb2JKfw5VkUTqe
-----END CERTIFICATE-----
''';
const _key = '''
-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgCX7lHwFJ7Fejde6B
lfyadSAud5Fiw/o15WZ8vqNAosmhRANCAATA/zQZzkmvhZqeU9o1c6K2tpkpqrPt
996dIa5vmj/6Fi2mD0Ys93P3ZWna1/qk5h2r/Qwcco9zbWZemOh0R/A9
-----END PRIVATE KEY-----
''';

/// A Chromecast as far as the Cast protocol goes, on this machine.
class FakeReceiver {
  FakeReceiver._(this._server) {
    _server.listen(_accept, onError: (Object _) {});
  }

  static Future<FakeReceiver> start() async => FakeReceiver._(
    await SecureServerSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
      SecurityContext()
        ..useCertificateChainBytes(utf8.encode(_certificate))
        ..usePrivateKeyBytes(utf8.encode(_key)),
    ),
  );

  final SecureServerSocket _server;
  final _sockets = <SecureSocket>[];

  /// Everything a sender said.
  final received = <CastMessage>[];

  /// Whether a load of this address is refused.
  bool Function(Map load) refuses = (_) => false;

  /// Answers nothing, as a TV that left.
  bool silent = false;

  String? session;
  Map<String, dynamic>? media;
  int _sessions = 0;
  int _medias = 0;

  double level = 0.5;
  bool muted = false;

  /// The subtitle tracks and speed the sender asked for.
  List<int>? tracks;
  double speed = 1;

  /// What it says it can do with what plays; null says nothing.
  int? commands;

  CastDevice get device => CastDevice(
    id: 'fake',
    name: 'Living room',
    host: InternetAddress.loopbackIPv4.address,
    port: _server.port,
  );

  Iterable<Map<String, dynamic>> said(String type) =>
      received.where((m) => m.payload['type'] == type).map((m) => m.payload);

  void _accept(SecureSocket socket) {
    _sockets.add(socket);
    final framer = CastFramer();
    socket.listen(
      (bytes) {
        for (final frame in framer.add(bytes)) {
          final message = CastMessage.decode(frame)!;
          received.add(message);
          if (!silent) _answer(socket, message);
        }
      },
      onError: (Object _) {},
      onDone: () => _sockets.remove(socket),
    );
    socket.done.ignore();
  }

  void _send(
    SecureSocket socket,
    String namespace,
    Map<String, dynamic> payload, {
    String source = 'receiver-0',
  }) => socket.add(
    CastMessage(source, CastChannel.sender, namespace, payload).encode(),
  );

  Map<String, dynamic> _receiverStatus([Object? request]) => {
    'type': 'RECEIVER_STATUS',
    'requestId': request ?? 0,
    'status': {
      if (session != null)
        'applications': [
          {'appId': 'CC1AD845', 'sessionId': session, 'transportId': 'web'},
        ],
      'volume': {'level': level, 'muted': muted, 'controlType': 'attenuation'},
    },
  };

  Map<String, dynamic> _mediaStatus([Object? request]) => {
    'type': 'MEDIA_STATUS',
    'requestId': request ?? 0,
    'status': [?media],
  };

  void _answer(SecureSocket socket, CastMessage message) {
    final payload = message.payload;
    final request = payload['requestId'];
    void reply(Map<String, dynamic> answer) =>
        _send(socket, message.namespace, answer, source: message.destination);
    switch ((message.namespace, payload['type'])) {
      case (CastNamespace.heartbeat, 'PING'):
        reply({'type': 'PONG'});
      case (CastNamespace.receiver, 'LAUNCH'):
        session = 'session-${++_sessions}';
        media = null;
        reply(_receiverStatus(request));
      case (CastNamespace.receiver, 'STOP'):
        session = media = null;
        reply(_receiverStatus(request));
      case (CastNamespace.receiver, 'SET_VOLUME'):
        final volume = payload['volume'] as Map;
        level = (volume['level'] as num?)?.toDouble() ?? level;
        muted = volume['muted'] as bool? ?? muted;
        reply(_receiverStatus(request));
      case (CastNamespace.receiver, _):
        reply(_receiverStatus(request));
      case (CastNamespace.media, 'LOAD'):
        if (refuses(payload['media'] as Map)) {
          reply({'type': 'LOAD_FAILED', 'requestId': request});
          return;
        }
        if (media case final old?) {
          reply({
            'type': 'MEDIA_STATUS',
            'requestId': 0,
            'status': [
              {...old, 'playerState': 'IDLE', 'idleReason': 'INTERRUPTED'},
            ],
          });
        }
        media = {
          'mediaSessionId': ++_medias,
          'playerState': payload['autoplay'] == true ? 'PLAYING' : 'PAUSED',
          'currentTime': payload['currentTime'],
          'media': {'duration': 1440},
          'supportedMediaCommands': ?commands,
        };
        reply(_mediaStatus(request));
      case (CastNamespace.media, final type):
        final now = media;
        if (now == null) return reply(_mediaStatus(request));
        if (type == 'PLAY') now['playerState'] = 'PLAYING';
        if (type == 'PAUSE') now['playerState'] = 'PAUSED';
        if (type == 'SEEK') now['currentTime'] = payload['currentTime'];
        if (type == 'EDIT_TRACKS_INFO') {
          tracks = (payload['activeTrackIds'] as List).cast<int>();
        }
        if (type == 'SET_PLAYBACK_RATE') {
          speed = (payload['playbackRate'] as num).toDouble();
        }
        reply(_mediaStatus(request));
    }
  }

  void _toAll(String namespace, Map<String, dynamic> payload) {
    for (final socket in _sockets) {
      _send(socket, namespace, payload, source: 'web');
    }
  }

  /// The TV's clock moves on.
  void at(num seconds) {
    media!['currentTime'] = seconds;
    _toAll(CastNamespace.media, _mediaStatus());
  }

  /// An answer to something asked earlier, as things stood then.
  void answerLate(Object? request) => _toAll(CastNamespace.media, {
    'type': 'MEDIA_STATUS',
    'requestId': request,
    'status': [
      {...media!, 'playerState': 'PLAYING'},
    ],
  });

  /// The video plays to its end.
  void finish() {
    final ended = {...media!, 'playerState': 'IDLE', 'idleReason': 'FINISHED'};
    media = null;
    _toAll(CastNamespace.media, {
      'type': 'MEDIA_STATUS',
      'status': [ended],
    });
  }

  /// The volume changed with the TV's own remote.
  void turn(double to) {
    level = to;
    for (final socket in _sockets) {
      _send(socket, CastNamespace.receiver, _receiverStatus());
    }
  }

  /// Stopped with the TV's own remote.
  void stopFromTv() {
    session = media = null;
    for (final socket in _sockets) {
      _send(socket, CastNamespace.receiver, _receiverStatus());
    }
  }

  /// The connections drop, as when a network is left; the app runs on.
  void drop() {
    for (final socket in [..._sockets]) {
      socket.destroy();
    }
    _sockets.clear();
  }

  Future<void> close() async {
    drop();
    await _server.close();
  }
}
