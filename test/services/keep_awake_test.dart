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

  test('holding again switches it on again', () {
    KeepAwake.hold(KeepAwake.downloading);
    KeepAwake.hold(KeepAwake.downloading);
    expect(calls, [true, true]);
  });
}
