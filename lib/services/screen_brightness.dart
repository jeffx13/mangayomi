import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Android dims the app's window only; iOS sets the screen's, and [reset] puts
/// back the one before.
class ScreenBrightness {
  ScreenBrightness._();

  static const _channel = MethodChannel(
    'com.kodjodevf.mangayomi.screen_brightness',
  );

  /// Forces [isSupported] in tests, which run on the desktop.
  @visibleForTesting
  static bool? debugSupported;

  static bool get isSupported =>
      debugSupported ?? (Platform.isAndroid || Platform.isIOS) && !isTv;

  /// Sets the brightness, from 0 to 1.
  static Future<void> set(double value) =>
      _call('set', value.clamp(0.01, 1.0).toDouble());

  /// The brightness now, from 0 to 1: the one set here, else the system's;
  /// null where it cannot be read.
  static Future<double?> current() async {
    if (!isSupported) return null;
    try {
      final value = await _channel.invokeMethod<double>('get');
      return value?.clamp(0.0, 1.0).toDouble();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Whether iOS's Reduce Transparency is on.
  static Future<bool> reducesTransparency() async {
    if (!Platform.isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>('reducesTransparency') ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Gives the brightness back to the system.
  static Future<void> reset() => _call('reset');

  static Future<void> _call(String method, [Object? argument]) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod(method, argument);
    } on MissingPluginException {
      // An older build: the screen keeps its own brightness.
    } on PlatformException {
      // Nothing changed.
    }
  }
}
