import 'package:media_kit/media_kit.dart';

/// [from] moved by [delta], kept within the file; a negative target would
/// count from the end in mpv. An unknown [duration] leaves the end open.
Duration clampedSeekTarget(Duration from, Duration delta, Duration duration) {
  final target = from + delta;
  if (target < Duration.zero) return Duration.zero;
  if (duration > Duration.zero && target > duration) return duration;
  return target;
}

extension SeekClamped on Player {
  Future<void> seekClamped(Duration delta) =>
      seek(clampedSeekTarget(state.position, delta, state.duration));
}
