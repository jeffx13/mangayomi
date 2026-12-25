import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/providers/sync_progress_provider.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync/host_backups.dart';
import 'package:mangayomi/services/sync/sync_change_collector.dart';
import 'package:mangayomi/services/sync/sync_entity_applier.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/services/sync_host/sync_host_providers.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi/utils/localized_message.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
part 'sync_server.g.dart';

@riverpod
class SyncServer extends _$SyncServer {
  final _entityApplier = const SyncEntityApplier();

  /// Where this sync's requests go; set when it starts.
  late SyncTransport _transport;

  /// Whether [syncIfIdle] asked for another sync while this one ran, to run
  /// once it ends.
  bool _again = false;

  /// Whether the user was told that the other end refuses this device: until
  /// they act every quiet sync ends the same way.
  bool _toldRefused = false;

  /// The backup on its way to the host after a sync, which holds nothing up.
  Future<void>? _copying;

  /// [syncIfIdle] after its lock check, which a run requested during another
  /// has already passed.
  Future<void> _syncUnlessBusy() async {
    final syncPrefs = ref.read(synchingProvider(syncId: syncId));
    if (!syncPrefs.syncOn) return;
    if (!syncPrefs.isConnected) return;
    if (ref.read(restoreSyncGuardProvider)) return;
    if (ref.read(syncProgressProvider(syncId: syncId)).active) {
      _again = true;
      return;
    }
    await startSync(null, true);
  }

  @override
  void build({required int syncId}) {
    ref.keepAlive();
  }

  Future<bool> startSync(
    AppLocalizations? l10n,
    bool silent, {
    bool upload = false,
    bool download = false,
    bool bypassRestoreGuard = false,
  }) async {
    if (!ref.mounted) return false;
    // Else a timer or a tap could race a restore and pull the old state back.
    if (!bypassRestoreGuard && ref.read(restoreSyncGuardProvider)) {
      if (!silent && l10n != null) {
        botToast(l10n.sync_restore_in_progress, second: 3);
      }
      return false;
    }
    if (!silent && l10n != null) {
      botToast(l10n.sync_starting, second: 500);
    }
    final progress = ref.read(syncProgressProvider(syncId: syncId).notifier);
    progress.begin();
    // On iOS this also requests time to finish a sync started as the app went
    // to the background, or one already running then.
    BackgroundWork.begin(BackgroundWorkKind.sync);
    // Watched, so the phone is left lying: it stays on until the end.
    final awake = Object();
    if (!silent) KeepAwake.hold(awake);
    var failed = false;
    try {
      _transport = await _openTransport();
      if (!ref.mounted) return false;
      // Rows made since the sweep at launch may lack a client id.
      await backfillMissingClientIds();
      if (!ref.mounted) return false;

      _unsent = const [];
      final ok = upload
          ? await _forceUpload()
          : download
          ? await _syncLoop(since: 0)
          : await _incrementalSync();

      if (!ok) {
        if (!silent && l10n != null) {
          botToast(l10n.sync_failed, second: 5);
        }
        return false;
      }
      if (_transport case final PeerSyncTransport host when ref.mounted) {
        _copying ??= copyBackupToHost(
          ref,
          host.postSync,
          syncId: syncId,
        ).whenComplete(() => _copying = null);
      }
      if (ref.mounted) {
        ref.invalidate(synchingProvider(syncId: syncId));
      }
      if (_unsent.isNotEmpty) {
        // The rest synced; these never will until they change. Kept where
        // they can be found even after a sync no one watched.
        final unsent = _unsent.join(', ');
        final error = 'Rows too long to sync were left out: $unsent';
        if (silent || l10n == null) {
          recordError(error, source: 'sync', level: LogLevel.warning);
        } else {
          toastError(
            error,
            source: 'sync',
            message: l10n.sync_rows_not_sent(unsent),
          );
          return true;
        }
      }
      if (!silent && l10n != null) {
        botToast(l10n.sync_finished, second: 2);
      }
      return true;
    } catch (error, stack) {
      failed = true;
      final refusesUs =
          error is _SyncRefusedOf &&
          const {401, 403}.contains(error.refused.status);
      if (silent) {
        recordError(error, stack: stack, source: 'sync');
        if (refusesUs &&
            !_toldRefused &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed) {
          _toldRefused = true;
          botToast(
            localizedMessage((l10n) => l10n.sync_pair_again),
            second: 6,
            tone: ShioriToastTone.error,
          );
        }
      } else {
        toastError(
          error,
          stack: stack,
          source: 'sync',
          // Why, in words: a raw code says nothing to a person.
          message: l10n == null
              ? null
              : error is _SyncRefusedOf && error.refused.invalidRequest
              ? l10n.sync_refused(error.what)
              // A host that refuses this device forgot it.
              : refusesUs
              ? l10n.sync_pair_again
              : error is SyncHostUnreachable
              ? l10n.device_sync_unreachable
              : null,
        );
      }
      return false;
    } finally {
      KeepAwake.release(awake);
      progress.finish();
      // iOS's time off screen covers the backup too.
      final copying = _copying;
      if (copying == null) {
        BackgroundWork.end(BackgroundWorkKind.sync);
      } else {
        unawaited(
          copying.whenComplete(() {
            // A sync begun since then ends that time itself.
            if (!ref.mounted ||
                !ref.read(syncProgressProvider(syncId: syncId)).active) {
              BackgroundWork.end(BackgroundWorkKind.sync);
            }
          }),
        );
      }
      if (_again) {
        _again = false;
        unawaited(_syncUnlessBusy());
      }
      // Last: whoever closes the app during this write must find the sync over.
      if (failed && ref.mounted) {
        await ref.read(synchingProvider(syncId: syncId).notifier).setFailing();
      }
    }
  }

