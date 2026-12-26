import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/keep_awake.dart';

void main() {
  final calls = <bool>[];

  setUp(() {
    calls.clear();
    KeepAwake.apply = (on) async => calls.add(on);
  });
  tearDown(() {
    KeepAwake.release(KeepAwake.reading);
    KeepAwake.release(KeepAwake.downloading);
  });

  test('a reader closing leaves the screen on under a download', () {
    KeepAwake.hold(KeepAwake.downloading);
    KeepAwake.hold(KeepAwake.reading);
    KeepAwake.release(KeepAwake.reading);
    expect(calls.last, isTrue);
    expect(KeepAwake.isHeld, isTrue);
  });

  test('a finished download leaves the screen on under an open reader', () {
    KeepAwake.hold(KeepAwake.reading);
    KeepAwake.hold(KeepAwake.downloading);
    KeepAwake.release(KeepAwake.downloading);
    expect(calls.last, isTrue);
    expect(KeepAwake.isHeld, isTrue);
  });

  test('the last owner letting go switches it off, once', () {
    KeepAwake.hold(KeepAwake.reading);
    KeepAwake.release(KeepAwake.reading);
    KeepAwake.release(KeepAwake.reading);
    expect(calls, [true, false]);
    expect(KeepAwake.isHeld, isFalse);
  });

  // The video player's package may have switched it off meanwhile.
  test('holding again switches it on again', () {
    KeepAwake.hold(KeepAwake.downloading);
    KeepAwake.hold(KeepAwake.downloading);
    expect(calls, [true, true]);
  });

  testWidgets('a served device keeps it on until it stops asking', (
    tester,
  ) async {
    const gap = Duration(minutes: 1);
    KeepAwake.holdFor(KeepAwake.serving, gap);
    await tester.pump(const Duration(seconds: 50));
    KeepAwake.holdFor(KeepAwake.serving, gap);
    await tester.pump(const Duration(seconds: 50));
    expect(KeepAwake.isHeld, isTrue);
    await tester.pump(const Duration(seconds: 11));
    expect(KeepAwake.isHeld, isFalse);
    expect(calls.last, isFalse);
  });
}
