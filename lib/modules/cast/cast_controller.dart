import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/cast/airplay.dart';
import 'package:mangayomi/modules/cast/cast_media.dart';
import 'package:mangayomi/modules/cast/cast_platform.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/cast/chromecast.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/error_toast.dart';

enum CastPhase { off, connecting, casting, reconnecting }

enum CastProblemKind {
  blocked,
  unreachable,
  unplayable,
  lost,
  stopped,
  soundOnly,
  noNetwork,
}

/// Why casting did not start, or ended by itself.
class CastProblem {
  const CastProblem(this.kind, this.device, [this.blocker]);
  final CastProblemKind kind;
  final String device;
  final (CastBlocker, String)? blocker;
}

/// What the player gives the casting, and is told by it.
abstract interface class CastHost {
  /// The video in the player, once the player knows what is in it.
  Future<CastSource> castSource();
  Duration get castFrom;
  bool get castWasPlaying;
  double get castSpeed;
  Future<void> castPauseHere();

  /// The TV's video is here now.
  void castAt(CastStatus status);
  void castFinished();

  /// The one of [CastSource.subtitles] picked for the TV, or none.
  void castSubtitlePicked(int? index);

  /// The TV no longer plays; go on here at [at].
  void castReturned(Duration at, {required bool play});
  void castProblem(CastProblem problem);
}

typedef ChromecastConnect = Future<ChromecastTarget> Function(
  CastDevice device, {
  String? rejoin,
});

/// The casting of one player: the TV, what it was given, and where it is.
class CastController extends ChangeNotifier implements RemotePlayback {
  CastController(
    this.host, {
    this.connect = _connect,
    this.airPlayAddress = wifiAddress,
    this.reconnectWaits = const [
      Duration.zero,
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
    ],
  });

  static Future<ChromecastTarget> _connect(
    CastDevice device, {
    String? rejoin,
  }) => ChromecastTarget.connect(device, rejoin: rejoin);

  final CastHost host;
  final ChromecastConnect connect;
  final Future<InternetAddress?> Function() airPlayAddress;
  final List<Duration> reconnectWaits;

  CastPhase _phase = CastPhase.off;
  CastKind? _kind;
  String _name = '';

  /// Counts the casts and, within one, the videos loaded: what an await
  /// comes back to may be gone.
  int _cast = 0;
  int _video = 0;
  CastDevice? _device;
  CastTarget? _target;
  StreamSubscription<CastEvent>? _events;
  CastServing? _serving;
  CastSource? _source;
  CastStatus _status = const CastStatus();
  DateTime _statusAt = DateTime.now();
  bool _loading = false;

  /// Another video is opening in the player, and brings itself by [reload].
  bool _changing = false;
  DateTime? _finishedAt;
  int? _track;
  double _rate = 1;
  bool _awake = false;
  bool _volumeKeys = false;
  Timer? _tick;
  Completer<void>? _wake;
  StreamSubscription<String?>? _routes;
  String? _route;
  bool _routeKnown = false;
  bool _disposed = false;

  CastPhase get phase => _phase;
  bool get active => _phase != CastPhase.off;
  CastKind? get kind => _kind;
  String get device => _name;

  /// Whether another video is on its way to the TV.
  bool get loading => _loading;
  bool get buffering => _status.buffering;
  CastSource? get source => _source;

  /// The subtitle the TV shows, among [CastSource.subtitles].
  int? get track => _track;
  double? get volume => _target?.volume;
  bool get takesRate => _target?.takesRate ?? false;

  /// The subtitles the TV can be asked to show.
  List<(String, String)> get subtitles => switch ((_source, _kind)) {
    (final source?, final kind?) => castSubtitles(source, kind),
    _ => const [],
  };

  /// The AirPlay device the sound goes to, once [watchRoutes] has asked.
  String? get route => _route;

  @override
  bool get playing => _status.playing && _finishedAt == null && !_loading;

  @override
  double get rate => _rate;

  @override
  Duration get position {
    if (!playing || _status.buffering) return _status.position;
    // Counted on between reports, but not through a connection gone quiet.
    final since = min(
      DateTime.now().difference(_statusAt).inMilliseconds,
      4000,
    );
    final now = _status.position + Duration(milliseconds: since) * _rate;
    final total = duration;
    return total != null && now > total ? total : now;
  }

  @override
  Duration? get duration => _status.duration ?? _source?.duration;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> start(CastDevice device) => _begin(
    CastKind.chromecast,
    device.name,
    () => connect(device),
    device: device,
  );

