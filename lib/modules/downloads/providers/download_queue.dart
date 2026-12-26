import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/download_limits.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';
import 'package:mangayomi/services/download_manager/download_round.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shiori/shiori.dart'
    show ShioriToastAction, ShioriToastTone, showShioriConfirm;
part 'download_queue.g.dart';

/// What a download must wait for now, or null to go ahead, which it also does
/// where the system cannot tell (Linux without NetworkManager).
Future<DownloadWait?> connectionWait(bool onlyOnWifi) async {
  try {
    return downloadWaitFor(
      await Connectivity().checkConnectivity(),
      onlyOnWifi: onlyOnWifi,
    );
  } catch (_) {
    return null;
  }
}

/// Reports once that downloads can't run now; true where the caller leaves the
/// chapter queued.
Future<bool> holdForConnection(bool onlyOnWifi) async {
  final wait = await connectionWait(onlyOnWifi);
  if (wait == null) return false;
  // Or each would get its turn after the other, only to find the same.
  DownloadGate.instance.dropOffered();
  if (downloadWait.value != wait) {
    downloadWait.value = wait;
    botToast(
      localizedMessage(
        (l10n) => wait == DownloadWait.wifi
            ? l10n.downloads_are_limited_to_wifi
            : l10n.downloads_wait_for_network,
      ),
    );
  }
  return true;
}

/// Ends the wait for the hours or the room downloads by themselves wait for.
void Function()? _stopWaiting;

/// Starts the queue again once [hold] may be over.
void _wakeAfter(ProviderContainer container, DownloadHold hold) {
  _stopWaiting?.call();
  if (hold == DownloadHold.hours) {
    final now = DateTime.now();
    final timer = Timer(
      nextDownloadHour(settingsRepository.current, now).difference(now),
      () => restartQueue(container),
    );
    _stopWaiting = timer.cancel;
    return;
  }
  // Room comes back as downloads are deleted.
  late final StreamSubscription<void> changes;
  changes = downloadRepository.watchDownloadedChanges().listen((_) async {
    if (await isDownloadRoomFull()) return;
    unawaited(changes.cancel());
    restartQueue(container);
  });
  _stopWaiting = () => unawaited(changes.cancel());
}

/// True where the download [id], queued by itself, is left queued for its
/// hours or for room.
Future<bool> holdForLimits(ProviderContainer container, int id) async {
  if (downloadRepository.getById(id)?.byItself != true) return false;
  final hold = await downloadHoldNow();
  if (hold == null) return false;
  downloadHold.value = hold;
  DownloadGate.instance.dropOffered(byItself: true);
  _wakeAfter(container, hold);
  return true;
}

/// Lets what waits for hours or room be looked at again, after either
/// setting changed.
void releaseDownloadLimits(ProviderContainer container) {
  _stopWaiting?.call();
  _stopWaiting = null;
  downloadHold.value = null;
  if (!downloadsPaused.value) restartQueue(container);
}

/// Where the room for downloads is full, asks once whether what a person asks
/// for goes all the same.
Future<bool> _allowedOverRoom() async {
  if (!await isDownloadRoomFull()) return true;
  final context = AppNavigator.context;
  if (context == null || !context.mounted) return true;
  final size = downloadRoom(settingsRepository.current).formattedFileSize();
  return showShioriConfirm(
    context,
    title: context.l10n.download_room_full,
    message: context.l10n.download_room_full_ask(size),
    confirmLabel: context.l10n.download,
    cancelLabel: context.l10n.cancel,
  );
}

/// What a download failed of is tried once more when the queue runs empty.
final downloadRound = DownloadRound(
  queueEmpty: () async {
    if (scheduledDownloads.value.isNotEmpty) return false;
    final queued = await downloadRepository.getPendingStarted();
    // Those that wait for their hours or for room may do so for days.
    return downloadHold.value == null
        ? queued.isEmpty
        : queued.every((download) => download.byItself ?? false);
  },
  stillFailed: (id) {
    final record = downloadRepository.getById(id);
    return record != null &&
        (record.failed ?? 0) > 0 &&
        record.isStartDownload != true &&
        record.isDownload != true;
  },
);

