import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/rotation_lock.dart';

void main() {
  final t0 = DateTime(2026, 12, 11, 12);
  Duration ms(int n) => Duration(milliseconds: n);
  const landscapeOnly = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  test('a turn to landscape that iOS makes by itself proves the lock off', () {
    final s = RotationLockState()
      ..seen(false)
      ..sawOn();
    expect(s.on(t0), isTrue);
    expect(s.screenChanged(true, t0), isTrue);
    expect(s.on(t0), isFalse);
  });

  test('a turn upright proves nothing: the lock makes it too', () {
    final s = RotationLockState()
      ..seen(true)
      ..sawOn();
    expect(s.screenChanged(false, t0), isTrue);
    expect(s.on(t0), isTrue);
  });

  test('a turn the app asked for proves nothing, however late', () {
    final s = RotationLockState()
      ..seen(false)
      ..sawOn()
      ..asked(landscapeOnly, t0);
    expect(s.screenChanged(true, t0.add(const Duration(seconds: 5))), isFalse);
    expect(s.on(t0), isTrue);
  });

  test('nor does one that ends after the screen is free again', () {
    final s = RotationLockState()
      ..seen(false)
      ..sawOn()
      ..asked(landscapeOnly, t0)
      ..asked(const [], t0.add(ms(200)));
    expect(s.screenChanged(true, t0.add(ms(400))), isFalse);
    expect(s.on(t0), isTrue);
    expect(s.screenChanged(false, t0.add(ms(700))), isTrue);
    expect(s.screenChanged(true, t0.add(ms(900))), isTrue);
    expect(s.on(t0), isFalse);
  });

  test('a lock that was on may have been switched off in Control Center', () {
    final s = RotationLockState()
      ..sawOn()
      ..covered(t0);
    expect(s.on(t0), isFalse);
    expect(s.on(t0.add(RotationLockState.coveredWindow)), isTrue);
    s.sawOn();
    expect(s.on(t0), isTrue);
  });

  test('no starting point, or no change, proves nothing', () {
    final s = RotationLockState()..sawOn();
    expect(s.screenChanged(true, t0), isFalse);
    expect(s.screenChanged(true, t0.add(ms(100))), isFalse);
    expect(s.on(t0), isTrue);
  });
}
