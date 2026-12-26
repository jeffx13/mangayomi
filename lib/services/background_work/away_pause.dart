import 'dart:async';

import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/now_playing.dart';

/// iOS suspends the app about 30 seconds after it leaves the screen, or after
/// what it plays meanwhile stops.
class AwayPause {
  AwayPause({required this.pause, required this.resume});

  final void Function() pause;
  final void Function() resume;
  Timer? _timer;
  bool _away = false;
  bool _paused = false;

  void leave() {
    if (_away) return;
    _away = true;
    NowPlaying.playing.addListener(_check);
    _check();
  }

  /// Starts the count again, when what kept some work going has ended.
  void recheck() {
    if (_away) _check();
  }

  /// Without waiting out the count, where the phone's time is about to end.
  void pauseNow() {
    if (!_away || NowPlaying.playing.value) return;
    _timer?.cancel();
    _paused = true;
    pause();
  }

  void comeBack() {
    NowPlaying.playing.removeListener(_check);
    _away = false;
    _timer?.cancel();
    _goOn();
  }

  void dispose() {
    NowPlaying.playing.removeListener(_check);
    _timer?.cancel();
  }

  void _check() {
    _timer?.cancel();
    if (NowPlaying.playing.value) return _goOn();
    BackgroundWork.renewIosTask();
    _timer = Timer(const Duration(seconds: 20), () {
      _paused = true;
      pause();
    });
  }

  void _goOn() {
    if (!_paused) return;
    _paused = false;
    resume();
  }
}
