import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/stream_throttle.dart';

void main() {
  // testWidgets runs on a fake clock: pump moves it, with no real waits.
  testWidgets('the first event passes at once, a burst ends on its latest', (
    tester,
  ) async {
    final source = StreamController<int>();
    final seen = <int>[];
    // Closing the source ends it. Awaiting a cancel would hang here: it
    // completes outside the fake clock's zone.
    throttleLatest(
      source.stream,
      const Duration(milliseconds: 500),
    ).listen(seen.add);
    source.add(1);
    await tester.pump();
    expect(seen, [1]);
    source
      ..add(2)
      ..add(3)
      ..add(4);
    await tester.pump(const Duration(milliseconds: 499));
    expect(seen, [1]);
    await tester.pump(const Duration(milliseconds: 1));
    expect(seen, [1, 4]);
    // Quiet for a window: the next event passes at once again.
    await tester.pump(const Duration(seconds: 1));
    source.add(5);
    await tester.pump();
    expect(seen, [1, 4, 5]);
    source.add(6);
    await source.close();
    await tester.pump();
    expect(seen, [1, 4, 5, 6]);
  });
}
