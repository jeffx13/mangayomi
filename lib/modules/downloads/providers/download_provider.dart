import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/providers/chapter_download.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/downloads/providers/episode_download.dart';
import 'package:mangayomi/modules/downloads/providers/manga_download.dart';
import 'package:mangayomi/modules/downloads/providers/novel_download.dart';
import 'package:mangayomi/modules/title/providers/export_metadata.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_live.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shiori/shiori.dart' show ShioriToastAction;
part 'download_provider.g.dart';

/// Downloads [chapter] once the gate lets it: every way of starting a download
/// ends up here.
@riverpod
Future<void> downloadChapter(
  Ref ref, {
  required Chapter chapter,
  bool? useWifi,
}) async {
  final keepAlive = ref.keepAlive();
  final container = ref.container;
  final offered = chapter.id!;
  // Enqueue under the same write queue as consolidation before claiming an ID.
  // An old Updates/detail widget may still carry an ID merged during its click.
  try {
    final current = await downloadRepository.enqueue(chapter);
    if (current?.id != offered) DownloadGate.instance.giveUp(offered);
    if (current == null ||
        !scheduleDownload(current.id!) &&
            !DownloadGate.instance.isHeld(current.id!)) {
      keepAlive.close();
      return;
    }
    chapter = current;
  } catch (_) {
    DownloadGate.instance.giveUp(offered);
    keepAlive.close();
    rethrow;
  }

  final sourceKey = chapterSourceKey(chapter);
  var acquired = false;
  var startAgain = false;
  var waitsForCheck = false;
  bool onlyOnWifi() => useWifi ?? ref.read(onlyOnWifiStateProvider) ?? false;
  Future<bool> held() => holdForConnection(
    onlyOnWifi(),
  ).then((wait) async => wait || await holdForLimits(container, chapter.id!));
  StreamSubscription<Object>? connection;
  ChapterDownload? download;
  try {
    final maxConcurrent = ref.read(allowConcurrentDownloadsStateProvider)
        ? ref.read(concurrentDownloadsStateProvider)
        : 1;
    DownloadIsolatePool.instance.grow(maxConcurrent);
    final delaySeconds = ref.read(downloadDelaySecondsStateProvider);
    if (downloadRepository.getById(chapter.id!)?.isDownload == true) return;
    // Before the gate, so a queue that cannot run leaves at once instead of
    // taking a slot and the start delay for each chapter.
    if (await held()) {
      keepAlive.close();
      return;
    }
    await DownloadGate.instance.acquire(
      id: chapter.id!,
      sourceKey: sourceKey,
      maxConcurrent: maxConcurrent,
      delaySeconds: delaySeconds,
    );
    acquired = true;
    // Cancelled while it waited for a slot in the gate? Its record was deleted,
    // so don't resurrect it. Paused in the meantime? It stays queued.
    if (isDownloadCancelled(chapter) || isDownloadPausedFor(chapter.id)) {
      keepAlive.close();
      return;
    }
    // The connection or its hours may have gone while it waited for its slot.
    if (await held()) {
      keepAlive.close();
      return;
    }
    // Off Wi-Fi, or asked to keep to it, while this runs: it stops where it is
    // and waits in the queue, below.
    var offWifi = false;
    Future<void> stopOffWifi() async {
      offWifi = onlyOnWifi() && await connectionWait(true) == DownloadWait.wifi;
      if (offWifi) stopDownload(chapter.id);
    }

    connection = Connectivity().onConnectivityChanged.listen(
      (_) => stopOffWifi(),
      onError: (Object _) {},
    );
    ref.listen(onlyOnWifiStateProvider, (_, _) => stopOffWifi());

    final place = await DownloadPlace.of(ref, chapter);
    final manga = place.manga;
    bool shouldStop() =>
        offWifi ||
        isDownloadPausedFor(chapter.id) ||
        isDownloadCancelled(chapter);
    // Cancelled, paused or off its connection by now? Then nothing more is
    // written.
    Future<bool> stopped() async =>
        isDownloadCancelled(chapter) ||
        isDownloadPausedFor(chapter.id) ||
        await holdForConnection(onlyOnWifi());
    download = switch (manga.itemType) {
      ItemType.manga => MangaDownload(
        ref,
        place,
        shouldStop: shouldStop,
        stopped: stopped,
      ),
      ItemType.anime => EpisodeDownload(
        ref,
        place,
        shouldStop: shouldStop,
        stopped: stopped,
      ),
      ItemType.novel => NovelDownload(
        ref,
        place,
        shouldStop: shouldStop,
        stopped: stopped,
      ),
    };
    await download.setProgress(DownloadProgress(0, 0, manga.itemType));

    // A source that never answers must not stall the queue forever.
    await download.prepare().timeout(
      const Duration(seconds: 45),
      onTimeout: () =>
          throw localizedMessage((l10n) => l10n.download_source_timeout),
    );
    if (await stopped() || !await download.fetch()) {
      keepAlive.close();
      return;
    }
    // Not awaited: the series' own cover may take its time, and the source's
    // slot is released below whatever it does.
    unawaited(
      fetchMissingMangaCover(
        manga: manga,
        directory: place.mangaDirectory,
        headers: place.headers,
      ),
    );
    keepAlive.close();
  } catch (e) {
    await download?.written.catchError((Object _) {});
    // Cancelled, paused or without connection is no failure: it stays queued.
    if (!isDownloadCancelled(chapter) &&
        !isDownloadPausedFor(chapter.id) &&
        !await holdForConnection(onlyOnWifi())) {
      final cause = downloadFailureCause(e);
      if (cause is DownloadCancelledException ||
          cause is DownloadsPausedException) {
        // What stopped it is over already, and the queue was started while
        // this one was still ending.
        startAgain = true;
      } else if (isDiskFull(e)) {
        // Every other chapter would fail on it too: the queue stops instead.
        pauseDownloads(remember: false);
        toastError(
          e,
          source: 'download',
          message: localizedMessage((l10n) => l10n.downloads_disk_full),
          actions: [
            ShioriToastAction(
              localizedMessage((l10n) => l10n.free_space),
              () => AppNavigator.push('/downloadQueue'),
            ),
          ],
        );
      } else {
        final reason = failureInWords(
          cause is SourceFailure ? cause : downloadFailureReason(e),
        );
        // The second try's failure is in the summary.
        if (checkOf(cause) case final check?) {
          waitsForCheck = true;
          recordError(e, source: 'download');
          siteChecks.waitFor(
            check,
            () => retryFailedDownloads(container, [chapter.id!]),
          );
        } else if (downloadRound.isRetry(chapter.id!)) {
          recordError(e, source: 'download');
        } else {
          toastError(
            e,
            source: 'download',
            message: localizedMessage(
              (l10n) => l10n.download_failed_for(
                nameOfChapter(chapter, chapter.manga.value, l10n),
                reason,
              ),
            ),
          );
        }
        // The next try asks for the links anew: dead ones may be why.
        if (chapter.manga.value?.itemType == ItemType.manga) {
          await ChapterCache().expire(chapter);
          ref.invalidate(getChapterPagesProvider(chapter: chapter));
        }
        await markDownloadFailed(chapter, reason: reason);
      }
    }
    keepAlive.close();
  } finally {
    await connection?.cancel();
    await download?.written.catchError((Object _) {});
    if (!acquired) DownloadGate.instance.giveUp(chapter.id!);
    if (acquired) {
      DownloadGate.instance.release(sourceKey);
      final record = downloadRepository.getById(chapter.id!);
      if (record?.isDownload == true) {
        downloadRound.succeeded(chapter.id!);
      } else if ((record?.failed ?? 0) > 0 && !waitsForCheck) {
        downloadRound.failed(chapter.id!);
      }
    }
    // Cancelled, and asked for again while it was still ending.
    startAgain |=
        isDownloadCancelled(chapter) &&
        downloadRepository.getById(chapter.id!)?.isStartDownload == true;
    unscheduleDownload(chapter.id);
    forgetDownloadProgress(chapter.id!);
    unawaited(settleDownloadRound(container));
    keepAlive.close();
    if (startAgain) restartQueue(container);
  }
}
