import 'package:flutter/services.dart';

/// How the phone is held, from iOS, so the video player can leave landscape
/// when the phone is turned upright. iOS reports this even while the rotation
/// lock is on, so the player also asks `RotationLock`.
///
/// One listener at a time: a player replacing another on Next takes over
/// before the old one is disposed, so [cancel] only acts for the current
/// owner.
abstract final class PhoneOrientation {
  static const _channel = MethodChannel(
    'com.kodjodevf.mangayomi.device_orientation',
  );
  static Object? _owner;

  /// [onHeld] gets true for a phone held sideways, false for upright: how it
  /// is held now, then each change, and again when the app comes back to the
  /// front. A phone lying flat is not reported.
  static void listen(Object owner, void Function(bool sideways) onHeld) {
    _owner = owner;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'held') onHeld(call.arguments == 'landscape');
    });
    _channel.invokeMethod<void>('start').ignore();
  }

  /// Whether the phone is held sideways at this moment; false too when it
  /// lies flat.
  static Future<bool> get sideways async =>
      await _channel.invokeMethod<String>('held') == 'landscape';

  static void cancel(Object owner) {
    if (_owner != owner) return;
    _owner = null;
    _channel.setMethodCallHandler(null);
    _channel.invokeMethod<void>('stop').ignore();
  }
}
