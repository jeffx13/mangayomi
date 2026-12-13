import 'package:flutter/services.dart';
import 'package:mangayomi/utils/rotation_lock.dart';

/// The phone's physical orientation, from iOS, so the video player can
/// leave landscape when the phone is turned upright. iOS reports rotations
/// even while the rotation lock is on, so the player combines them with
/// what it knows about the lock ([RotationLock]).
///
/// One listener at a time: a player replacing another on Next takes over
/// before the old one is disposed, so [cancel] only acts for the current
/// owner.
abstract final class PhoneOrientation {
  static const _channel = MethodChannel(
    'com.kodjodevf.mangayomi.device_orientation',
  );
  static Object? _owner;

  /// [onTurn] gets true when the phone turns sideways, false when upright.
  static void listen(Object owner, void Function(bool sideways) onTurn) {
    _owner = owner;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') onTurn(call.arguments == 'landscape');
    });
    _channel.invokeMethod<void>('start').ignore();
  }

  static void cancel(Object owner) {
    if (_owner != owner) return;
    _owner = null;
    _channel.setMethodCallHandler(null);
    _channel.invokeMethod<void>('stop').ignore();
  }
}
