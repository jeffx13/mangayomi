import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/utils/temporary_playback_speed.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/speed_text.dart';

void main() {
  test('a held finger doubles the speed set, as far as there is sound', () {
    expect(heldPlaybackSpeed(1), 2);
    expect(heldPlaybackSpeed(1.5), 3);
    expect(heldPlaybackSpeed(6), 8);
  });

  test('slid up it goes faster, slid down slower, a step at a time', () {
    double slid(double held, double steps) =>
        slidPlaybackSpeed(held, -steps * heldSpeedStepExtent);
    expect(slid(2, 0), 2);
    expect(slid(2, 1), 2.5);
    expect(slid(2, -2), 1);
    // From between two of them to the next, not past it.
    expect(slid(2.6, 1), 3);
    expect(slid(2.6, -1), 2.5);
    expect((slid(2, 30), slid(2, -30)), (3, 0.25));
    expect(slid(4, 1), 4, reason: 'faster already than any of them');
  });

  test('the speed is said without needless zeros', () {
    expect(speedText(2), '2×');
    expect(speedText(0.75), '0.75×');
    expect(speedText(1.3500000001), '1.35×');
  });

  test('the slider goes by its steps, from one of them to the next', () {
    const scale = (step: 0.1, slowest: 0.5, fastest: 3.0);
    expect(scale.nearest(1.34999), closeTo(1.3, 1e-9));
    expect(scale.nearest(9), 3);
    expect(scale.next(1.2, faster: true), closeTo(1.3, 1e-9));
    // One set before in other steps.
    expect(scale.next(1.25, faster: true), closeTo(1.3, 1e-9));
    expect(scale.next(1.25, faster: false), closeTo(1.2, 1e-9));
    expect(scale.next(3, faster: true), 3);
    expect(scale.next(0.5, faster: false), 0.5);
  });
}
