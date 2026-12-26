import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The volume buttons as page turns. iOS cannot take them: the volume is
/// watched, held at half meanwhile and given back on disable.
class VolumeKeys {
  VolumeKeys._();

  static const _channel = MethodChannel('com.kodjodevf.mangayomi.volume_keys');

  static void Function(bool up)? _onPress;

  /// Whether a voice or a book is heard beside the reader, which then leaves
  /// the buttons to it, for its volume.
  static final heard = ValueNotifier(false);
  static final _sounding = <Object>{};

  static void sounds(Object who, {required bool on}) {
    on ? _sounding.add(who) : _sounding.remove(who);
    heard.value = _sounding.isNotEmpty;
  }

  /// Forces [isSupported] in tests, which run on the desktop.
  @visibleForTesting
  static bool? debugSupported;

  /// Whether the platform can do it at all.
  static bool get isSupported =>
      debugSupported ?? (Platform.isAndroid || Platform.isIOS);

  /// Starts passing the volume buttons to [onPress], with `true` for volume
  /// up; replaces any listener before it.
  static Future<void> enable(void Function(bool up) onPress) async {
    if (!isSupported) return;
    _onPress = onPress;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'press') _onPress?.call(call.arguments == 'up');
    });
    try {
      await _channel.invokeMethod('enable');
    } on MissingPluginException {
      _onPress = null;
    } on PlatformException {
      _onPress = null;
    }
  }

  // iOS shows no volume while the view an app sets it through is in the window.
  static Future<void> showVolume() async {
    if (!isIOS) return;
    try {
      await _channel.invokeMethod('showVolume');
    } on MissingPluginException {
      // An older build.
    }
  }

  /// Gives the volume buttons back to the system.
  static Future<void> disable() async {
    if (!isSupported || _onPress == null) return;
    _onPress = null;
    try {
      await _channel.invokeMethod('disable');
    } on MissingPluginException {
      // Nothing was taken.
    } on PlatformException {
      // Nothing was taken.
    }
  }
}
