import 'dart:async';

import 'package:flutter/foundation.dart';

/// A part of what plays whose end a sleep timer can wait for.
enum SleepEnd { chapter, file }

/// What a sleep timer is set to: a time of playing, or an [end].
@immutable
class Sleep {
  const Sleep.after(Duration this.length, {Duration? left})
    : end = null,
      left = left ?? length;

  /// The part lasts [length] and is over in [left], where that is known.
  const Sleep.at(SleepEnd this.end, {this.length, this.left});

  final SleepEnd? end;
  final Duration? length;
  final Duration? left;

  /// How much of it is still to come, from 1 to 0.
  double get share => switch ((length, left)) {
    (final length?, final left?) when length > Duration.zero =>
      (left.inMilliseconds / length.inMilliseconds).clamp(0, 1),
    _ => 1,
  };

  /// The minutes still to come, the one running out counted whole.
  int? get minutes => switch (left) {
    final left? =>
      (left.inMilliseconds / Duration.millisecondsPerMinute).ceil(),
    null => null,
  };
}

/// Says when what plays is to stop: after a time, which passes only while it
/// plays, or at the end of a part of it.
class SleepTimer extends ValueNotifier<Sleep?> {
  SleepTimer() : super(null);

  DateTime Function() clock = DateTime.now;

  /// What plays: whether it does now, and what stops it.
  ({Object owner, bool Function() plays, VoidCallback asleep})? _player;

  Timer? _ticks;
  int _ticked = 0;

  /// What ran out, and when.
  ({DateTime at, Sleep sleep})? _slept;

  DateTime? _stopsAt;

  /// [Sleep.minutes], told only as they change.
  late final ValueNotifier<int?> minutes = ValueNotifier(value?.minutes);

  void attach(
    Object owner, {
    required bool Function() plays,
    required VoidCallback asleep,
  }) {
    _player = (owner: owner, plays: plays, asleep: asleep);
    _keepCounting();
  }

  /// Does nothing once another player is attached.
  void detach(Object owner) {
    if (_player?.owner != owner) return;
    _player = null;
    _keepCounting();
  }

  void set(Sleep? sleep) {
    _slept = null;
    value = sleep;
  }

  @override
  set value(Sleep? sleep) {
    super.value = sleep;
    minutes.value = sleep == null ? null : sleep.minutes ?? 0;
    _keepCounting();
  }

  bool get atAnEnd => value?.end != null;

  /// How far off the end waited for is now.
  void follow({Duration? length, Duration? left}) {
    final end = value?.end;
    if (end == null || left?.inSeconds == value?.left?.inSeconds) return;
    value = Sleep.at(end, length: length, left: left);
  }

  /// When it is over if everything plays on from now; null where that is not
  /// known.
  DateTime? get stopsAt {
    final left = value?.left;
    if (left == null) return _stopsAt = null;
    final at = clock().add(left);
    final said = _stopsAt;
    // A second counted a little late is no new time.
    if (said != null &&
        at.difference(said).abs() < const Duration(seconds: 2)) {
      return said;
    }
    return _stopsAt = at;
  }

  void fallAsleep() {
    final sleep = value;
    if (sleep == null) return;
    value = null;
    _slept = (at: clock(), sleep: sleep);
    _player?.asleep();
  }

  /// What ran out no more than five minutes ago, to be set once more: whoever
  /// plays on so soon is not asleep yet. Answers once.
  Sleep? again() {
    final slept = _slept;
    _slept = null;
    if (slept == null ||
        clock().difference(slept.at) > const Duration(minutes: 5)) {
      return null;
    }
    final Sleep(:end, :length) = slept.sleep;
    return end == null ? Sleep.after(length!) : Sleep.at(end);
  }

  void _keepCounting() {
    final counts = _player != null && value != null && !atAnEnd;
    if (counts == (_ticks != null)) return;
    _ticks?.cancel();
    _ticked = 0;
    _ticks = !counts
        ? null
        : Timer.periodic(const Duration(seconds: 1), (ticks) {
            // More than one where the app was too busy for them.
            final passed = ticks.tick - _ticked;
            _ticked = ticks.tick;
            if (_player!.plays()) _count(Duration(seconds: passed));
          });
  }

  void _count(Duration played) {
    final Sleep(:length, :left) = value!;
    final rest = left! - played;
    if (rest <= Duration.zero) return fallAsleep();
    value = Sleep.after(length!, left: rest);
  }

  @override
  void dispose() {
    _ticks?.cancel();
    minutes.dispose();
    super.dispose();
  }
}