  Future<void> startAirPlay(String name) =>
      _begin(CastKind.airPlay, name, () async => AirPlayTarget(name));

  Future<void> _begin(
    CastKind kind,
    String name,
    Future<CastTarget> Function() open, {
    CastDevice? device,
  }) async {
    // From one TV to another, or from here.
    final moving = active;
    final play = moving ? playing : host.castWasPlaying;
    final at = moving ? position : host.castFrom;
    if (moving) unawaited(_teardown());
    final cast = ++_cast;
    final video = _video;
    _kind = kind;
    _name = name;
    _device = device;
    _phase = CastPhase.connecting;
    _status = CastStatus(position: at);
    notifyListeners();

    final source = await host.castSource();
    if (cast != _cast) return;
    if (castBlocker(source, kind) case final blocker?) {
      unawaited(_teardown());
      if (moving) host.castReturned(at, play: play);
      host.castProblem(CastProblem(CastProblemKind.blocked, name, blocker));
      return;
    }
    await host.castPauseHere();
    if (video == _video) {
      _source = source;
      _track = source.subtitle;
    }
    _keepAwake();

    final CastTarget target;
    try {
      target = await open();
    } on CastException {
      if (cast == _cast) _fail(CastProblemKind.unreachable, at, play: play);
      return;
    }
    if (cast != _cast) return unawaited(target.close());
    _attach(target);
    // Android's foreground service; on iOS the silent sound does this.
    if (!CastPlatform.supported) BackgroundWork.begin(BackgroundWorkKind.cast);
    if (VolumeKeys.isSupported && target.volume != null) {
      _volumeKeys = true;
      unawaited(
        VolumeKeys.enable((up) {
          if (volume case final now?) setVolume(now + (up ? 0.05 : -0.05));
        }),
      );
    }
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    if (!_changing) await _load(_status.position, play: true);
  }

  void _attach(CastTarget target) {
    _target = target;
    _events = target.events.listen(_onEvent);
  }

  /// Another video, or another quality of this one, opened in the player.
  Future<void> reload(Duration at) async {
    if (!active) return;
    changing();
    final cast = _cast;
    final video = _video;
    final source = await host.castSource();
    if (cast != _cast || video != _video) return;
    if (castBlocker(source, _kind!) case final blocker?) {
      final name = _name;
      unawaited(_teardown());
      host.castReturned(at, play: true);
      host.castProblem(CastProblem(CastProblemKind.blocked, name, blocker));
      return;
    }
    _source = source;
    _track = source.subtitle;
    _status = CastStatus(position: at, duration: source.duration);
    _changing = false;
    // Still on the way to the TV, it is loaded on arrival.
    if (_target != null) await _load(at, play: true);
  }

  /// The video gone on to did not come: the TV is still about the one it has.
  void unchanged() {
    if (!active || !_changing) return;
    // Asked before the TV had anything: it is given what the player has.
    if (_phase == CastPhase.connecting) {
      unawaited(reload(_status.position));
      return;
    }
    _loading = _changing = false;
    _keepAwake();
    notifyListeners();
  }

  /// Whether the TV's place and length are still the last video's.
  bool get between => _changing;

  /// The player goes on to another video: what the TV reports from now on is
  /// not about it, until [reload]. [to] is the place in another video that is
  /// already the player's, whose length is not known yet.
  void changing({Duration? to}) {
    if (!active) return;
    _video++;
    _loading = _changing = true;
    if (to != null) {
      _status = CastStatus(position: to, duration: Duration.zero);
    }
    _keepAwake();
    notifyListeners();
  }

