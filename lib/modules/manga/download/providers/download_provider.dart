import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/manga/detail/providers/export_metadata.dart';
import 'package:mangayomi/modules/manga/download/providers/convert_to_cbz.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/services/web_chapter_files.dart';
import 'package:mangayomi/services/web_chapter_html.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shiori/shiori.dart' show ShioriToastAction, ShioriToastTone;
part 'download_provider.g.dart';

/// What a download must wait for now, or null to go ahead, which it also does
/// where the system cannot tell (Linux without NetworkManager).
Future<DownloadWait?> _connectionWait(bool onlyOnWifi) async {
  try {
    return downloadWaitFor(
      await Connectivity().checkConnectivity(),
      onlyOnWifi: onlyOnWifi,
    );
  } catch (_) {
    return null;
  }
}

/// Holds the queue when the device cannot download now: reports it once and
/// returns true, so the caller leaves the chapter queued. The queue restarts
/// when the connection comes back.
Future<bool> _holdForConnection(bool onlyOnWifi) async {
  final wait = await _connectionWait(onlyOnWifi);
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

@riverpod
Future<void> downloadChapter(
  Ref ref, {
  required Chapter chapter,
  bool? useWifi,
  VoidCallback? callback,
}) async {
  final keepAlive = ref.keepAlive();
  final container = ref.container;
  Future<void> progressWrites = Future.value();
  // Enqueue under the same write queue as consolidation before claiming an ID.
  // An old Updates/detail widget may still carry an ID merged during its click.
  try {
    final current = await downloadRepository.enqueue(chapter);
    if (current == null || !scheduleDownload(current.id!)) {
      keepAlive.close();
      return;
    }
    chapter = current;
  } catch (_) {
    keepAlive.close();
    rethrow;
  }

  // Every download path funnels through here, so acquiring the shared gate is
  // what makes the concurrency limit, per-source serialization (#645) and the
  // start delay/jitter (#621) apply no matter how the download was started.
  final sourceKey = chapterSourceKey(chapter);
  var acquired = false;
  var startAgain = false;
  bool onlyOnWifi() => useWifi ?? ref.read(onlyOnWifiStateProvider) ?? false;
  StreamSubscription<Object>? connection;
  try {
    final maxConcurrent = ref.read(allowConcurrentDownloadsStateProvider)
        ? ref.read(concurrentDownloadsStateProvider)
        : 1;
    final delaySeconds = ref.read(downloadDelaySecondsStateProvider);
    if (downloadRepository.getById(chapter.id!)?.isDownload == true) return;
    // Before the gate, so a queue that cannot run leaves at once instead of
    // taking a slot and the start delay for each chapter.
    if (await _holdForConnection(onlyOnWifi())) {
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
    // The connection may have gone while it waited for its slot.
    if (await _holdForConnection(onlyOnWifi())) {
      keepAlive.close();
      return;
    }
    // Off Wi-Fi, or asked to keep to it, while this runs: it stops where it is
    // and waits in the queue, below.
    var offWifi = false;
    Future<void> stopOffWifi() async {
      offWifi =
          onlyOnWifi() && await _connectionWait(true) == DownloadWait.wifi;
      if (offWifi) _stopDownload(chapter.id);
    }

    connection = Connectivity().onConnectivityChanged.listen(
      (_) => stopOffWifi(),
      onError: (Object _) {},
    );
    ref.listen(onlyOnWifiStateProvider, (_, _) => stopOffWifi());

    List<PageUrl> pageUrls = [];
    List<PageUrl> pages = [];
    final StorageProvider storageProvider = StorageProvider();
    await storageProvider.requestPermission();
    final manga = chapter.manga.value!;
    final itemType = manga.itemType;
    final mangaMainDirectory = (await storageProvider.getMangaMainDirectory(
      chapter,
    ))!;
    await storageProvider.createDirectorySafely(mangaMainDirectory.path);
    final metadataHeaders = (manga.isLocalArchive ?? false)
        ? null
        : ref.read(
            headersProvider(
              source: manga.source!,
              lang: manga.lang!,
              sourceId: manga.sourceId,
            ),
          );
    await exportMangaMetadata(
      manga: manga,
      directory: mangaMainDirectory,
      headers: metadataHeaders,
      onlyIfMissing: true,
      // A remote cover must not hold the download slot: it is fetched once
      // the chapter is done, with a page standing in for it until then.
      fetchCover: false,
    );
    List<Track>? subtitles;
    // Decided once and stored on the record, so a retry or resume keeps the
    // name: when a same-named chapter's download has the plain name, this one
    // takes its id. Downloads finished before this stay plain.
    final record = downloadRepository.getById(chapter.id!);
    if (record != null && record.namedById == null) {
      record.namedById = downloadNamedById(chapter);
      await downloadRepository.save(record);
    }
    final namedById = record?.namedById ?? false;
    final chapterName = downloadName(chapter);
    final chapterDirectory = itemType == ItemType.anime
        ? Directory(p.join(mangaMainDirectory.path, chapterName))
        : (await storageProvider.getMangaChapterDirectory(
            chapter,
            mangaMainDirectory: mangaMainDirectory,
          ))!;
    if (itemType != ItemType.anime) {
      await storageProvider.createDirectorySafely(chapterDirectory.path);
    }
    final subtitleDirectoryBase = itemType == ItemType.anime
        ? p.join(mangaMainDirectory.path, chapterName)
        : chapterDirectory.path;
    Map<String, String> videoHeader = {};
    bool hasM3U8File = false;
    bool nonM3U8File = false;
    M3u8Downloader? m3u8Downloader;

    Future<void> exportCoverFromDownloadedPages() async {
      if (itemType != ItemType.manga) return;
      if (findMangaCoverFile(mangaMainDirectory) != null) return;

      final dir = Directory(chapterDirectory.path);
      if (!await dir.exists()) return;

      final imageFiles =
          await dir
                .list()
                .where(
                  (entity) =>
                      entity is File && isRecognizedImageFile(entity.path),
                )
                .cast<File>()
                .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      if (imageFiles.isEmpty) return;

      await exportMangaCoverFromFile(
        directory: mangaMainDirectory,
        imageFile: imageFiles.first,
        onlyIfMissing: true,
        fromPage: true,
      );
    }

    Future<void> deleteEmptyAnimeEpisodeDirectory() async {
      if (itemType != ItemType.anime) return;
      if (!await chapterDirectory.exists()) return;
      if (await chapterDirectory.list().isEmpty) {
        await chapterDirectory.delete();
      }
    }

    Future<void> processConvert() async {
      await exportCoverFromDownloadedPages();
      if (!ref.read(saveAsCBZArchiveStateProvider)) return;
      try {
        // Extract chapter number from name (e.g., "Chapter 5" → "5")
        final chapterNumber = ChapterRecognition().parseChapterNumber(
          chapter.manga.value!.name!,
          chapter.name!,
        );

        final comicInfo = ComicInfoData(
          title: chapter.name,
          series: manga.name,
          number: chapterNumber.toString(),
          writer: manga.author,
          penciller: manga.artist,
          summary: manga.description,
          genre: manga.genre?.join(', '),
          translator: chapter.scanlator,
          publishingStatusStr: manga.status.name,
        );

        await ref.read(
          convertToCBZProvider(
            chapterDirectory.path,
            mangaMainDirectory.path,
            chapterName,
            // The pending batch excludes cached pages; the archive needs all pages.
            List.generate(
              pageUrls.length,
              (index) => p.join(chapterDirectory.path, padIndex(index)),
            ),
            comicInfo: comicInfo,
          ).future,
        );
      } catch (error) {
        botToast(localizedMessage((l10n) => l10n.failed_to_create_cbz(error)));
      }
    }

    int lastPersistedPercent = -1;
    var lastPersistTime = DateTime.fromMillisecondsSinceEpoch(0);
    Future<void> setProgress(DownloadProgress progress) async {
      if (progress.isCompleted && itemType == ItemType.manga) {
        await processConvert();
      }
      final percent = progress.completed == 0 || progress.total == 0
          ? 0
          : (progress.completed / progress.total * 100).toInt();
      // Progress events arrive per network chunk (hundreds per video);
      // persisting each one floods the UI isolate with sync transactions.
      // Only write when the visible percentage changes (rate-limited) or on
      // completion.
      final now = DateTime.now();
      if (!progress.isCompleted &&
          (percent == lastPersistedPercent ||
              now.difference(lastPersistTime).inMilliseconds < 500)) {
        return;
      }
      lastPersistedPercent = percent;
      lastPersistTime = now;
      final download = downloadRepository.getById(chapter.id!);
      // Cancellation deletes the queue record. A late progress callback must
      // not recreate it and make a cancelled item reappear.
      if (download != null && progress.total != 0) {
        await downloadRepository.save(
          download
            ..succeeded = percent
            ..total = 100
            ..failed = 0
            ..isDownload = progress.isCompleted,
        );
      }
    }

    await setProgress(DownloadProgress(0, 0, itemType));
    void savePageUrls() {
      // Re-downloading a chapter that is already on disk reads it locally, and
      // local pages carry no url. Storing those placeholders would leave the
      // chapter unreadable from its source once the download is deleted.
      if (pageUrls.every((pageUrl) => pageUrl.url.isEmpty)) return;
      ChapterCache().putPageListToCache(chapter, pageUrls);
    }

    Future<void> prepare() async {
      if (itemType == ItemType.manga) {
        final value = await ref.read(
          getChapterPagesProvider(chapter: chapter).future,
        );
        if (value.pageUrls.isEmpty) {
          throw localizedMessage((l10n) => l10n.no_pages_available);
        }
        pageUrls = value.pageUrls;
      } else if (itemType == ItemType.anime) {
        final value = await ref.read(
          getVideoListProvider(episode: chapter).future,
        );
        final m3u8Urls = value.$1
            .where(
              (element) =>
                  element.originalUrl.endsWith(".m3u8") ||
                  element.originalUrl.endsWith(".m3u") ||
                  element.url.endsWith(".m3u8") ||
                  element.url.endsWith(".m3u"),
            )
            .toList();
        final nonM3u8Urls = value.$1
            .where(
              (element) =>
                  element.originalUrl.isMediaVideo() ||
                  element.url.isMediaVideo(),
            )
            .toList();
        nonM3U8File = nonM3u8Urls.isNotEmpty;
        hasM3U8File = nonM3U8File ? false : m3u8Urls.isNotEmpty;
        final videosUrls = nonM3U8File ? nonM3u8Urls : m3u8Urls;
        if (videosUrls.isEmpty) {
          throw localizedMessage((l10n) => l10n.download_no_video);
        }
        subtitles = videosUrls.first.subtitles;
        if (ref.read(danmakuOptionsStateProvider).download) {
          unawaited(
            loadDanmaku(
              chapter,
              ref.read(androidProxyServerStateProvider),
            ).then((c) => saveDanmaku(c, mangaMainDirectory, chapterName)),
          );
        }
        if (hasM3U8File) {
          m3u8Downloader = M3u8Downloader(
            m3u8Url: videosUrls.first.url,
            downloadDir: chapterDirectory.path,
            headers: videosUrls.first.headers ?? {},
            subtitles: subtitles,
            subDownloadDir: subtitleDirectoryBase,
            fileName: p.join(mangaMainDirectory.path, "$chapterName.mp4"),
            chapter: chapter,
            shouldStop: () =>
                offWifi ||
                isDownloadPausedFor(chapter.id) ||
                isDownloadCancelled(chapter),
          );
        } else {
          pageUrls = [PageUrl(videosUrls.first.url)];
        }
        videoHeader.addAll(videosUrls.first.headers ?? {});
      } else if (chapter.url == null) {
        throw localizedMessage((l10n) => l10n.no_pages_available);
      } else if (getSource(
            manga.lang!,
            manga.source!,
            manga.sourceId,
            installedOnly: true,
          ) ==
          null) {
        // Reported as such, not as a failed null check.
        throw localizedMessage((l10n) => l10n.source_not_added);
      }
    }

    // A source that never answers must not stall the queue forever.
    await prepare().timeout(
      const Duration(seconds: 45),
      onTimeout: () =>
          throw localizedMessage((l10n) => l10n.download_source_timeout),
    );

    // Cancelled, paused or off its connection during the (up to 45s) prep
    // wait? Bail before writing files.
    if (isDownloadCancelled(chapter) ||
        isDownloadPausedFor(chapter.id) ||
        await _holdForConnection(onlyOnWifi())) {
      keepAlive.close();
      return;
    }

    if (pageUrls.isNotEmpty) {
      // A stalled or failed attempt can leave a partial anime .mp4 on disk.
      // The existence check below would then treat it as already downloaded
      // and mark it complete — a truncated but "finished" file. If this
      // chapter's download record is not actually complete, delete it first so
      // it re-downloads fresh.
      final downloadRecord = downloadRepository.getById(chapter.id!);
      if (!(downloadRecord?.isDownload ?? false)) {
        final leftover = File(
          p.join(mangaMainDirectory.path, "$chapterName.mp4"),
        );
        if (leftover.existsSync()) {
          try {
            leftover.deleteSync();
          } catch (_) {}
        }
      }
      bool cbzFileExist =
          (!namedById &&
                  await File(
                    p.join(mangaMainDirectory.path, "${chapter.name}.cbz"),
                  ).exists() ||
              await File(p.join(mangaMainDirectory.path, "$chapterName.cbz"))
                  .exists()) &&
          ref.read(saveAsCBZArchiveStateProvider);
      bool mp4FileExist = await File(
        p.join(mangaMainDirectory.path, "$chapterName.mp4"),
      ).exists();
      if (!cbzFileExist && itemType == ItemType.manga ||
          !mp4FileExist && itemType == ItemType.anime) {
        final mainDirectory = (await storageProvider.getDirectory())!;
        await storageProvider.createDirectorySafely(mainDirectory.path);
        for (var index = 0; index < pageUrls.length; index++) {
          if (Platform.isAndroid) {
            if (!(await File(p.join(mainDirectory.path, ".nomedia"))
                .exists())) {
              await File(p.join(mainDirectory.path, ".nomedia")).create();
            }
          }
          final page = pageUrls[index];
          final cookie = MClient.getCookiesPref(page.url);
          // headersProvider's map is the source's shared cache: copy it.
          final pageHeaders = Map<String, String>.of(
            itemType == ItemType.manga
                ? ref.read(
                    headersProvider(
                      source: manga.source!,
                      lang: manga.lang!,
                      sourceId: manga.sourceId,
                    ),
                  )
                : videoHeader,
          );
          if (cookie.isNotEmpty) {
            pageHeaders.addAll(cookie);
            pageHeaders[HttpHeaders.userAgentHeader] = ref.read(
              userAgentStateProvider,
            );
          }
          pageHeaders.addAll(page.headers ?? {});

          if (itemType == ItemType.manga) {
            var existing = findDownloadedPageFile(chapterDirectory, index);
            // An empty file is a page that never arrived.
            if (existing != null && existing.lengthSync() == 0) {
              existing.deleteSync();
              existing = null;
            }
            if (existing == null) {
              pages.add(
                PageUrl(
                  page.url.trim(),
                  headers: pageHeaders,
                  // No extension - the real one is only knowable once the
                  // response arrives (see download_isolate_pool.dart), which
                  // appends whatever detectImageExtension() finds. Every
                  // later lookup goes through findDownloadedPageFile, not
                  // this literal path.
                  fileName: p.join(chapterDirectory.path, padIndex(index)),
                ),
              );
            }
          } else if (itemType == ItemType.anime) {
            final file = File(
              p.join(mangaMainDirectory.path, "$chapterName.mp4"),
            );
            if (!file.existsSync()) {
              pages.add(
                PageUrl(
                  page.url.trim(),
                  headers: pageHeaders,
                  fileName: p.join(mangaMainDirectory.path, "$chapterName.mp4"),
                ),
              );
            }
          }
        }
      }

      if (pages.isEmpty && pageUrls.isNotEmpty) {
        await processConvert();
        savePageUrls();
        await setProgress(DownloadProgress(1, 1, itemType, isCompleted: true));
      } else {
        savePageUrls();
        // The pages an earlier attempt left count too, so a resumed chapter
        // goes on from where it was.
        final kept = itemType == ItemType.manga
            ? pageUrls.length - pages.length
            : 0;
        await MDownloader(
          chapter: chapter,
          pageUrls: pages,
          subtitles: subtitles,
          subDownloadDir: subtitleDirectoryBase,
        ).download((progress) {
          progressWrites = progressWrites.then(
            (_) => setProgress(
              DownloadProgress(
                kept + progress.completed,
                kept + progress.total,
                itemType,
                isCompleted: progress.isCompleted,
              ),
            ),
          );
        });
        // Worker callbacks are synchronous, but archive creation and writes are not.
        await progressWrites;
        await exportCoverFromDownloadedPages();
      }
    } else if (itemType == ItemType.novel) {
      final file = File(p.join(chapterDirectory.path, "$chapterName.html"));
      if (!file.existsSync()) {
        final source = getSource(
          manga.lang!,
          manga.source!,
          manga.sourceId,
          installedOnly: true,
        )!;
        final fetched = await withExtensionService(
          source,
          ref.read(androidProxyServerStateProvider),
          (service) => fetchWebChapter(service, manga.name!, chapter.url!),
        );
        // Marked failed, so it can be retried, rather than queued forever.
        if (fetched.trim().isEmpty) {
          throw localizedMessage((l10n) => l10n.download_empty_chapter);
        }
        final html = jsonEncode(
          await keepChapterImages(
            await resolveImageSources(
              fetched,
              chapterPageUrl(source.baseUrl, chapter.url),
            ),
            chapterDirectory,
            pictureFetcher(
              (url) => MClient.init().get(url, headers: metadataHeaders),
              offline: () async => await _connectionWait(false) != null,
            ),
          ),
        );
        // Moved into place whole, so a truncated write never counts as done.
        final part = File('${file.path}.part');
        await part.writeAsString(html, flush: true);
        await part.rename(file.path);
        await setProgress(DownloadProgress(1, 1, itemType, isCompleted: true));
      } else {
        await setProgress(DownloadProgress(1, 1, itemType, isCompleted: true));
      }
    } else if (hasM3U8File) {
      await m3u8Downloader?.download((progress) {
        progressWrites = progressWrites.then((_) => setProgress(progress));
      });
      await progressWrites;
    }
    if (callback != null) {
      callback();
    }
    await deleteEmptyAnimeEpisodeDirectory();
    // Not awaited: the series' own cover may take its time, and the source's
    // slot is released below whatever it does.
    unawaited(
      fetchMissingMangaCover(
        manga: manga,
        directory: mangaMainDirectory,
        headers: metadataHeaders,
      ),
    );
    keepAlive.close();
  } catch (e) {
    await progressWrites.catchError((Object _) {});
    // Cancelled: nothing to report. Stopped by a pause, or for want of the
    // connection it needs: not a failure. The record stays queued, so the
    // download starts again when the queue is resumed or the connection
    // returns.
    if (!isDownloadCancelled(chapter) &&
        !isDownloadPausedFor(chapter.id) &&
        !await _holdForConnection(onlyOnWifi())) {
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
        );
      } else {
        // Surface the failure instead of swallowing it — a silent catch here
        // is exactly how "downloads just don't start" stays invisible.
        final reason = errorToastMessage(
          downloadFailureReason(e),
          maxLength: 120,
        );
        toastError(
          e,
          source: 'download',
          message: localizedMessage(
            (l10n) => l10n.download_failed_for(chapter.name ?? '', reason),
          ),
        );
        await markDownloadFailed(chapter, reason: reason);
      }
    }
    if (callback != null) callback();
    keepAlive.close();
  } finally {
    await connection?.cancel();
    await progressWrites.catchError((Object _) {});
    if (acquired) DownloadGate.instance.release(sourceKey);
    unscheduleDownload(chapter.id);
    keepAlive.close();
    if (startAgain) {
      container.invalidate(processDownloadsProvider());
      container.read(processDownloadsProvider());
    }
  }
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
  if (downloadsPaused.value) startDespitePause(queued.id!);
  final provider = downloadChapterProvider(chapter: queued, useWifi: useWifi);
  container.invalidate(provider);
  container.read(provider);
}

