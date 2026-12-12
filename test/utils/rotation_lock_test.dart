import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/rotation_lock.dart';

void main() {
  final t0 = DateTime(2026, 12, 11, 12);
  Duration ms(int n) => Duration(milliseconds: n);

  test('a turn iOS makes by itself proves the lock off', () {
    final s = RotationLockState()..seen(false);
    expect(s.screenChanged(true, t0), isTrue);
    expect(s.knownOff, isTrue);
  });

  test('a turn the app forced proves nothing, the next one does', () {
    final s = RotationLockState()
      ..seen(false)
      ..forced(t0);
    expect(s.screenChanged(true, t0.add(ms(400))), isFalse);
    expect(s.knownOff, isFalse);
    expect(s.screenChanged(false, t0.add(ms(700))), isTrue);
    expect(s.knownOff, isTrue);
  });

  test('a turn long after the forced request is iOS its own', () {
    final s = RotationLockState()
      ..seen(true)
      ..forced(t0);
    expect(
      s.screenChanged(false, t0.add(RotationLockState.forcedTurnWindow)),
      isTrue,
    );
  });

  test('going inactive makes the lock unknown again', () {
    final s = RotationLockState()..seen(false);
    s.screenChanged(true, t0);
    s.inactive();
    expect(s.knownOff, isFalse);
  });

  test('no starting point, or no change, proves nothing', () {
    final s = RotationLockState();
    expect(s.screenChanged(true, t0), isFalse);
    expect(s.screenChanged(true, t0.add(ms(100))), isFalse);
    expect(s.knownOff, isFalse);
  });
}
