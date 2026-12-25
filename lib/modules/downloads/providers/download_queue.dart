import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';
import 'package:mangayomi/services/download_manager/download_round.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shiori/shiori.dart' show ShioriToastAction, ShioriToastTone;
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

/// What a download failed of is tried once more when the queue runs empty.
final downloadRound = DownloadRound(
  queueEmpty: () async =>
      scheduledDownloads.value.isEmpty &&
      (await downloadRepository.getPendingStarted()).isEmpty,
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
  if (isDownloadScheduled(chapter.id)) return;
  final queued = await downloadRepository.enqueue(chapter);
  if (queued == null) return;
  BackgroundWork.startedByPerson(BackgroundWorkKind.download);
  if (downloadsPaused.value) startDespitePause(queued.id!);
  final provider = downloadChapterProvider(chapter: queued, useWifi: useWifi);
  container.invalidate(provider);
  container.read(provider);
}

/// Queues those of [chapters] without a download and says how many; [note]
/// goes under that.
Future<List<Chapter>> queueDownloads(
  ProviderContainer container,
  List<Chapter> chapters, {
  String Function(AppLocalizations l10n)? note,
}) async {
  String said(String Function(AppLocalizations l10n) message) =>
      localizedMessage((l10n) => [message(l10n), ?note?.call(l10n)].join('\n'));

  final wanted = [
    for (final c in chapters)
      if (needsDownload(downloadRepository.getByChapterId(c.id))) c,
  ];
  if (wanted.isEmpty) {
    botToast(said((l10n) => l10n.already_downloaded_or_queued), second: 3);
    return const [];
  }
  final queued = await downloadRepository.enqueueAll(wanted);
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
  if (downloadsPaused.value) {
    botToast(
      said(
        (l10n) => anime
            ? l10n.n_episodes_queued_paused(count)
            : l10n.n_chapters_queued_paused(count),
      ),
      actions: [
        ShioriToastAction(
          localizedMessage((l10n) => l10n.resume_all_downloads),
          () {
            BackgroundWork.startedByPerson(BackgroundWorkKind.download);
            resumeDownloads(container);
          },
        ),
        view,
      ],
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

/// What keeps the queued download [id] from starting; null when nothing does.
String? downloadHeldBy(AppLocalizations l10n, int? id) =>
    isDownloadPausedFor(id)
    ? l10n.paused
    : isDownloadScheduled(id)
    ? null
    : switch (downloadWait.value) {
        DownloadWait.wifi => l10n.waiting_for_wifi,
        DownloadWait.network => l10n.waiting_for_network,
        null => null,
      };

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

@riverpod
Future<void> processDownloads(Ref ref) async {
  final keepAlive = ref.keepAlive();
  try {
    final ongoingDownloads = DownloadQueueOrder.sorted(
      await downloadRepository.getPendingStarted(),
    );
    if (!ref.mounted) return;
    // All at once, in queue order: the DownloadGate paces them (limit, one a
    // source, start delay).
    for (final downloadItem in ongoingDownloads) {
      if (!downloadItem.chapter.isLoaded) {
        try {
          downloadItem.chapter.loadSync();
        } catch (_) {}
      }
      final chapter = downloadItem.chapter.value;
      if (chapter == null) continue;
      if (isDownloadScheduled(chapter.id)) continue;
      final provider = downloadChapterProvider(chapter: chapter);
      ref.invalidate(provider);
      ref.read(provider);
    }
  } catch (error) {
    botToast(
      localizedMessage((l10n) => l10n.download_queue_start_failed('$error')),
    );
  } finally {
    keepAlive.close();
  }
}