/// After a download ended: once the queue is empty, what failed goes again,
/// and what stays failed is told.
Future<void> settleDownloadRound(ProviderContainer container) =>
    downloadRound.settle(
      retry: (ids) => retryFailedDownloads(container, ids),
      tell: (done, ids) => _tellFailedDownloads(container, done, ids),
    );

/// Queues those of the downloads [ids] again that still stand failed.
Future<void> retryFailedDownloads(
  ProviderContainer container,
  List<int> ids,
) async {
  final chapters = chapterRepository
      .getAllByIds([...ids.where(downloadRound.stillFailed)])
      .nonNulls
      .toList();
  if (chapters.isEmpty) return;
  await downloadRepository.enqueueAll(chapters);
  restartQueue(container);
}

/// Says what stayed failed, until it is swiped away or retried. Where the app
/// is away, once it is back.
void _tellFailedDownloads(
  ProviderContainer container,
  int done,
  List<int> ids,
) {
  void show() => botToast(
    localizedMessage(
      (l10n) => l10n.downloads_done_and_failed(done, ids.length),
    ),
    second: 86400,
    tone: ShioriToastTone.error,
    actions: [
      ShioriToastAction(localizedMessage((l10n) => l10n.retry), () {
        BackgroundWork.startedByPerson(BackgroundWorkKind.download);
        retryFailedDownloads(container, ids);
      }),
    ],
  );

  final state = WidgetsBinding.instance.lifecycleState;
  if (state == null || state == AppLifecycleState.resumed) return show();
  late final AppLifecycleListener back;
  back = AppLifecycleListener(
    onResume: () {
      back.dispose();
      show();
    },
  );
}

/// Starts [chapter]'s download, asked for by itself: a paused queue does not
/// hold it, and stays paused.
Future<void> startDownload(
  ProviderContainer container,
  Chapter chapter, {
  bool? useWifi,
}) async {
  // One queued by itself may still be waiting: asked for, it goes. One just
  // cancelled may still be ending, and starts again after that.
  final record = downloadRepository.getByChapterId(chapter.id);
  if (record != null &&
      record.byItself != true &&
      isDownloadScheduled(chapter.id)) {
    return;
  }
  if (!await _allowedOverRoom()) return;
  final queued = await downloadRepository.enqueue(chapter, byItself: false);
  if (queued == null) return;
  BackgroundWork.startedByPerson(BackgroundWorkKind.download);
  if (downloadsPaused.value) startDespitePause(queued.id!);
  final provider = downloadChapterProvider(chapter: queued, useWifi: useWifi);
  container.invalidate(provider);
  container.read(provider);
}

