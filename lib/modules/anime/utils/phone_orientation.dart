import 'package:flutter/services.dart';
import 'package:mangayomi/utils/rotation_lock.dart';

/// Which way the phone itself is held, from iOS, for the video player to
/// come out of landscape when it is turned upright. iOS reports turns even
/// while its rotation lock is on, so the player weighs them against what it
/// knows of the lock ([RotationLock]).
///
/// One listener at a time: a player replacing another on Next takes over
/// before the old one is disposed, so [cancel] acts only for the current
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