  Future<bool> _incrementalSync() {
    final prefs = ref.read(synchingProvider(syncId: syncId));
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    return _syncLoop(
      since: prefs.since ?? 0,
      changed: ChangedRows.collect(prefs),
      startedAt: startedAt,
    );
  }

  /// [keepsRows] deletes nothing here, as a pull from 0 would bring every
  /// deletion there ever was, and a dropped page would lose rows.
  Future<bool> _syncLoop({
    required int since,
    ChangedRows? changed,
    int? startedAt,
    bool keepsRows = false,
  }) async {
    // A new device takes the settings the others were set up with, though its
    // own, the defaults, are newer.
    final isNew = mangaRepository.countFavorites() == 0;
    final chunks = [...?changed?.chunked(maxRowsPerEntity)];
    final removals = changed?.removals;
    var toldRemovals = removals == null;
    final progress = ref.read(syncProgressProvider(syncId: syncId).notifier);
    progress.addTotal(chunks.length);

    Map<String, String?>? cursors;
    String? sessionToken;
    var chunkIndex = 0;
    final waiting = <String, List<Map<String, dynamic>>>{};
    // Older hosts leave saved words out of their response.
    var tookWords = false;

    while (true) {
      if (!ref.mounted) return false;
      final hasChunk = chunkIndex < chunks.length;
      final body = <String, dynamic>{
        'since': since,
        'sessionToken': ?sessionToken,
        'cursors': ?cursors,
        if (hasChunk) ...chunks[chunkIndex],
      };
      if (hasChunk) chunkIndex += 1;

      final Map<String, dynamic> response;
      try {
        response = await _transport.postSync(body);
      } on SyncRefused catch (refused, stack) {
        // Told with the row it names: only this request holds it.
        Error.throwWithStackTrace(_SyncRefusedOf(refused, body), stack);
      }
      if (hasChunk) progress.addDone(1);
      tookWords |= response.containsKey('words');
      _trackDownloadProgress(progress, response);

      if (keepsRows || since == 0) response.remove('tombstones');
      final settingsChanged = await _entityApplier.apply(
        response,
        waiting: waiting,
        takeSettings: isNew,
        takeIds: changed == null,
        removals: removals,
      );
      if (settingsChanged && ref.mounted) {
        invalidateSettingsDerivedProviders(ref);
      }
      sessionToken = response['sessionToken'] as String?;
      cursors = (response['cursors'] as Map?)?.cast<String, String?>();
      final hasMore = response['hasMore'] == true;

      if (chunkIndex >= chunks.length && !hasMore) {
        if (!toldRemovals) {
          toldRemovals = true;
          final told = removals!.requests(maxRowsPerEntity);
          if (told.isNotEmpty) {
            chunks.addAll(told);
            progress.addTotal(told.length);
            continue;
          }
        }
        final unapplied = waiting.values
            .expand((rows) => rows)
            .where((row) => !(removals?.holdsTitleOf(row) ?? false))
            .length;
        if (unapplied > 0) {
          recordError(
            '$unapplied pulled rows belong to titles this device does not have',
            source: 'sync',
            level: LogLevel.warning,
          );
        }
        final syncedAt = response['syncedAt'] as int?;
        if (syncedAt != null) {
          // One write for both: see Synching.setSynced.
          await ref
              .read(synchingProvider(syncId: syncId).notifier)
              .setSynced(
                since: syncedAt,
                lastSync: DateTime.now().millisecondsSinceEpoch,
                uploadedFrom: startedAt,
                wordsSince: startedAt != null && tookWords ? startedAt : null,
              );
          await removals?.clear();
        }
        _unsent = changed?.unsent ?? const [];
        if (removals?.anyCameBack ?? false) return _syncLoop(since: 0);
        return true;
      }
    }
  }