/// Queues those of [chapters] without a download and says how many; [note]
/// goes under that. With [undo] the message also says of how many titles, and
/// takes them back.
Future<List<Chapter>> queueDownloads(
  ProviderContainer container,
  List<Chapter> chapters, {
  String Function(AppLocalizations l10n)? note,
  bool undo = false,
}) async {
  String said(String Function(AppLocalizations l10n) message) =>
      localizedMessage((l10n) => [message(l10n), ?note?.call(l10n)].join('\n'));

  // One queued by itself may still be waiting: asked for, it goes.
  bool wants(Download? entry) =>
      needsDownload(entry) ||
      entry!.byItself == true && entry.isDownload != true;
  final wanted = [
    for (final c in chapters)
      if (wants(downloadRepository.getByChapterId(c.id))) c,
  ];
  if (wanted.isEmpty) {
    botToast(said((l10n) => l10n.already_downloaded_or_queued), second: 3);
    return const [];
  }
  if (!await _allowedOverRoom()) return const [];
  // What waited or had failed goes back to that, not away.
  final before = {
    if (undo)
      for (final c in wanted) c.id!: ?downloadRepository.getByChapterId(c.id),
  };
  final queued = await downloadRepository.enqueueAll(wanted, byItself: false);
  final count = queued.length;
  BackgroundWork.startedByPerson(BackgroundWorkKind.download);
  restartQueue(container);
  if (count == 0) return queued;
  final anime = queued.every((chapter) {
    if (!chapter.manga.isLoaded) chapter.manga.loadSync();
    return chapter.manga.value?.itemType == ItemType.anime;
  });
  final view = ShioriToastAction(
    localizedMessage((l10n) => l10n.view),
    () => AppNavigator.push('/downloadQueue'),
  );
  final resume = ShioriToastAction(
    localizedMessage((l10n) => l10n.resume_all_downloads),
    () {
      BackgroundWork.startedByPerson(BackgroundWorkKind.download);
      resumeDownloads(container);
    },
  );
  if (undo) {
    final kind = anime ? ItemType.anime : ItemType.manga;
    final titles = {for (final c in queued) c.mangaId}.length;
    botToast(
      said(
        (l10n) => [
          l10n.queued_of_titles(countOfChapters(l10n, kind, count), titles),
          if (downloadsPaused.value) l10n.paused,
        ].join('\n'),
      ),
      tone: ShioriToastTone.success,
      actions: [
        ShioriToastAction(
          localizedMessage((l10n) => l10n.undo),
          () => unawaited(_takeBack(queued, before)),
        ),
        if (downloadsPaused.value) resume,
        view,
      ],
    );
    return queued;
  }
  if (downloadsPaused.value) {
    botToast(
      said(
        (l10n) => anime
            ? l10n.n_episodes_queued_paused(count)
            : l10n.n_chapters_queued_paused(count),
      ),
      actions: [resume, view],
    );
  } else {
    botToast(
      said(
        (l10n) => anime
            ? l10n.n_episodes_queued(count)
            : l10n.n_chapters_queued(count),
      ),
      second: note == null ? 3 : 10,
      tone: ShioriToastTone.success,
      actions: [view],
    );
  }
  return queued;
}

/// Takes [queued] out of the queue again, with what they have fetched since.
Future<void> _takeBack(List<Chapter> queued, Map<int, Download> before) async {
  for (final chapter in queued) {
    final was = before[chapter.id];
    if (was == null) {
      await chapter.deleteDownloadedFiles();
    } else {
      stopDownload(chapter.id);
      await downloadRepository.save(was);
    }
  }
}

/// What keeps the queued download [id] from starting; null when nothing does.
String? downloadHeldBy(AppLocalizations l10n, int? id) {
  if (isDownloadPausedFor(id)) return l10n.paused;
  if (isDownloadScheduled(id)) return null;
  switch (downloadWait.value) {
    case DownloadWait.wifi:
      return l10n.waiting_for_wifi;
    case DownloadWait.network:
      return l10n.waiting_for_network;
    case null:
  }
  final hold = downloadHold.value;
  if (hold == null ||
      id == null ||
      downloadRepository.getById(id)?.byItself != true) {
    return null;
  }
  return switch (hold) {
    DownloadHold.room => l10n.waiting_for_room,
    DownloadHold.hours => l10n.waiting_until(
      _clock(downloadHours(settingsRepository.current).$1),
    ),
  };
}

/// A minute of the day as this device writes a time.
String _clock(int minute) {
  final context = AppNavigator.context;
  final time = TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
  return context == null || !context.mounted
      ? '${time.hour}:${'${time.minute}'.padLeft(2, '0')}'
      : time.format(context);
}

/// Stops the download [id] where it is.
void stopDownload(int? id) {
  DownloadIsolatePool.instance.cancelTask('$id');
  DownloadIsolatePool.instance.cancelTask('m3u8_$id');
}

