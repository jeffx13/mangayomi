import 'dart:async';
import 'dart:io';

import 'package:mangayomi/modules/cast/cast_channel.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// The app on the TV no longer runs the session asked for.
class CastSessionGone extends CastException {
  const CastSessionGone() : super('the session is over');
}

/// A Chromecast or Google TV playing through Google's default media receiver.
class ChromecastTarget implements CastTarget {
  ChromecastTarget._(this.device, this._channel, this._beat);

  static const mediaReceiver = 'CC1AD845';

  final CastDevice device;
  final CastChannel _channel;
  final Duration _beat;

  final _events = StreamController<CastEvent>();
  final _replies = <int, Completer<Map<String, dynamic>>>{};
  final _started = Completer<void>();
  int _request = 0;

  /// The request that last changed what plays.
  int _command = 0;
  DateTime _heard = DateTime.now();
  Timer? _heartbeat;
  Timer? _poll;
  bool _launching = false;
  String? _sessionId;
  String? _transportId;
  int? _media;
  (int, Completer<void>)? _loading;
  int? _replaced;
  double _volume = 1;
  bool _muted = false;
  bool _volumeFixed = false;
  bool _takesRate = true;
  bool _done = false;

  /// What rejoins this session after the connection was lost.
  String? get sessionId => _sessionId;

  /// Whether the TV holds a video.
  bool get hasMedia => _media != null;

  /// This device's address on the network the TV is on.
  InternetAddress get localAddress => _channel.localAddress;

