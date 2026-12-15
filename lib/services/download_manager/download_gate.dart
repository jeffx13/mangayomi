// Download scheduling, concurrency, and queue-record lifecycle - the part
// of the old downloadChapter god-function that has nothing to do with
// Riverpod, HTTP, or the filesystem. Split out so it can be reasoned about
// (and tested) as a standalone concurrency primitive.
import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/utils/connectivity.dart';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';

final _scheduledDownloadIds = <int>{};

/// The downloads scheduled in this session, waiting in the gate or running;
/// notifies as they come and go. Records left queued by an earlier session
/// are not in it until they are started again.
final scheduledDownloads = ValueNotifier<Set<int>>(const {});

/// Whether the download queue is paused. While it is, the gate turns every
/// download away with [DownloadsPausedException], and downloads stopped by the
/// pause stay queued instead of failing, to start again from the top of the
/// queue on resume.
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

/// Whether downloads are waiting for the connection: set when a download finds
/// the device offline, or off Wi-Fi with Downloads only on Wi-Fi on, and
/// cleared when the connection returns and the queue restarts.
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

/// Claims [id] for scheduling. Returns false if it was already scheduled,
/// so the caller can no-op instead of starting a second concurrent attempt
/// for the same chapter.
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

/// Delay before releasing the next queued download from the gate. With rate
/// limiting off ([baseSeconds] 0) there is no artificial delay — the gate's
/// concurrency limit and per-source serialization already prevent hammering, so
/// downloads should start as soon as a slot is free. Otherwise it is the chosen
/// base plus 25% to 100% random jitter, spacing requests out and varying them so
/// a source is less likely to IP-block or wear a plugin out. See #621.
Duration downloadStartDelay(int baseSeconds) {
  if (baseSeconds <= 0) return Duration.zero;
  final base = baseSeconds * 1000;
  final jitter = (base * (0.25 + Random().nextDouble() * 0.75)).round();
  return Duration(milliseconds: base + jitter);
}

/// Reset a failed/aborted download to a plain, tappable "not downloaded" state
/// so it shows a retry-able icon instead of a progress bar frozen at its last
/// value, with [reason] for the queue. Any partial file is cleaned up on the
/// next attempt.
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

/// True when a download was cancelled while it was queued. cancelDownloads
/// deletes the record, after it has found the files to delete with it, so
/// either says "cancelled" — bail instead of resurrecting it. This matters
/// because every download is fired up front and then waits in the gate; a
/// cancel that lands while it waits must actually stop it.
bool isDownloadCancelled(Chapter chapter) =>
    _cancelled.contains(chapter.id) ||
    downloadRepository.getById(chapter.id!) == null;

/// Key identifying the source a chapter belongs to, used to serialize
/// downloads from the same source. Falls back to a per-chapter unique key when
/// the source can't be resolved, so an unknown source never over-serializes.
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

/// App-wide gate every download passes through before doing network work.
/// It bounds how many downloads run at once, keeps a single source strictly
/// serial (#645), spaces launches apart with a jittered delay (#621), and hands
/// out slots in the user's manual queue order (#514) — all independent of how
/// the download was triggered (per-chapter icon, "download all", or the queue
/// processor).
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

  /// Sort the waiting list into queue order (see
  /// [DownloadQueueOrder.positions]), re-read each dispatch so dragging a
  /// chapter up takes effect on what's still waiting. It is the order the
  /// queue screen lists, so the download at the top goes first whenever it
  /// reached the gate: a retried or resumed chapter no longer waits behind
  /// the ones listed below it.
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
