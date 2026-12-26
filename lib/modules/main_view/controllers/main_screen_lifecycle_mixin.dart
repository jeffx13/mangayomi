import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/about/providers/check_for_update.dart';
import 'package:mangayomi/modules/more/about/update_dialog.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/providers/launch_queue.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/platform_utils.dart';

// Reset when the main screen starts: a top-level variable would count from its
// first use instead.
DateTime _updatesCheckedAt = DateTime.now();

/// At most once a day: an app iOS keeps suspended would otherwise check only at
/// launch.
void checkUpdatesAfterAway(WidgetRef ref) {
  final now = DateTime.now();
  if (now.difference(_updatesCheckedAt) < const Duration(hours: 24)) return;
  _updatesCheckedAt = now;
  for (final type in ItemType.values) {
    final provider = fetchItemSourcesListProvider(
      id: null,
      reFresh: false,
      itemType: type,
    );
    ref.invalidate(provider);
    ref.read(provider);
  }
  if (!isTv) ref.invalidate(checkForUpdateProvider);
}

mixin MainScreenLifecycleMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  Timer? _syncTimer;
  VoidCallback? _stopWatchingBackups;

  void initLifecycleServices() {
    _updatesCheckedAt = DateTime.now();
    _initializeTimers();
    if (ref.read(synchingProvider(syncId: 1)).hostEnabled) {
      ref.read(syncHostControllerProvider.notifier).start();
    }
    _initializeProviders();
    discordRpc?.connect(ref);
  }

  void disposeLifecycleServices() {
    _stopWatchingBackups?.call();
    _syncTimer?.cancel();
    discordRpc?.disconnect();
  }

  void _rescheduleSyncTimer() {
    _syncTimer?.cancel();
    _syncTimer = null;

    if (ref.read(restoreSyncGuardProvider)) return;

    final syncPrefs = ref.read(synchingProvider(syncId: 1));
    final freq = syncPrefs.autoSyncFrequency;
    if (syncPrefs.syncOn && freq > 0 && syncPrefs.isConnected) {
      _syncTimer = Timer.periodic(Duration(seconds: freq), _onSyncTimerTick);
    }
  }

  /// Gathering it holds up the screen, so it waits while something is read or
  /// played.
  @visibleForTesting
  void watchBackups() {
    final delegate = ref.read(routerProvider).routerDelegate;
    var reading = false;
    Timer? closed;
    void onRoute() {
      final was = reading;
      reading = _readingScreenOpen;
      // A second later: past the closing page's own saving and its way out.
      if (was && !reading) {
        closed?.cancel();
        closed = Timer(const Duration(seconds: 1), _backUpUnlessReading);
      }
    }

    delegate.addListener(onRoute);
    final away = AppLifecycleListener(
      onHide: () => ref.read(checkAndBackupProvider),
      onShow: _backUpUnlessReading,
    );
    final timer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _backUpUnlessReading(),
    );
    _stopWatchingBackups = () {
      delegate.removeListener(onRoute);
      away.dispose();
      closed?.cancel();
      timer.cancel();
    };
  }

  void _backUpUnlessReading() {
    if (mounted && !_readingScreenOpen) ref.read(checkAndBackupProvider);
  }

  bool get _readingScreenOpen {
    final matches = ref
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration;
    if (matches.isEmpty) return false;
    final last = matches.last;
    final top = last is ImperativeRouteMatch ? last.matches : matches;
    return isReadingScreen(top.uri.path);
  }

  void _initializeTimers() {
    watchBackups();
    _rescheduleSyncTimer();

    // A restore can outlast a sync interval, so the timer pauses instead of
    // being moved.
    ref.listenManual<bool>(restoreSyncGuardProvider, (_, restoring) {
      if (restoring) {
        _syncTimer?.cancel();
        _syncTimer = null;
        return;
      }
      _rescheduleSyncTimer();
    });

    // Listen to changes in sync preferences (frequency, syncOn, login/logout)
    // and immediately reschedule the timer and check if due.
    // Not to the row as a whole: a sync that fails changes it, and would be
    // tried again at once, for as long as the other device is away.
    final connection = synchingProvider(syncId: 1).select(
      (p) => (p.autoSyncFrequency, p.syncOn, p.server, p.hostFingerprint),
    );
    ref.listenManual(connection, (prev, next) {
      _rescheduleSyncTimer();
      if (mounted) {
        unawaited(autoSyncIfDue(ref));
      }
    });
  }

  void _initializeProviders() {
    // Network fetches wait, so they don't compete with the first paint.
    final queue = ref.read(launchQueueProvider);
    Future.delayed(const Duration(seconds: 3), () {
      queue.add('extension lists', () {
        if (!mounted) return;
        for (var type in ItemType.values) {
          ref.read(
            fetchItemSourcesListProvider(
              id: null,
              reFresh: false,
              itemType: type,
            ),
          );
        }
      });
    });
    Future.delayed(const Duration(seconds: 5), () {
      queue.add('backup and update check', () {
        if (!mounted) return;
        // The timer alone never backed up a phone used for minutes at a time.
        _backUpUnlessReading();
        if (isTv) return;
        ref.listenManual<AsyncValue<UpdateInfo?>>(checkForUpdateProvider, (
          _,
          next,
        ) {
          next.whenData((updateInfo) {
            if (updateInfo != null && mounted) _offerUpdate(updateInfo);
          });
        });
      });
    });
  }

  /// Shows the update dialog, held back while a reader or the player is open
  /// until it closes.
  void _offerUpdate(UpdateInfo update) {
    final delegate = ref.read(routerProvider).routerDelegate;
    void attempt() {
      if (!mounted) {
        delegate.removeListener(attempt);
        return;
      }
      if (_readingScreenOpen) return;
      delegate.removeListener(attempt);
      showUpdateDialog(context, update);
    }

    delegate.addListener(attempt);
    attempt();
  }

  void _onSyncTimerTick(Timer timer) {
    if (!mounted) {
      timer.cancel();
      return;
    }
    unawaited(autoSyncIfDue(ref));
  }
}
