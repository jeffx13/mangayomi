import 'dart:math' as math;

/// The speeds a finger held on the video slides through.
const heldSpeeds = <double>[0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 2.5, 3.0];

const heldSpeedStepExtent = 36.0;

/// Past this mpv plays without sound.
const _fastestHeard = 8.0;

/// What a held finger plays at while [speed] is set.
double heldPlaybackSpeed(double speed) => math.min(speed * 2, _fastestHeard);

/// What [held] becomes once the finger has slid [verticalDelta], up being
/// faster.
double slidPlaybackSpeed(double held, double verticalDelta) {
  final steps = (-verticalDelta / heldSpeedStepExtent).round();
  final ahead = steps > 0
      ? heldSpeeds.where((speed) => speed > held).toList()
      : heldSpeeds.reversed.where((speed) => speed < held).toList();
  if (steps == 0 || ahead.isEmpty) return held;
  return ahead[math.min(steps.abs(), ahead.length) - 1];
}

/// The speeds every list of them offers.
const playbackSpeeds = <double>[0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

/// What a list offers while [current] plays: one set by the slider has a row
/// of its own.
List<double> speedChoices(double current) =>
    [...playbackSpeeds, if (!playbackSpeeds.contains(current)) current]..sort();
