import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mangayomi/modules/cast/cast_platform.dart';
import 'package:mangayomi/modules/cast/casting.dart';

/// The AirPlay device picked only takes sound, such as a speaker.
class CastNoScreen extends CastException {
  const CastNoScreen() : super('no picture over AirPlay');
}

/// An AirPlay TV, or for sound a speaker, played to by an AVPlayer of the
/// app's, whose picture iOS sends to the device the sound goes to.
class AirPlayTarget implements CastTarget {
  AirPlayTarget(this.name) {
    _calls = CastPlatform.calls.listen(_receive);
  }

  @override
  final String name;

  /// How long a device that plays has to show it has a screen.
  static const _screenWait = Duration(seconds: 10);

  final _events = StreamController<CastEvent>();
  late final StreamSubscription<MethodCall> _calls;
  Completer<void>? _loading;
  Timer? _noScreen;
  bool _play = true;
  bool _sound = false;
  bool _done = false;

  void _receive(MethodCall call) {
    if (_done) return;
    switch (call.method) {
      case 'playback':
        final state = call.arguments as Map;
        final ready = state['ready'] == true;
        if (_loading case final loading?) {
          // Sound needs no screen, and paused iOS says nothing yet of one.
          if (ready && (_sound || state['external'] == true || !_play)) {
            _noScreen?.cancel();
            _loading = null;
            loading.complete();
          } else {
            if (ready) {
              _noScreen ??= Timer(_screenWait, () {
                _loading = null;
                loading.completeError(const CastNoScreen());
              });
            }
            return;
          }
        }
        Duration seconds(num s) => Duration(milliseconds: (s * 1000).round());
        _events.add(
          CastProgress(
            CastStatus(
              position: seconds(state['position'] as num),
              duration: state['duration'] == null
                  ? null
                  : seconds(state['duration'] as num),
              playing: state['playing'] == true,
              buffering: state['buffering'] == true,
            ),
          ),
        );
      case 'ended':
        _events.add(const CastFinished());
      case 'failed':
        if (_loading case final loading?) {
          _noScreen?.cancel();
          _loading = null;
          loading.completeError(
            CastException('${call.arguments}', unplayable: true),
          );
        } else {
          _end(CastEnd.unplayable);
        }
    }
  }

  void _end(CastEnd reason) {
    if (_done) return;
    _events.add(CastEnded(reason));
    unawaited(close());
  }

  @override
  Stream<CastEvent> get events => _events.stream;

  @override
  Future<void> load(
    CastLoad load, {
    Duration start = Duration.zero,
    bool play = true,
  }) async {
    if (_done) throw const CastException('disconnected');
    _noScreen?.cancel();
    _noScreen = null;
    _play = play;
    _sound = load.sound;
    final loading = _loading = Completer();
    await CastPlatform.invoke('load', {
      'url': load.url,
      'position': start.inMilliseconds / 1000,
      'play': play,
      'subtitle': load.track,
    });
    await loading.future.timeout(
      const Duration(seconds: 25),
      onTimeout: () {
        _loading = null;
        throw const CastException('no answer to the load');
      },
    );
  }

  @override
  Future<void> play() => CastPlatform.invoke('play');

  @override
  Future<void> pause() => CastPlatform.invoke('pause');

  @override
  Future<void> seek(Duration to) =>
      CastPlatform.invoke('seek', to.inMilliseconds / 1000);

  @override
  Future<void> setRate(double rate) => CastPlatform.invoke('rate', rate);

  @override
  bool get takesRate => true;

  // The device's buttons set the TV's volume.
  @override
  double? get volume => null;

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> showTrack(int? index) => CastPlatform.invoke('track', index);

  @override
  Future<void> close({bool stopPlayback = true}) async {
    if (_done) return;
    _done = true;
    _noScreen?.cancel();
    if (_loading case final loading?) {
      _loading = null;
      loading.completeError(const CastException('disconnected'));
    }
    unawaited(_calls.cancel());
    await CastPlatform.invoke('unload');
    unawaited(_events.close());
  }
}
