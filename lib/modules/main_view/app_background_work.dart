import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/main_view/notification_actions.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/away_pause.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/background_work/continued_work.dart';
import 'package:mangayomi/services/book_voice/listening.dart';
import 'package:mangayomi/services/background_work/download_work.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_limits.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

/// The download queue and what holds it, its notification and iOS's cards, and
/// the rounds that look for new chapters.
class AppBackgroundWork {
  AppBackgroundWork(this._container);

  final ProviderContainer _container;
  bool _closed = false;

  /// Whether a background round queued chapters that no download has begun.
  bool _queuedAway = false;

  /// Whether downloads were paused before iOS suspended the app, to resume
  /// on return.
  bool _downloadsPausedForBackground = false;
  late final _awayPause = AwayPause(
    pause: () {
      // What iOS keeps the app running for goes on.
      if (!ContinuedWork.covers(BackgroundWorkKind.libraryUpdate)) {
        _container.read(libraryUpdateProvider.notifier).hold();
      }
      if (ContinuedWork.covers(BackgroundWorkKind.download)) return;
      if (downloadsPaused.value || scheduledDownloads.value.isEmpty) return;
      pauseDownloads(remember: false);
      _downloadsPausedForBackground = true;
    },
    resume: () {
      if (_downloadsPausedForBackground) {
        _downloadsPausedForBackground = false;
        resumeDownloads(_container);
      }
      _container.read(libraryUpdateProvider.notifier).release();
    },
  );
  StreamSubscription<List<ConnectivityResult>>? _connectivity;

  void start() {
    _initNotification();
    _initNewChapters();
  }

  /// The app left the screen on iOS: what it would fail at once suspended
  /// stops first, still queued.
  void leave() => _awayPause.leave();

  void comeBack() {
    _awayPause.comeBack();
    // A timer set for the hours stands still while the device sleeps.
    if (_queuedAway || downloadHold.value == DownloadHold.hours) {
      _queuedAway = false;
      startDownloads();
    }
  }

  /// Starts what the queue holds, unless paused.
  void startDownloads() {
    if (_closed || downloadsPaused.value) return;
    runDownloads();
  }

  /// Goes through the download queue from the start.
  void runDownloads() {
    _container.invalidate(processDownloadsProvider);
    _container.read(processDownloadsProvider);
  }

  /// The notification shown while the app works in the background, and
  /// what its buttons do.
  void _initNotification() {
    DownloadWork.instance.start();
    downloadsPaused.value =
        settingsRepository.current.downloadQueuePaused ?? false;
    // Downloads waiting for the network or Wi-Fi start as it connects.
    _connectivity = Connectivity().onConnectivityChanged.listen((results) {
      // Retry tracker updates that failed for lack of a network.
      if (!results.contains(ConnectivityResult.none) && !_closed) {
        unawaited(_container.read(trackerSyncProvider.notifier).retryPending());
      }
      final wait = downloadWait.value;
      if (wait == null) return;
      if (downloadWaitFor(results, onlyOnWifi: wait == DownloadWait.wifi) ==
          null) {
        downloadWait.value = null;
        startDownloads();
      }
    }, onError: (Object _) {});
    FlutterForegroundTask.addTaskDataCallback(BackgroundWork.handleAction);
    ContinuedWork.onEnded = (kind, {required byPerson}) {
      // iOS's own doing: the rule for leaving the app takes over.
      if (!byPerson) return _awayPause.recheck();
      // The card's Stop button. Downloads stay queued, so that nothing is lost
      // where iOS rather than the person ended them.
      if (kind == BackgroundWorkKind.libraryUpdate) {
        _container.read(libraryUpdateProvider.notifier).stop();
      } else if (kind == BackgroundWorkKind.listen) {
        BookListening.instance.stop();
      } else {
        pauseDownloads();
      }
    };
    BackgroundWork.onAction = (action) {
      switch (action) {
        case 'stop_library_update':
          _container.read(libraryUpdateProvider.notifier).stop();
        case 'cancel_downloads':
          for (final id in [...scheduledDownloads.value]) {
            chapterRepository.findByIdSync(id)?.cancelDownloads(id);
          }
      }
    };
  }

  /// Runs what the phone asks for while the app is in memory, the rounds and
  /// the notification's buttons, and keeps its background task asked for.
  void _initNewChapters() {
    if (!NewChapterNotifications.isSupported) return;
    // A button may be pressed during a round.
    final stops = <Completer<void>>{};
    Future<T> stoppable<T>(Future<T> Function(Future<void> stop) run) {
      final stop = Completer<void>();
      stops.add(stop);
      return run(stop.future).whenComplete(() => stops.remove(stop));
    }

    NewChapterNotifications.channel.setMethodCallHandler((call) async {
      if (call.method == 'stop') {
        for (final stop in stops) {
          stop.complete();
        }
        stops.clear();
      }
      if (call.method == 'act' && !_closed) {
        await stoppable(
          (stop) =>
              runNotificationAction(_container, call.arguments, stop: stop),
        );
        // Left the screen: stops as when the app was left, to go on later.
        if ((call.arguments as Map)['action'] == 'download') {
          _awayPause.pauseNow();
          _queuedAway = true;
        }
      }
      if (call.method != 'round' || _closed) return;
      final queued = await stoppable(
        (stop) => runRequestedRound(_container, call.arguments, stop: stop),
      );
      if (queued > 0) _queuedAway = true;
    });
    unawaited(
      NewChapterNotifications.schedule(
        settingsRepository.current.notifyNewChapters ?? false,
      ),
    );
  }

  void dispose() {
    _closed = true;
    DownloadWork.instance.dispose();
    _connectivity?.cancel();
    _awayPause.dispose();
    FlutterForegroundTask.removeTaskDataCallback(BackgroundWork.handleAction);
  }
}