  Future<void> _load(Duration at, {required bool play}) async {
    final cast = _cast;
    final video = ++_video;
    bool stale() => cast != _cast || video != _video;
    final target = _target!;
    final source = _source!;
    _loading = true;
    _finishedAt = null;
    _status = CastStatus(position: at, duration: source.duration);
    _keepAwake();
    notifyListeners();
    try {
      final address = target is ChromecastTarget
          ? target.localAddress
          : await airPlayAddress();
      if (stale()) return;
      if (address == null) {
        return _fail(CastProblemKind.noNetwork, at, play: play);
      }
      await (_serving ??= CastServing(
        address,
      )).offer(target, source, _kind!, at, play: play, stale: stale);
      if (stale()) return;
      final speed = host.castSpeed;
      // A receiver starts at the usual one.
      if (speed != 1) await target.setRate(speed);
      if (stale()) return;
      _rate = target is ChromecastTarget ? speed.clamp(0.5, 2) : speed;
      // One picked on the TV's remote, loaded again as after its end.
      if (_track != source.subtitle) await target.showTrack(_track);
      if (stale()) return;
      _loading = false;
      _phase = CastPhase.casting;
      _status = CastStatus(
        position: at,
        duration: _status.duration,
        playing: play,
      );
      _statusAt = DateTime.now();
      notifyListeners();
    } on CastNoScreen {
      if (!stale()) _fail(CastProblemKind.soundOnly, at, play: play);
    } on CastException catch (e) {
      if (!stale()) {
        _fail(
          e.unplayable
              ? CastProblemKind.unplayable
              : CastProblemKind.unreachable,
          at,
          play: play,
        );
      }
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'cast');
      if (!stale()) _fail(CastProblemKind.unplayable, at, play: play);
    }
  }

  void _onEvent(CastEvent event) {
    switch (event) {
      case CastProgress(:final status):
        if (_loading) return;
        if (status.playing) _finishedAt = null;
        if (_finishedAt != null) return;
        _status = CastStatus(
          position: status.position,
          duration: status.duration ?? _status.duration,
          playing: status.playing,
          buffering: status.buffering,
        );
        _statusAt = DateTime.now();
        _keepAwake();
        host.castAt(_status);
        notifyListeners();
      case CastFinished():
        if (_loading || _finishedAt != null) return;
        final end = duration ?? position;
        _status = CastStatus(position: end, duration: end);
        _finishedAt = DateTime.now();
        _keepAwake();
        notifyListeners();
        host.castFinished();
      case CastVolumeChanged():
        notifyListeners();
      case CastEnded(:final reason):
        if (reason == CastEnd.lost && _device != null) {
          unawaited(_reconnect());
        } else {
          _over(switch (reason) {
            CastEnd.stopped => CastProblemKind.stopped,
            CastEnd.lost => CastProblemKind.lost,
            CastEnd.unplayable => CastProblemKind.unplayable,
          });
        }
    }
  }

  /// Tries to get back to a Chromecast that stopped answering. The TV goes on
  /// by itself meanwhile, unless it was loading through this device.
  Future<void> _reconnect() async {
    final cast = _cast;
    final target = _target;
    final session = target is ChromecastTarget ? target.sessionId : null;
    if (session == null) return _over(CastProblemKind.lost);
    final at = position;
    // A load under way ended with the connection.
    if (!_changing) _video++;
    unawaited(_events?.cancel());
    _target = null;
    _phase = CastPhase.reconnecting;
    _status = CastStatus(position: at, duration: duration);
    _keepAwake();
    notifyListeners();
    for (final wait in reconnectWaits) {
      await _pause(wait);
      if (cast != _cast) return;
      try {
        ChromecastTarget joined;
        var ended = false;
        try {
          joined = await connect(_device!, rejoin: session);
        } on CastSessionGone {
          // Gone at the end of the video: it played out while we were away.
          if (!_nearEnd(at)) return _over(CastProblemKind.stopped);
          joined = await connect(_device!);
          ended = true;
        }
        if (cast != _cast) return unawaited(joined.close());
        _attach(joined);
        _phase = CastPhase.casting;
        notifyListeners();
        if (_changing) return;
        if (_loading) {
          await _load(_status.position, play: true);
        } else if (ended || !joined.hasMedia) {
          if (!_nearEnd(at)) return _over(CastProblemKind.stopped);
          _onEvent(const CastFinished());
        }
        return;
      } on CastException {
        // Still away.
      }
    }
    if (cast == _cast) _over(CastProblemKind.lost);
  }

  bool _nearEnd(Duration at) {
    final total = duration;
    return total != null && at >= total - const Duration(seconds: 15);
  }

  Future<void> _pause(Duration wait) {
    final done = _wake = Completer<void>();
    final timer = Timer(wait, () {
      if (!done.isCompleted) done.complete();
    });
    return done.future.whenComplete(timer.cancel);
  }

  /// The app is in front again: no use waiting to reconnect.
  void resumed() {
    final wake = _wake;
    if (wake != null && !wake.isCompleted) wake.complete();
  }

  /// The casting ended by itself: the player has its place again, paused.
  void _over(CastProblemKind problem) {
    final at = position;
    final name = _name;
    unawaited(_teardown(stopPlayback: false));
    host.castReturned(at, play: false);
    host.castProblem(CastProblem(problem, name));
  }

  void _fail(CastProblemKind problem, Duration at, {required bool play}) {
    final name = _name;
    unawaited(_teardown());
    host.castReturned(at, play: play);
    host.castProblem(CastProblem(problem, name));
  }

  /// Ends the casting and goes on here.
  Future<void> stop({bool resume = true}) async {
    if (!active) return;
    final at = position;
    final play =
        resume && _phase != CastPhase.reconnecting && (playing || _loading);
    final closing = _teardown();
    host.castReturned(at, play: play);
    await closing;
  }

  /// Lets everything go at once; the TV and the proxy are closed after.
  Future<void> _teardown({bool stopPlayback = true}) {
    _cast++;
    _phase = CastPhase.off;
    _loading = _changing = false;
    _finishedAt = null;
    _tick?.cancel();
    _tick = null;
    resumed();
    unawaited(_events?.cancel());
    _events = null;
    final target = _target;
    final serving = _serving;
    _target = null;
    _serving = null;
    _source = null;
    _device = null;
    _keepAwake();
    if (_volumeKeys) {
      _volumeKeys = false;
      unawaited(VolumeKeys.disable());
    }
    BackgroundWork.end(BackgroundWorkKind.cast);
    notifyListeners();
    return () async {
      // The TV first, so that it stops asking the proxy.
      await target?.close(stopPlayback: stopPlayback);
      await serving?.close();
    }();
  }

  /// Whether the app has to stay running: a Chromecast needs it for as long
  /// as it plays or is about to; AirPlay's own player keeps it so.
  void _keepAwake() {
    final justFinished =
        _finishedAt != null &&
        DateTime.now().difference(_finishedAt!) < const Duration(minutes: 1);
    final awake =
        active &&
        _kind == CastKind.chromecast &&
        (_phase != CastPhase.casting ||
            _loading ||
            _status.playing ||
            _status.buffering ||
            justFinished);
    if (awake == _awake) return;
    _awake = awake;
    unawaited(CastPlatform.invoke('silence', awake));
  }

  void _onTick() {
    if (_phase != CastPhase.casting) return;
    _keepAwake();
    if (!playing) return;
    host.castAt(
      CastStatus(position: position, duration: duration, playing: true),
    );
    notifyListeners();
  }

  /// Casts to the AirPlay device the viewer picks from now on.
  void watchRoutes() {
    if (_routes != null || !CastPlatform.supported) return;
    _routes = CastPlatform.routes().listen(_onRoute);
  }

  void _onRoute(String? name) {
    final picked = _routeKnown && name != null && name != _route;
    _routeKnown = true;
    _route = name;
    if (active && _kind == CastKind.airPlay) {
      if (name == null) return _over(CastProblemKind.stopped);
      _name = name;
    } else if (picked) {
      unawaited(startAirPlay(name));
    }
    notifyListeners();
  }

  @override
  void play() {
    if (_phase != CastPhase.casting || _loading) return;
    if (_finishedAt != null) return unawaited(_load(Duration.zero, play: true));
    unawaited(_target?.play());
    _set(position, playing: true);
  }

  @override
  void pause() {
    if (_phase != CastPhase.casting || _loading) return;
    unawaited(_target?.pause());
    _set(position, playing: false);
  }

  @override
  void toggle() => playing ? pause() : play();

  @override
  void seek(Duration to) {
    if (_phase != CastPhase.casting || _loading) return;
    final total = duration;
    final at = to < Duration.zero
        ? Duration.zero
        : total != null && to > total
        ? total
        : to;
    if (_finishedAt != null) return unawaited(_load(at, play: true));
    unawaited(_target?.seek(at));
    _set(at, playing: _status.playing);
  }

  @override
  void skip(Duration by) => seek(position + by);

  /// Shows what was asked for at once; the TV's next report corrects it.
  void _set(Duration at, {required bool playing}) {
    _status = CastStatus(position: at, duration: duration, playing: playing);
    _statusAt = DateTime.now();
    _keepAwake();
    host.castAt(_status);
    notifyListeners();
  }

  void setVolume(double volume) {
    unawaited(_target?.setVolume(volume.clamp(0, 1).toDouble()));
    notifyListeners();
  }

  /// Plays faster or slower on the TV from now on.
  @override
  void setSpeed(double speed) {
    final target = _target;
    if (target == null || _phase != CastPhase.casting || _loading) return;
    // Counted up to now at the speed until now.
    final at = position;
    unawaited(target.setRate(speed));
    _rate = target is ChromecastTarget ? speed.clamp(0.5, 2) : speed;
    _set(at, playing: _status.playing);
  }

  void showTrack(int? index) {
    _track = index;
    unawaited(_target?.showTrack(index));
    host.castSubtitlePicked(index);
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_teardown());
    unawaited(_routes?.cancel());
    _disposed = true;
    super.dispose();
  }
}
