import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/utils/seek_clamp.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  const duration = Duration(minutes: 24);

  test('going back from the first seconds stays at the start', () {
    expect(
      clampedSeekTarget(
        const Duration(seconds: 4),
        const Duration(seconds: -10),
        duration,
      ),
      Duration.zero,
    );
  });

  test('going forward past the end stops at the end', () {
    expect(
      clampedSeekTarget(
        duration - const Duration(seconds: 3),
        const Duration(seconds: 85),
        duration,
      ),
      duration,
    );
  });

  test('an unknown duration leaves the end open', () {
    expect(
      clampedSeekTarget(
        const Duration(seconds: 50),
        const Duration(seconds: 85),
        Duration.zero,
      ),
      const Duration(seconds: 135),
    );
  });

  test('quick taps add up while mpv still says the old place', () async {
    final player = _Player()..at(100);
    unawaited(player.seekClamped(const Duration(seconds: 10)));
    player.at(100.2);
    unawaited(player.seekClamped(const Duration(seconds: 10)));
    unawaited(player.seekClamped(const Duration(seconds: -10)));
    expect(player.sought, [110, 120, 110]);

    // There, what plays is counted from again.
    player.at(110.1);
    await pumpEventQueue();
    player.at(112);
    unawaited(player.seekClamped(const Duration(seconds: 10)));
    expect(player.sought.last, 122);
    await player.said.close();
  });
}

class _Player extends Fake implements Player {
  final said = StreamController<Duration>.broadcast(sync: true);
  final sought = <double>[];

  void at(double seconds) {
    final position = Duration(milliseconds: (seconds * 1000).round());
    state = state.copyWith(position: position);
    said.add(position);
  }

  @override
  PlayerState state = const PlayerState(duration: Duration(minutes: 24));

  @override
  late final PlayerStream stream = _Stream(said.stream);

  @override
  Future<void> seek(Duration duration) async =>
      sought.add(duration.inMilliseconds / 1000);
}

class _Stream extends Fake implements PlayerStream {
  _Stream(this.position);

  @override
  final Stream<Duration> position;
}
