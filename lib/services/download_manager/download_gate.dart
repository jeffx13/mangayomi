import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/utils/connectivity.dart';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';

final _scheduledDownloadIds = <int>{};

/// Waiting or running this session; records left by an earlier one are not.
final scheduledDownloads = ValueNotifier<Set<int>>(const {});

/// While true the gate turns downloads away, and they stay queued.
final downloadsPaused = ValueNotifier<bool>(false);

final _startedDespitePause = <int>{};
final _cancelled = <int>{};

/// Lets download [id] run although the queue is paused, until the queue is
/// resumed or the download ends.
void startDespitePause(int id) => _startedDespitePause.add(id);

/// Whether the pause of the queue stops download [id].
bool isDownloadPausedFor(int? id) =>
    downloadsPaused.value && !_startedDespitePause.contains(id);

/// Ends every [startDespitePause]: the queue as a whole runs again.
void clearStartedDespitePause() => _startedDespitePause.clear();

/// Thrown by [DownloadGate.acquire] while the queue is paused.
class DownloadsPausedException implements Exception {
  const DownloadsPausedException();

  @override
  String toString() => 'Downloads are paused';
}

/// Ends a download that was stopped, whether it waited for a slot or ran.
class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => 'Download cancelled';
}

/// What queued downloads are waiting for.
enum DownloadWait { network, wifi }

/// Set while downloads wait for a network, or for Wi-Fi.
final downloadWait = ValueNotifier<DownloadWait?>(null);

/// What a download must wait for given [connectivity], or null to go ahead.
DownloadWait? downloadWaitFor(
  List<ConnectivityResult> connectivity, {
  required bool onlyOnWifi,
}) {
  if (connectivity.contains(ConnectivityResult.none)) {
    return DownloadWait.network;
  }
  return onlyOnWifi && !isUnmetered(connectivity) ? DownloadWait.wifi : null;
}

bool isDownloadScheduled(int? id) => _scheduledDownloadIds.contains(id);

/// False when [id] is scheduled already.
bool scheduleDownload(int id) {
  final added = _scheduledDownloadIds.add(id);
  if (added) scheduledDownloads.value = Set.unmodifiable(_scheduledDownloadIds);
  return added;
}

void unscheduleDownload(int? id) {
  _startedDespitePause.remove(id);
  _cancelled.remove(id);
  if (_scheduledDownloadIds.remove(id)) {
    scheduledDownloads.value = Set.unmodifiable(_scheduledDownloadIds);
  }
}

/// Jittered so a source is less likely to block the address.
Duration downloadStartDelay(int baseSeconds) {
  if (baseSeconds <= 0) return Duration.zero;
  final base = baseSeconds * 1000;
  final jitter = (base * (0.25 + Random().nextDouble() * 0.75)).round();
  return Duration(milliseconds: base + jitter);
}

/// Back to "not downloaded", with [reason] for the queue.
Future<void> markDownloadFailed(Chapter chapter, {String? reason}) async {
  final record = downloadRepository.getById(chapter.id!);
  if (record == null || (record.isDownload ?? false)) return;
  await downloadRepository.save(
    record
      ..isStartDownload = false
      ..succeeded = 0
      ..failed = 1
      ..error = reason,
  );
}

/// cancelDownloads deletes the record only after finding its files, so either
/// sign counts.
bool isDownloadCancelled(Chapter chapter) =>
    _cancelled.contains(chapter.id) ||
    downloadRepository.getById(chapter.id!) == null;

/// An unknown source gets a key per chapter, so it is never serialized.
String chapterSourceKey(Chapter chapter) {
  if (!chapter.manga.isLoaded) {
    try {
      chapter.manga.loadSync();
    } catch (_) {}
  }
  final m = chapter.manga.value;
  if (m?.source == null) return 'chapter-${chapter.id}';
  return '${m!.source}|${m.lang}|${m.sourceId}';
}

/// A download waiting for a slot in [DownloadGate]. [id] is the download's id
/// (== chapter id), used to honor the manual queue order.
class _GateWaiter {
  _GateWaiter(this.id, this.sourceKey, this.completer);
  final int id;
  final String sourceKey;
  final Completer<void> completer;
}

/// Every download passes here: a limit at once, one per source, spaced starts,
/// in queue order.
class DownloadGate {
  DownloadGate._();
  static final DownloadGate instance = DownloadGate._();

  int _active = 0;
  int _maxConcurrent = 1;
  int _delaySeconds = 0;
  final Set<String> _activeSources = <String>{};
  final List<_GateWaiter> _waiters = <_GateWaiter>[];

  Future<void> acquire({
    required int id,
    required String sourceKey,
    required int maxConcurrent,
    required int delaySeconds,
  }) {
    if (isDownloadPausedFor(id)) {
      return Future.error(const DownloadsPausedException());
    }
    _maxConcurrent = maxConcurrent < 1 ? 1 : maxConcurrent;
    _delaySeconds = delaySeconds;
    final completer = Completer<void>();
    _waiters.add(_GateWaiter(id, sourceKey, completer));
    _dispatch();
    return completer.future;
  }

  void release(String sourceKey) {
    if (_active > 0) _active--;
    _activeSources.remove(sourceKey);
    _dispatch();
  }

  /// Turns away every download still waiting for a slot, as the queue is
  /// paused. They stay queued and start again, in queue order, on resume.
  void pause() {
    final waiting = [..._waiters];
    _waiters.clear();
    for (final waiter in waiting) {
      if (!waiter.completer.isCompleted) {
        waiter.completer.completeError(const DownloadsPausedException());
      }
    }
  }

  /// Drops the download [id] from the waiting list at once, so a cancelled
  /// chapter neither takes a slot nor waits out the start delay.
  void cancel(int id) {
    if (isDownloadScheduled(id)) _cancelled.add(id);
    final cancelled = _waiters.where((w) => w.id == id).toList();
    _waiters.removeWhere((w) => w.id == id);
    for (final waiter in cancelled) {
      waiter.completer.completeError(const DownloadCancelledException());
    }
  }

  /// Read at each dispatch, so dragging a row up applies to what still waits.
  void _reorderWaiters() {
    if (_waiters.length < 2) return;
    final position = DownloadQueueOrder.positions();
    _waiters.sort((a, b) => position(a.id).compareTo(position(b.id)));
  }

  void _dispatch() {
    // Only worth reordering when a slot is actually free to grant; skipping it
    // when full keeps a big "download all" burst from doing O(n^2) sorting.
    if (_active < _maxConcurrent) _reorderWaiters();
    var i = 0;
    while (i < _waiters.length && _active < _maxConcurrent) {
      final waiter = _waiters[i];
      // Source already downloading — leave this one queued, try the next.
      if (_activeSources.contains(waiter.sourceKey)) {
        i++;
        continue;
      }
      _waiters.removeAt(i);
      _active++;
      _activeSources.add(waiter.sourceKey);
      // Reserve the slot now but only release the waiter after the start delay,
      // so launches stay spaced out instead of bursting.
      Future.delayed(downloadStartDelay(_delaySeconds), () {
        if (!waiter.completer.isCompleted) waiter.completer.complete();
      });
    }
  }
}