  void _trackDownloadProgress(
    SyncProgress progress,
    Map<String, dynamic> response,
  ) {
    final totalCounts = response['totalCounts'] as Map?;
    if (totalCounts != null) {
      final sum = totalCounts.values.fold<int>(0, (a, b) => a + (b as int));
      progress.addTotal(sum);
    }
    const pagedKeys = [
      'categories',
      'manga',
      'chapters',
      'tracks',
      'histories',
      'updates',
    ];
    final pageRows = pagedKeys.fold<int>(
      0,
      (a, key) => a + ((response[key] as List?)?.length ?? 0),
    );
    progress.addDone(pageRows);
  }

  // "Upload only" deletes nothing at the host: an empty or faulty install would
  // wipe the other devices' data.

  Future<bool> _forceUpload() {
    final prefs = ref.read(synchingProvider(syncId: syncId));
    final now = DateTime.now().millisecondsSinceEpoch;
    return _syncLoop(
      since: prefs.since ?? 0,
      changed: ChangedRows.collectAll(forcedUpdatedAt: now),
      startedAt: now,
      keepsRows: true,
    );
  }

  /// What the last sync left out of its upload: see [ChangedRows.unsent].
  List<UnsentSyncRow> _unsent = const [];

  Future<SyncTransport> _openTransport() async {
    final prefs = ref.read(synchingProvider(syncId: syncId));
    if (prefs.server == SyncPreference.thisDeviceHost) {
      return LocalSyncTransport(await ref.read(syncHostEngineProvider.future));
    }
    if (prefs.hostFingerprint != null && prefs.peerAddresses.isNotEmpty) {
      return hostTransport(
        prefs,
        timeoutSeconds: 120,
        onReached: (address) {
          if (!ref.mounted) return;
          ref
              .read(synchingProvider(syncId: syncId).notifier)
              .rememberHostAddress(address);
        },
      );
    }
    throw StateError('This device syncs with no host');
  }
}

/// Triggers auto sync if autoSyncFrequency > 0 and enough time has elapsed
/// since lastSync, on the terms of [syncIfIdle].
Future<void> autoSyncIfDue(dynamic ref, {int syncId = 1}) async {
  final syncPrefs = ref.read(synchingProvider(syncId: syncId));
  final autoSyncFrequency = syncPrefs.autoSyncFrequency;
  if (autoSyncFrequency <= 0) return;

  final now = DateTime.now().millisecondsSinceEpoch;
  final lastSync = syncPrefs.lastSync ?? 0;
  final elapsedMs = now - lastSync;
  if (elapsedMs < autoSyncFrequency * 1000) return;

  await syncIfIdle(ref, syncId: syncId);
}

/// main.dart calls this before the app locks. While a sync runs it runs once
/// more after: that run may have read its rows too early, or been suspended.
Future<void> syncIfIdle(dynamic ref, {int syncId = 1}) async {
  if (!ref.read(appUnlockedStateProvider)) return;
  final SyncServer server = ref.read(
    syncServerProvider(syncId: syncId).notifier,
  );
  await server._syncUnlessBusy();
}

/// A refusal told with the row of the request it names.
class _SyncRefusedOf implements Exception {
  _SyncRefusedOf(this.refused, Map<String, dynamic> body)
    : what = refused.describe(body);

  final SyncRefused refused;

  /// The row and field refused, such as `"Title" (link)`.
  final String what;

  @override
  String toString() => '$refused: $what';
}
