import 'package:flutter/foundation.dart';

/// When the player stops by itself: at the end of the episode
/// ([endOfEpisode]), after so many more minutes of playing, or never, when
/// null. Kept outside the page, which each episode has its own of, until the
/// viewer leaves the player.
final playerSleep = PlayerSleep();

class PlayerSleep extends ValueNotifier<int?> {
  PlayerSleep() : super(null);

  static const endOfEpisode = 0;

  Duration _left = Duration.zero;

  /// Sets it to [minutes], [endOfEpisode] or null.
  void set(int? minutes) {
    _left = Duration(minutes: minutes ?? 0);
    value = minutes;
  }

  /// Counts [played]; true when the time is up, which also ends it.
  bool count(Duration played) {
    if ((value ?? endOfEpisode) == endOfEpisode) return false;
    _left -= played;
    final up = _left <= Duration.zero;
    value = up ? null : (_left.inSeconds / 60).ceil();
    return up;
  }
}
