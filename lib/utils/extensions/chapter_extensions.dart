import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/trackers/track_progress.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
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
        if (filteredChap.id == id) exist = true;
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
    DownloadGate.instance.cancel(id!);
    // Cancel via the Isolate pool (new system)
    DownloadIsolatePool.instance.cancelTask('$id');
    DownloadIsolatePool.instance.cancelTask('m3u8_$id');

    final record = downloadRepository.getById(id!);
    if (record == null || (record.isDownload ?? false)) {
      downloadRepository.deleteAll([id!, ?downloadId]);
      return;
    }
    // Delete what an unfinished download left behind. Its files are named
    // while its record exists, which tells them from a namesake's.
    unawaited(() async {
      final leftovers = await downloadedFilesOnDisk();
      await downloadRepository.deleteAll([id!, ?downloadId]);
      // The stopped download may still be writing its last file.
      await Future<void>.delayed(const Duration(seconds: 1));
      // Queued again in the meantime: the files now belong to the new download.
      if (downloadRepository.getById(id!) != null) return;
      for (final entity in leftovers) {
        try {
          if (entity.existsSync()) entity.deleteSync(recursive: true);
        } catch (_) {}
      }
    }());
  }

  /// Whether a download of this chapter is on disk: its archive, its video,
  /// or its folder of pages or text.
  Future<bool> hasDownloadedFiles() async {
    for (final dir in await downloadedMangaDirectories(this)) {
      for (final entity in await downloadedEntitiesIn(dir)) {
        final name = p.basename(entity.path);
        if (name.endsWith('.part') ||
            name.endsWith('.part.meta') ||
            name.startsWith('.tmp_hls_') ||
            name.endsWith('.danmaku.json') ||
            name.endsWith('_subtitles')) {
          continue;
        }
        if (entity is File && await entity.exists()) return true;
        if (entity is Directory &&
            await entity.exists() &&
            !await entity.list().isEmpty) {
          return true;
        }
      }
    }
    return false;
  }

  /// Forgets this chapter's download when its files are gone, deleted in Files
  /// for one: it no longer counts as downloaded, and can be downloaded again.
  /// Not while the folder downloads go to is out of reach, since they may well
  /// be there.
  Future<void> forgetLostDownload() async {
    if (downloadRepository.getById(id!)?.isDownload != true) return;
    final location = settingsRepository.currentOrNull?.downloadLocation ?? '';
    if (location.isNotEmpty && !await Directory(location).exists()) return;
    if (await hasDownloadedFiles()) return;
    await downloadRepository.delete(id!);
  }

  Future<void> deleteDownloadedFiles() async {
    final download = downloadRepository.getById(id!);
    if (download == null) return;
    await deleteDownloadedEntities(await downloadedFilesOnDisk());
    cancelDownloads(download.id);
  }

  /// What this chapter's download left where downloads go; empty until one
  /// starts, which is when it names its files.
  Future<List<FileSystemEntity>> downloadedFilesOnDisk() async {
    final record = downloadRepository.getById(id!);
    if (record == null ||
        (record.namedById == null && record.isDownload != true)) {
      return const [];
    }
    return [
      for (final dir in await downloadDirectories(this))
        ...await downloadedEntitiesIn(dir),
    ];
  }

  Future<void> deleteDownloadedEntities(List<FileSystemEntity> entities) async {
    for (final entity in entities) {
      try {
        if (entity.existsSync()) entity.deleteSync(recursive: true);
      } catch (_) {}
    }
  }

  /// What a download of this chapter left in [mangaDir]: its archive, video,
  /// comments and subtitles under its name ([downloadName]), and its page
  /// folder. Never [mangaDir] itself or anything outside it.
  Future<List<FileSystemEntity>> downloadedEntitiesIn(
    Directory mangaDir,
  ) async {
    final segments = await m3u8TempDirectoriesOf(mangaDir, id);
    final n = downloadName(this);
    final chapterDir = await StorageProvider().getMangaChapterDirectory(
      this,
      mangaMainDirectory: mangaDir,
    );
    return [
      File(p.join(mangaDir.path, "$n.cbz")),
      File(p.join(mangaDir.path, "$n.mp4")),
      File(p.join(mangaDir.path, "$n.mp4.part")),
      File(p.join(mangaDir.path, "$n.mp4.part.meta")),
      File(p.join(mangaDir.path, "$n.danmaku.json")),
      Directory(p.join(mangaDir.path, "${n}_subtitles")),
      // The raw name older builds saved plain-named downloads under.
      if (!n.endsWith(' [$id]') && name != null) ...[
        File(p.join(mangaDir.path, "$name.cbz")),
        File(p.join(mangaDir.path, "$name.html")),
      ],
      ?chapterDir,
      ...segments,
    ].where((e) {
      // Windows drops trailing dots and spaces, so "..." matched the folder
      // itself.
      final base = p.basename(e.path).replaceAll(RegExp(r'[ .]+$'), '');
      return base.isNotEmpty && p.isWithin(mangaDir.path, e.path);
    }).toList();
  }

  void updateTrackChapterRead(dynamic ref) {
    if (!(ref is WidgetRef || ref is Ref || ref is ProviderContainer)) return;
    final updateProgressAfterReading = ref.read(
      updateProgressAfterReadingStateProvider,
    );
    // An extra doesn't advance progress through the series.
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
      if (service == null ||
          chapterNumber <= (track.lastChapterRead ?? 0) ||
          track.status == TrackStatus.completed) {
        continue;
      }
      advanceTrack(
        track,
        manga.itemType,
        DateTime.now().millisecondsSinceEpoch,
        to: chapterNumber,
      );
      // Not on this ref: the reader or player it may belong to can close
      // before the tracker answers.
      ref.read(trackerSyncProvider.notifier).update(track, manga.itemType);
    }
  }
}
