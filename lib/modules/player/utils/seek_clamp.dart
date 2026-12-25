import 'package:media_kit/media_kit.dart';

/// [from] moved by [delta], kept within the file; a negative target would
/// count from the end in mpv. An unknown [duration] leaves the end open.
Duration clampedSeekTarget(Duration from, Duration delta, Duration duration) {
  final target = from + delta;
  if (target < Duration.zero) return Duration.zero;
  if (duration > Duration.zero && target > duration) return duration;
  return target;
}

/// Where a player is on its way to: until mpv has got there it goes on saying
/// the old place, which the next of several quick taps may not count from.
final _underway = Expando<Duration>();

extension SeekClamped on Player {
  Future<void> seekClamped(Duration delta) {
    final place = state.position;
    final going = _underway[this];
    final target = clampedSeekTarget(going ?? place, delta, state.duration);
    if (going == null) {
      stream.position
          .firstWhere(
            (at) => (at - place).abs() > const Duration(seconds: 1),
            orElse: () => place,
          )
          .whenComplete(() => _underway[this] = null);
    }
    _underway[this] = target;
    return seek(target);
  }
}