  /// Connects and starts the receiver app, or with [rejoin] goes back to the
  /// session of that id, throwing [CastSessionGone] when it has ended.
  static Future<ChromecastTarget> connect(
    CastDevice device, {
    String? rejoin,
    Duration heartbeat = const Duration(seconds: 5),
    Duration poll = const Duration(seconds: 2),
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final CastChannel channel;
    try {
      channel = await CastChannel.connect(device.host, device.port);
    } catch (e) {
      throw CastException('$e');
    }
    final target = ChromecastTarget._(device, channel, heartbeat);
    try {
      await target._open(rejoin).timeout(timeout);
    } catch (e) {
      await target.close(stopPlayback: false);
      throw e is CastException ? e : CastException('$e');
    }
    target._poll = Timer.periodic(poll, (_) {
      if (target._media != null) target._sendMedia('GET_STATUS', const {});
    });
    return target;
  }

  Future<void> _open(String? rejoin) async {
    _channel.messages.listen(_receive, onDone: () => _end(CastEnd.lost));
    _channel.send(CastNamespace.connection, const {'type': 'CONNECT'});
    _heartbeat = Timer.periodic(_beat, (_) {
      if (DateTime.now().difference(_heard) > _beat * 3) {
        _end(CastEnd.lost);
      } else {
        _channel.send(CastNamespace.heartbeat, const {'type': 'PING'});
      }
    });
    if (rejoin == null) {
      _launching = true;
      _channel.send(CastNamespace.receiver, {
        'type': 'LAUNCH',
        'appId': mediaReceiver,
        'requestId': ++_request,
      });
      return _started.future;
    }
    final receiver = await _ask(CastNamespace.receiver, {'type': 'GET_STATUS'});
    final app = _apps(receiver).where((a) => a['sessionId'] == rejoin);
    if (app.isEmpty) throw const CastSessionGone();
    _adopt(app.first);
    final reply = await _ask(CastNamespace.media, {
      'type': 'GET_STATUS',
    }, destination: _transportId!);
    if ((reply['status'] as List?)?.firstOrNull case final Map status) {
      _media = status['mediaSessionId'] as int?;
      _report(status);
    }
  }

  Future<Map<String, dynamic>> _ask(
    String namespace,
    Map<String, dynamic> payload, {
    String destination = CastChannel.platform,
  }) {
    final id = ++_request;
    final reply = _replies[id] = Completer();
    _channel.send(namespace, {
      ...payload,
      'requestId': id,
    }, destination: destination);
    return reply.future;
  }

  static Iterable<Map> _apps(Map<String, dynamic> payload) =>
      ((payload['status'] as Map?)?['applications'] as List? ?? const [])
          .whereType<Map>();

  void _adopt(Map app) {
    _sessionId = app['sessionId'] as String?;
    _transportId = app['transportId'] as String?;
    _channel.send(CastNamespace.connection, const {
      'type': 'CONNECT',
    }, destination: _transportId!);
    if (!_started.isCompleted) _started.complete();
  }

  void _receive(CastMessage message) {
    _heard = DateTime.now();
    final payload = message.payload;
    switch (payload['type']) {
      case 'PING':
        _channel.send(CastNamespace.heartbeat, const {
          'type': 'PONG',
        }, destination: message.source);
      case 'CLOSE' when message.source == _transportId:
        _end(CastEnd.stopped);
      case 'CLOSE' when message.source == CastChannel.platform:
        _end(CastEnd.lost);
      case 'RECEIVER_STATUS':
        _receiverStatus(payload);
      case 'MEDIA_STATUS':
        final status = (payload['status'] as List?)?.firstOrNull;
        // An answer to a question from before the last command would undo it.
        final asked = payload['requestId'] as int? ?? 0;
        if (status is Map && (asked == 0 || asked >= _command)) {
          _mediaStatus(status);
        }
      case 'LOAD_FAILED' || 'LOAD_CANCELLED' || 'INVALID_REQUEST':
        // Not for a video replaced since, or another request.
        if (const [0, null].contains(payload['requestId']) ||
            payload['requestId'] == _loading?.$1) {
          _failLoad('${payload['type']} ${payload['reason'] ?? ''}');
        }
      case 'LAUNCH_ERROR':
        if (!_started.isCompleted) {
          _started.completeError(CastException('${payload['reason']}'));
        }
    }
    _replies.remove(payload['requestId'])?.complete(payload);
  }

  void _receiverStatus(Map<String, dynamic> payload) {
    if ((payload['status'] as Map?)?['volume'] case final Map volume) {
      final before = (this.volume, _volumeFixed);
      _volume = (volume['level'] as num?)?.toDouble() ?? _volume;
      _muted = volume['muted'] == true;
      _volumeFixed = volume['controlType'] == 'fixed';
      if (!_done && before != (this.volume, _volumeFixed)) {
        _events.add(const CastVolumeChanged());
      }
    }
    final apps = _apps(payload);
    if (_sessionId == null) {
      // A rejoin picks its own session.
      if (!_launching) return;
      final app = apps.where((a) => a['appId'] == mediaReceiver).firstOrNull;
      if (app != null && app['transportId'] != null) _adopt(app);
    } else if (!apps.any((a) => a['sessionId'] == _sessionId)) {
      _end(CastEnd.stopped);
    }
  }

  void _mediaStatus(Map status) {
    final id = status['mediaSessionId'] as int?;
    final state = status['playerState'];
    final reason = status['idleReason'];
    if (_loading case (_, final loading)) {
      // The video before this one, on its way out.
      if (id == _replaced) return;
      if (state == 'IDLE') {
        if (reason == 'ERROR') _failLoad('the TV cannot play it');
        return;
      }
      _media = id;
      _loading = null;
      loading.complete();
    }
    if (_media == null) return;
    if (id != _media) {
      // Another sender's video.
      if (state != 'IDLE') _end(CastEnd.stopped);
      return;
    }
    if (state != 'IDLE') return _report(status);
    switch (reason) {
      case 'FINISHED':
        _media = null;
        _events.add(const CastFinished());
      case 'ERROR':
        _end(CastEnd.unplayable);
      case 'CANCELLED' || 'INTERRUPTED':
        _end(CastEnd.stopped);
    }
  }

  Duration? _duration;

  void _report(Map status) {
    Duration seconds(num s) => Duration(milliseconds: (s * 1000).round());
    if ((status['media'] as Map?)?['duration'] case final num d when d > 0) {
      _duration = seconds(d);
    }
    if (_done) return;
    if (status['supportedMediaCommands'] case final int commands) {
      // The protocol's bit for SET_PLAYBACK_RATE.
      _takesRate = commands & 8192 != 0;
    }
    _events.add(
      CastProgress(
        CastStatus(
          position: seconds(status['currentTime'] as num? ?? 0),
          duration: _duration,
          playing: status['playerState'] == 'PLAYING',
          buffering: status['playerState'] == 'BUFFERING',
        ),
      ),
    );
  }

  void _failLoad(String why) {
    final loading = _loading;
    if (loading == null) return;
    _loading = null;
    AppLogger.log('[cast] load refused: $why');
    loading.$2.completeError(CastException(why, unplayable: true));
  }

  void _end(CastEnd reason) {
    if (_done) return;
    AppLogger.log('[cast] ${device.name}: ${reason.name}');
    _events.add(CastEnded(reason));
    unawaited(close(stopPlayback: false));
  }

  @override
  String get name => device.name;

  @override
  Stream<CastEvent> get events => _events.stream;

  @override
  Future<void> load(
    CastLoad load, {
    Duration start = Duration.zero,
    bool play = true,
  }) async {
    if (_done) throw const CastException('disconnected');
    final id = ++_request;
    final loaded = Completer<void>();
    _loading?.$2.completeError(const CastException('replaced'));
    _loading = (id, loaded);
    _replaced = _media;
    _media = null;
    _duration = null;
    _channel.send(CastNamespace.media, {
      'type': 'LOAD',
      'requestId': id,
      'autoplay': play,
      'currentTime': start.inMilliseconds / 1000,
      'media': {
        'contentId': load.url,
        'contentUrl': load.url,
        'contentType': load.contentType,
        'streamType': 'BUFFERED',
        'metadata': {
          'metadataType': 0,
          'title': load.title,
          'subtitle': load.subtitle,
        },
        if (load.fragmentedMp4) ...{
          'hlsSegmentFormat': 'fmp4',
          'hlsVideoSegmentFormat': 'fmp4',
        },
        if (load.tracks.isNotEmpty) ...{
          'tracks': [
            for (final (i, track) in load.tracks.indexed)
              {
                'trackId': i + 1,
                'type': 'TEXT',
                'subtype': 'SUBTITLES',
                'trackContentId': track.url,
                'trackContentType': 'text/vtt',
                'name': track.name,
                'language': 'und',
              },
          ],
          // The default is black boxes behind the lines.
          'textTrackStyle': {
            'backgroundColor': '#00000000',
            'foregroundColor': '#FFFFFFFF',
            'edgeType': 'OUTLINE',
            'edgeColor': '#000000FF',
          },
        },
      },
      if (load.tracks.isNotEmpty)
        'activeTrackIds': [if (load.track case final at?) at + 1],
    }, destination: _transportId!);
    await loaded.future.timeout(
      const Duration(seconds: 25),
      onTimeout: () {
        _loading = null;
        throw const CastException('no answer to the load');
      },
    );
  }

  void _sendMedia(String type, Map<String, dynamic> more) {
    final media = _media;
    if (media == null || _transportId == null) return;
    _channel.send(CastNamespace.media, {
      'type': type,
      'requestId': ++_request,
      'mediaSessionId': media,
      ...more,
    }, destination: _transportId!);
  }

  @override
  Future<void> play() async => _steer('PLAY', const {});

  @override
  Future<void> pause() async => _steer('PAUSE', const {});

  @override
  Future<void> seek(Duration to) async =>
      _steer('SEEK', {'currentTime': to.inMilliseconds / 1000});

  void _steer(String type, Map<String, dynamic> more) {
    _command = _request + 1;
    _sendMedia(type, more);
  }

  // The receiver takes from half to twice the usual.
  @override
  Future<void> setRate(double rate) async =>
      _steer('SET_PLAYBACK_RATE', {'playbackRate': rate.clamp(0.5, 2)});

  @override
  Future<void> showTrack(int? index) async => _sendMedia('EDIT_TRACKS_INFO', {
    'activeTrackIds': [if (index != null) index + 1],
  });

  @override
  bool get takesRate => _takesRate;

  @override
  double? get volume => _volumeFixed
      ? null
      : _muted
      ? 0
      : _volume;

  @override
  Future<void> setVolume(double volume) async {
    if (_volumeFixed) return;
    _volume = volume.clamp(0, 1).toDouble();
    Future<void> send(Map<String, dynamic> what) async => _channel.send(
      CastNamespace.receiver,
      {'type': 'SET_VOLUME', 'requestId': ++_request, 'volume': what},
    );
    // Muted by its own remote, a level alone would stay unheard.
    if (_muted) {
      _muted = false;
      await send({'muted': false});
    }
    await send({'level': _volume});
  }

  @override
  Future<void> close({bool stopPlayback = true}) async {
    if (_done) return;
    _done = true;
    _heartbeat?.cancel();
    _poll?.cancel();
    _replies.clear();
    if (_loading case (_, final loading)) {
      _loading = null;
      loading.completeError(const CastException('disconnected'));
    }
    if (stopPlayback && _sessionId != null) {
      try {
        // Answered, it has arrived: closing drops what is still on its way.
        await _ask(CastNamespace.receiver, {
          'type': 'STOP',
          'sessionId': _sessionId,
        }).timeout(const Duration(seconds: 2));
      } on TimeoutException {
        // It no longer listens.
      }
    }
    await _channel.close();
    unawaited(_events.close());
  }
}
