import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// What only iOS's own code can do (ios/Runner/Cast.swift): the Bonjour
/// search, AirPlay, and keeping the app running while a Chromecast plays.
abstract final class CastPlatform {
  static const channel = MethodChannel('com.kodjodevf.mangayomi.cast');
  static const routePicker = 'com.kodjodevf.mangayomi.route_picker';

  /// Forces [supported] in tests, which run on the desktop.
  @visibleForTesting
  static bool? debugSupported;

  static bool get supported => debugSupported ?? isIOS;

  // Lives as long as the app.
  // ignore: close_sinks
  static StreamController<MethodCall>? _calls;

  /// What the native side reports.
  static Stream<MethodCall> get calls {
    final existing = _calls;
    if (existing != null) return existing.stream;
    // ignore: close_sinks
    final calls = _calls = StreamController.broadcast();
    channel.setMethodCallHandler((call) async => calls.add(call));
    return calls.stream;
  }

  static Future<void> invoke(String method, [Object? arguments]) async {
    if (!supported) return;
    try {
      await channel.invokeMethod<void>(method, arguments);
    } on PlatformException {
      // The player carries on without it.
    } on MissingPluginException {
      // An older build.
    }
  }

  /// A report of [method] for as long as it is listened to, with the native
  /// side told to make them by [watch].
  static Stream<Object?> _watch(String watch, String method) {
    late final StreamController<Object?> out;
    StreamSubscription<MethodCall>? sub;
    out = StreamController(
      onListen: () {
        sub = calls
            .where((c) => c.method == method)
            .listen((c) => out.add(c.arguments));
        unawaited(invoke(watch, true));
      },
      onCancel: () {
        unawaited(sub?.cancel());
        unawaited(invoke(watch, false));
        unawaited(out.close());
      },
    );
    return out.stream;
  }

  static Stream<List<CastDevice>> browse() => _watch('browse', 'devices').map(
    (found) => [
      for (final device in (found as List).cast<Map>())
        CastDevice(
          id: device['id'] as String,
          name: device['name'] as String,
          host: device['host'] as String,
          port: device['port'] as int,
          model: device['model'] as String?,
        ),
    ],
  );

  /// The name of the AirPlay device the sound goes to, or null.
  static Stream<String?> routes() =>
      _watch('watchRoute', 'route').map((name) => name as String?);
}
