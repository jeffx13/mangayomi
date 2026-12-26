import 'package:flutter/services.dart';

/// How the phone is held, told by iOS even with the rotation lock on.
/// One listener at a time: [cancel] only acts for the current owner.
abstract final class PhoneOrientation {
  static const _channel = MethodChannel(
    'com.kodjodevf.mangayomi.device_orientation',
  );
  static Object? _owner;

  /// The landscape side the phone was last held to, as the screen is to stand
  /// for it; null until it has been held sideways.
  static DeviceOrientation? side;

  static bool _sideways(Object? held) {
    final now = switch (held) {
      'landscapeLeft' => DeviceOrientation.landscapeLeft,
      'landscapeRight' => DeviceOrientation.landscapeRight,
      _ => null,
    };
    side = now ?? side;
    return now != null;
  }

  /// True for sideways, on each change and on coming back; not told while the
  /// phone lies flat.
  static void listen(Object owner, void Function(bool sideways) onHeld) {
    _owner = owner;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'held') onHeld(_sideways(call.arguments));
    });
    _channel.invokeMethod<void>('start').ignore();
  }

  /// Whether the phone is held sideways at this moment; false too when it
  /// lies flat.
  static Future<bool> get sideways async =>
      _sideways(await _channel.invokeMethod<String>('held'));

  static void cancel(Object owner) {
    if (_owner != owner) return;
    _owner = null;
    _channel.setMethodCallHandler(null);
    _channel.invokeMethod<void>('stop').ignore();
  }
}