/// Queues those of [chapters] that have no download yet and says how many; on
/// a paused queue also that they wait, with the way to resume it.
Future<void> queueDownloads(
  ProviderContainer container,
  List<Chapter> chapters,
) async {
  final wanted = [
    for (final c in chapters)
      if (needsDownload(downloadRepository.getByChapterId(c.id))) c,
  ];
  if (wanted.isEmpty) {
    botToast(
      localizedMessage((l10n) => l10n.already_downloaded_or_queued),
      second: 3,
    );
    return;
  }
  final count = (await downloadRepository.enqueueAll(wanted)).length;
  container.invalidate(processDownloadsProvider());
  container.read(processDownloadsProvider());
  if (count == 0) return;
  if (downloadsPaused.value) {
    botToast(
      localizedMessage((l10n) => l10n.n_chapters_queued_paused(count)),
      actions: [
        ShioriToastAction(
          localizedMessage((l10n) => l10n.resume_all_downloads),
          () => resumeDownloads(container),
        ),
      ],
    );
  } else {
    botToast(
      localizedMessage((l10n) => l10n.n_chapters_queued(count)),
      second: 3,
      tone: ShioriToastTone.success,
    );
  }
}

/// What keeps the queued download [id] from starting, for its row: the pause
/// or the connection. Null when nothing does. Changes with [downloadsPaused],
/// [downloadWait] and [scheduledDownloads].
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
void _stopDownload(int? id) {
  DownloadIsolatePool.instance.cancelTask('$id');
  DownloadIsolatePool.instance.cancelTask('m3u8_$id');
}

