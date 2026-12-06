import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:path/path.dart' as p;

extension ChapterExtension on Chapter {
  Future<void> pushToReaderView(
    BuildContext context, {
    bool ignoreIsRead = false,
  }) async {
    if (ignoreIsRead || !isRead!) {
      await pushMangaReaderView(context: context, chapter: this);
    } else {
      final filteredChaps = manga.value!.getChapterListForReading();
      bool exist = false;
      for (var filteredChap in filteredChaps) {
        if (filteredChap.toJson().toString() == toJson().toString()) {
          exist = true;
        }
        if (exist && !filteredChap.isRead!) {
          await pushMangaReaderView(context: context, chapter: filteredChap);
          return;
        }
      }
      // Nothing unread after it (the last chapter, all read, or hidden by
      // the filters): open this one again rather than do nothing.
      if (context.mounted) {
        await pushMangaReaderView(context: context, chapter: this);
      }
    }
  }

  void cancelDownloads(int? downloadId) {
    // Cancel via the Isolate pool (new system)
    DownloadIsolatePool.instance.cancelTask('$id');
    DownloadIsolatePool.instance.cancelTask('m3u8_$id');

    // Clean the map for compatibility
    isolateChapsSendPorts.remove('$id');

    downloadRepository.deleteAll([id!, ?downloadId]);
  }

  Future<void> deleteDownloadedFiles() async {
    final download = downloadRepository.getById(id!);
    if (download == null) return;

    for (final mangaDir in await downloadedMangaDirectories(this)) {
      for (final entity in await downloadedEntitiesIn(
        mangaDir,
        finished: download.isDownload ?? false,
      )) {
        try {
          if (entity.existsSync()) entity.deleteSync(recursive: true);
        } catch (_) {}
      }
    }

    cancelDownloads(download.id);
  }

  /// What a download of this chapter left in [mangaDir]: its archive, video,
  /// comments, subtitles and parts under its id name, and under its plain name
  /// when those are its own (see [downloadNameIn]), and its page folder. Never
  /// [mangaDir] itself or anything outside it.
  Future<List<FileSystemEntity>> downloadedEntitiesIn(
    Directory mangaDir, {
    required bool finished,
  }) async {
    final plain = downloadName(this);
    final names = {
      downloadName(this, withId: true),
      ?downloadNameIn(mangaDir, this, finished: finished),
    };
    final chapterDir = await StorageProvider().getMangaChapterDirectory(
      this,
      mangaMainDirectory: mangaDir,
    );
    return [
      for (final n in names) ...[
        File(p.join(mangaDir.path, "$n.cbz")),
        File(p.join(mangaDir.path, "$n.mp4")),
        File(p.join(mangaDir.path, "$n.mp4.part")),
        File(p.join(mangaDir.path, "$n.danmaku.json")),
        Directory(p.join(mangaDir.path, "${n}_subtitles")),
        // an episode's parts while it downloads
        if (manga.value?.itemType == ItemType.anime)
          Directory(p.join(mangaDir.path, n)),
      ],
      if (names.contains(plain) && name != null) ...[
        File(p.join(mangaDir.path, "$name.cbz")),
        File(p.join(mangaDir.path, "$name.html")),
      ],
      ?chapterDir,
    ].where((e) => p.isWithin(mangaDir.path, e.path)).toList();
  }

  void updateTrackChapterRead(dynamic ref) {
    if (!(ref is WidgetRef || ref is Ref)) return;
    final updateProgressAfterReading = ref.read(
      updateProgressAfterReadingStateProvider,
    );
    // an extra is no step through the series
    if (!updateProgressAfterReading || (isExtra ?? false)) return;
    final manga = this.manga.value!;
    final chapterNumber = ChapterRecognition().episodeNumberOf(
      manga.name!,
      this,
    );

    final tracks = trackRepository.getAllByMangaIdItemType(
      manga.id!,
      manga.itemType,
    );

    for (var track in tracks) {
      final service = trackRepository.findPreferenceBySyncId(track.syncId);
      if (!(service == null || chapterNumber <= (track.lastChapterRead ?? 0))) {
        if (track.status != TrackStatus.completed) {
          final isFirstRead = (track.lastChapterRead ?? 0) == 0;
          track.lastChapterRead = chapterNumber;
          if (track.lastChapterRead == track.totalChapter &&
              (track.totalChapter ?? 0) > 0) {
            track.status = TrackStatus.completed;
            track.finishedReadingDate = DateTime.now().millisecondsSinceEpoch;
          } else {
            track.status = manga.itemType == ItemType.manga
                ? TrackStatus.reading
                : TrackStatus.watching;
            if (isFirstRead) {
              track.startedReadingDate = DateTime.now().millisecondsSinceEpoch;
            }
          }
        }
        // Not on this ref: the reader or player it may belong to can close
        // before the tracker answers.
        ref.read(trackerSyncProvider.notifier).update(track, manga.itemType);
      }
    }
  }
}
