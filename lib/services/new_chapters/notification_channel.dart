import 'package:flutter/services.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// NewChapters.swift and NewChapters.kt; does nothing where there is neither.
abstract final class NewChapterNotifications {
  static const channel = MethodChannel('com.kodjodevf.mangayomi.notifications');

  static bool get isSupported => isMobile && !isTv;

  static Future<T?> _call<T>(String method, [Object? arguments]) async {
    if (!isSupported) return null;
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } catch (_) {
      return null;
    }
  }

  /// So the app opens the database only once no background engine has it.
  static Future<void> idle() => _call('idle');

  /// Asks for permission if it was never asked; false when refused.
  static Future<bool> authorize() async =>
      await _call<bool>('authorize') ?? false;

  /// `notifications`, `refresh` (Background App Refresh, restricted battery) or
  /// null.
  static Future<String?> blocked() => _call<String>('blocked');

  /// [channel] names the kind in Android's settings; iOS takes over [image].
  static Future<void> post({
    required String channel,
    required String title,
    required String body,
    required String link,
    required int badge,
    String? image,
  }) => _call('post', {
    'channel': channel,
    'title': title,
    'body': body,
    'link': link,
    'badge': badge,
    'image': image,
  });

  /// Android has none: its launchers count the notifications.
  static Future<void> setBadge(int count) => _call('badge', count);

  static Future<void> withdraw() => _call('withdraw');

  static Future<void> schedule(bool on) => _call('schedule', on);

  static Future<void> openSettings() => _call('openSettings');
}