/// Pauses the download queue: no download starts, and the running ones stop
/// where they are and stay queued. Downloads queued while it is paused wait;
/// only [resumeDownloads] starts it again. The pause persists across launches
/// unless [remember] is false, as for the pause made when iOS suspends the
/// app.
void pauseDownloads({bool remember = true}) {
  if (downloadsPaused.value) return;
  downloadsPaused.value = true;
  if (remember) {
    settingsRepository.update((s) => s.downloadQueuePaused = true);
  }
  DownloadGate.instance.pause();
  scheduledDownloads.value.forEach(_stopDownload);
}

/// Starts a queue that was waiting for Wi-Fi, once Downloads only on Wi-Fi is
/// turned off.
void releaseWifiWait(WidgetRef ref) {
  if (downloadWait.value != DownloadWait.wifi) return;
  downloadWait.value = null;
  if (downloadsPaused.value) return;
  ref.invalidate(processDownloadsProvider());
  ref.read(processDownloadsProvider());
}

/// Resumes the queue after [pauseDownloads]: every queued download starts
/// again, from the top of the list.
void resumeDownloads(ProviderContainer container) {
  downloadsPaused.value = false;
  clearStartedDespitePause();
  settingsRepository.update((s) => s.downloadQueuePaused = false);
  container.invalidate(processDownloadsProvider());
  container.read(processDownloadsProvider());
}

@riverpod
Future<void> processDownloads(Ref ref, {bool? useWifi}) async {
  final keepAlive = ref.keepAlive();
  try {
    // Fire in the user's manual queue order (#514) so the initial slots go to
    // the highest-priority chapters; the gate then keeps honoring live reorders
    // as later slots free.
    final ongoingDownloads = DownloadQueueOrder.sorted(
      await downloadRepository.getPendingStarted(),
    );
    if (!ref.mounted) return;
    // Kick off every pending download. The shared DownloadGate enforces the
    // concurrency limit, per-source serialization (#645), the start delay
    // (#621) and the manual order (#514), so they can all be fired at once and
    // will queue themselves instead of being paced here (which used to block on
    // the main isolate).
    for (final downloadItem in ongoingDownloads) {
      if (!downloadItem.chapter.isLoaded) {
        try {
          downloadItem.chapter.loadSync();
        } catch (_) {}
      }
      final chapter = downloadItem.chapter.value;
      if (chapter == null) continue;
      if (isDownloadScheduled(chapter.id)) continue;
      final provider = downloadChapterProvider(
        chapter: chapter,
        useWifi: useWifi,
      );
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
