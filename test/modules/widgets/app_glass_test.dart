import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/app_glass.dart';

void main() {
  const budget = Duration(milliseconds: 11);
  Iterable<Duration> frames(int count, int ms) =>
      Iterable.generate(count, (_) => Duration(milliseconds: ms));

  test('a device that keeps up keeps its glass', () {
    final pace = GlassPace();
    expect(pace.add(frames(10, 40), budget: budget), isFalse);
    expect(pace.add(frames(300, 5), budget: budget), isFalse);
  });

  test('one that is late in every other frame loses it, once that is sure', () {
    final pace = GlassPace();
    expect(pace.add(frames(100, 20), budget: budget), isFalse);
    expect(
      pace.add([...frames(70, 20), ...frames(70, 5)], budget: budget),
      isTrue,
    );
  });
}
