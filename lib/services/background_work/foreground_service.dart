import 'dart:async';
import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';

const _channelId = 'tabiyomi_background_work';
const _serviceId = 1207;

/// Keeps Android from killing the process; the work runs where it ran before.
/// Start, update and stop queue, so none reads a state about to change.
abstract final class ForegroundService {
  static bool get isSupported => Platform.isAndroid;

  static Future<void> _last = Future.value();
  static bool _initialized = false;
  static bool _running = false;

  static void _enqueue(Future<void> Function() action) {
    _last = _last.then((_) => action()).catchError((Object e, StackTrace s) {
      recordError(e, stack: s, source: 'foreground_service');
    });
  }

  /// Call while on screen: Android 12 refuses a start from the background.
  static void start({
    required String channelName,
    required String title,
    required String text,
    required List<NotificationButton> buttons,
    required Function callback,
  }) {
    if (!isSupported) return;
    _enqueue(() async {
      if (_running) return;
      await _askNotificationPermission();
      _init(channelName);
      final result = await FlutterForegroundTask.startService(
        serviceId: _serviceId,
        serviceTypes: const [ForegroundServiceTypes.dataSync],
        notificationTitle: title,
        notificationText: text,
        notificationButtons: buttons,
        callback: callback,
      );
      if (result is ServiceRequestFailure) {
        AppLogger.log(
          'Foreground service not started: ${result.error}',
          logLevel: LogLevel.warning,
        );
        return;
      }
      _running = true;
    });
  }

  static void update({
    required String title,
    required String text,
    required List<NotificationButton> buttons,
  }) {
    if (!isSupported) return;
    _enqueue(() async {
      if (!_running) return;
      final result = await FlutterForegroundTask.updateService(
        notificationTitle: title,
        notificationText: text,
        notificationButtons: buttons,
      );
      // Android stops a data sync service that ran too long.
      if (result is ServiceRequestFailure) _running = false;
    });
  }

  static void stop() {
    if (!isSupported) return;
    _enqueue(() async {
      if (!_running) return;
      _running = false;
      await FlutterForegroundTask.stopService();
    });
  }

  static void _init(String channelName) {
    if (_initialized) return;
    _initialized = true;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: _channelId,
        channelName: channelName,
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  /// Android 13 needs it to show the notification; the service runs without.
  static Future<void> _askNotificationPermission() async {
    try {
      if (await FlutterForegroundTask.checkNotificationPermission() ==
          NotificationPermission.denied) {
        await FlutterForegroundTask.requestNotificationPermission();
      }
    } catch (e, s) {
      recordError(
        e,
        stack: s,
        source: 'foreground_service',
        level: LogLevel.warning,
      );
    }
  }
}
