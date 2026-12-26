import 'dart:async';

import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/now_playing.dart';

/// The spoken-audio session the reading claims from other apps.
class SpeechAudio {
  SpeechAudio(this._quiet);

  /// Asked before a paused reading gives the audio back: false keeps it.
  final Future<bool> Function() _quiet;

  /// How long a pause keeps other apps quiet. The lock screen's play button
  /// still resumes after it.
  static const _hold = Duration(seconds: 30);

  bool _ours = false; // the session is known to be ours
  Timer? _release;

  Future<void> claim() async {
    keep();
    if (_ours) return;
    _ours = true;
    await NowPlaying.spokenAudio(true);
  }

  Future<void> release() async {
    _ours = false;
    await NowPlaying.spokenAudio(false);
  }

  /// Calls off a release on its way.
  void keep() => _release?.cancel();

  /// The session may have been taken: the next [claim] asks for it again.
  void doubt() => _ours = false;

  /// Gives the audio back to other apps once a pause has lasted.
  void releaseLater([Duration after = _hold]) {
    keep();
    _release = Timer(after, () async {
      if (await _quiet()) await release();
    });
  }
}

/// iOS background time, held while the voice is not heard yet.
class SpeechGrace {
  Future<String?>? _task;

  void hold() => _task ??= beginIosBackgroundTask('read aloud');

  void letGo() {
    final task = _task;
    _task = null;
    if (task != null) unawaited(task.then(endIosBackgroundTask));
  }
}
