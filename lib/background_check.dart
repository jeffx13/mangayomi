import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/main_view/notification_actions.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// Looks for new chapters, or does what a button of their notification asks, in
/// an engine of its own, which the phone started with no window for it: opens
/// the database and closes it again before the engine is let go. No web view
/// resolver runs here, so a source behind a challenge gives nothing until the
/// app is open.
@pragma('vm:entry-point')
Future<void> backgroundCheck() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const channel = NewChapterNotifications.channel;
  final stop = Completer<void>();
  channel.setMethodCallHandler((call) async {
    if (call.method == 'stop' && !stop.isCompleted) stop.complete();
  });
  var success = false;
  try {
    final request = await channel.invokeMethod<Object?>('request');
    await RustLib.init();
    await initializeDateFormatting();
    // Fails before the first unlock after a restart, when the files are still
    // closed to the app.
    isar = await StorageProvider().initDB(null);
    // No screen here has to stay smooth; a second one costs memory.
    sourceWorkers.size = 1;
    final container = ProviderContainer(retry: (_, _) => null);
    try {
      await AppLogger.init();
      if (request is Map && request['action'] != null) {
        // A queue the person paused stays paused.
        downloadsPaused.value =
            settingsRepository.current.downloadQueuePaused ?? false;
        await runNotificationAction(container, request, stop: stop.future);
        // What did not finish stays queued for the app.
        if (request['action'] == 'download') {
          pauseDownloads(remember: false);
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      } else {
        await runRequestedRound(container, request, stop: stop.future);
      }
      success = true;
    } finally {
      container.dispose();
      await sourceWorkers.stop();
      await AppLogger.dispose();
      // Behind whatever is still being written.
      await dbWriteQueue.run(() => isar.close());
    }
  } catch (error, stack) {
    AppLogger.log(
      'Background check failed: $error\n$stack',
      logLevel: LogLevel.error,
    );
  } finally {
    await channel.invokeMethod<void>('done', success);
  }
}
