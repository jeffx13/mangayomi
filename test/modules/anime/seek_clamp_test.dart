import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/anime/utils/seek_clamp.dart';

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
}