/// Stops the running downloads and starts none until [resumeDownloads].
/// [remember] false: not kept for the next launch, as when iOS suspends.
void pauseDownloads({bool remember = true}) {
  if (downloadsPaused.value) return;
  downloadsPaused.value = true;
  if (remember) {
    settingsRepository.update((s) => s.downloadQueuePaused = true);
  }
  DownloadGate.instance.pause();
  scheduledDownloads.value.forEach(stopDownload);
}

/// Starts a queue that was waiting for Wi-Fi, once Downloads only on Wi-Fi is
/// turned off.
void releaseWifiWait(WidgetRef ref) {
  if (downloadWait.value != DownloadWait.wifi) return;
  downloadWait.value = null;
  if (downloadsPaused.value) return;
  ref.invalidate(processDownloadsProvider);
  ref.read(processDownloadsProvider);
}

/// Resumes the queue after [pauseDownloads]: every queued download starts
/// again, from the top of the list.
void resumeDownloads(ProviderContainer container) {
  downloadsPaused.value = false;
  clearStartedDespitePause();
  settingsRepository.update((s) => s.downloadQueuePaused = false);
  restartQueue(container);
}

/// Starts whatever is queued and not under way.
void restartQueue(ProviderContainer container) {
  container.invalidate(processDownloadsProvider);
  container.read(processDownloadsProvider);
}

/// Makes the download [id], whose turn has come.
void _startQueued(ProviderContainer container, int id) {
  final record = downloadRepository.getById(id);
  record?.chapter.loadSync();
  final chapter = record?.chapter.value;
  if (chapter == null || record!.isStartDownload != true) {
    DownloadGate.instance.giveUp(id);
    return;
  }
  final provider = downloadChapterProvider(chapter: chapter);
  container.invalidate(provider);
  container.read(provider);
}

@riverpod
Future<void> processDownloads(Ref ref) async {
  final keepAlive = ref.keepAlive();
  final container = ref.container;
  try {
    final pending = DownloadQueueOrder.sorted(
      await downloadRepository.getPendingStarted(),
    );
    if (!ref.mounted) return;
    var waiting = [
      for (final record in pending)
        if (!isDownloadScheduled(record.id) && !isDownloadPausedFor(record.id))
          record,
    ];
    final hold = waiting.any((record) => record.byItself == true)
        ? await downloadHoldNow()
        : null;
    downloadHold.value = hold;
    if (hold != null) {
      _wakeAfter(container, hold);
      waiting = [
        for (final record in waiting)
          if (record.byItself != true) record,
      ];
    }
    if (waiting.isEmpty || !ref.mounted) return;
    if (await holdForConnection(ref.read(onlyOnWifiStateProvider) ?? false)) {
      return;
    }
    if (!ref.mounted) return;
    // Ids alone: the DownloadGate paces them (limit, one a source, start
    // delay) and has each made when its turn comes.
    final queued = <({int id, String sourceKey, bool byItself})>[];
    for (final record in waiting) {
      record.chapter.loadSync();
      final chapter = record.chapter.value;
      if (chapter == null) continue;
      queued.add((
        id: record.id!,
        sourceKey: chapterSourceKey(chapter),
        byItself: record.byItself == true,
      ));
    }
    final maxConcurrent = ref.read(allowConcurrentDownloadsStateProvider)
        ? ref.read(concurrentDownloadsStateProvider)
        : 1;
    DownloadIsolatePool.instance.grow(maxConcurrent);
    DownloadGate.instance.offer(
      queued,
      start: (id) => _startQueued(container, id),
      maxConcurrent: maxConcurrent,
      delaySeconds: ref.read(downloadDelaySecondsStateProvider),
    );
  } catch (error) {
    botToast(
      localizedMessage((l10n) => l10n.download_queue_start_failed('$error')),
    );
  } finally {
    keepAlive.close();
  }
}
