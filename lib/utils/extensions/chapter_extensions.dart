import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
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
    final names = downloadNames(this);
    for (final dir in await downloadDirectories(this)) {
      for (final entity in await downloadedEntitiesIn(dir, names: names)) {
        final name = p.basename(entity.path);
        if (name.endsWith('.part') ||
            name.endsWith('.part.meta') ||
            name.startsWith('.tmp_hls_') ||
            name.endsWith('.danmaku.json') ||
            name.endsWith('_subtitles') ||
            name.endsWith(soundFolderSuffix)) {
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

  /// Not while the downloads folder is out of reach: the files may be there.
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
    final names = downloadNames(this);
    return [
      for (final dir in await downloadDirectories(this))
        ...await downloadedEntitiesIn(dir, names: names),
    ];
  }

  Future<void> deleteDownloadedEntities(List<FileSystemEntity> entities) async {
    for (final entity in entities) {
      try {
        if (entity.existsSync()) entity.deleteSync(recursive: true);
      } catch (_) {}
    }
  }

  /// Its archive, video, comments, subtitles and page folder; never [mangaDir]
  /// or anything outside.
  Future<List<FileSystemEntity>> downloadedEntitiesIn(
    Directory mangaDir, {
    DownloadNames? names,
  }) async {
    final segments = await m3u8TempDirectoriesOf(mangaDir, id);
    names ??= downloadNames(this);
    return [
      for (final name in names.files) File(p.join(mangaDir.path, name)),
      for (final name in names.folders) Directory(p.join(mangaDir.path, name)),
      ...segments,
    ].where((e) {
      // Windows drops trailing dots and spaces, so "..." matched the folder
      // itself.
      final base = p.basename(e.path).replaceAll(RegExp(r'[ .]+$'), '');
      return base.isNotEmpty && p.isWithin(mangaDir.path, e.path);
    }).toList();
  }

  /// What follows a chapter finished: of a title opened from another source it
  /// counts for the library's, which is marked and whose trackers are told.
  void updateTrackChapterRead(dynamic ref) {
    if (!(ref is WidgetRef || ref is Ref || ref is ProviderContainer)) return;
    // As it is now: an open player's copy is from before it was lined up.
    final own = manga.value!;
    final opened = mangaRepository.findById(own.id!) ?? own;
    final library = mangaRepository.stoodFor(opened);
    if (library == null) return _tellTrackers(ref, opened);

    final same = ChapterRecognition().sameAs(
      this,
      opened.name ?? '',
      library.name ?? '',
      chapterRepository.getAllByMangaId(library.id!),
      seasons: library.itemType == ItemType.anime,
    );
    // Not there yet: a later load marks it, the trackers hear of it now.
    if (same.isEmpty) return _tellTrackers(ref, library);
    final unread = [
      for (final c in same)
        if (!(c.isRead ?? false)) c,
    ];
    if (unread.isEmpty) return;
    unawaited(chapterRepository.markRead([for (final c in unread) c.id!]));
    (unread.first..manga.value = library)._tellTrackers(ref, library);
  }

  void _tellTrackers(dynamic ref, Manga manga) {
    final updateProgressAfterReading = ref.read(
      updateProgressAfterReadingStateProvider,
    );
    // An extra doesn't advance progress through the series.
    if (!updateProgressAfterReading || (isExtra ?? false)) return;
    final tracks = [
      for (final track in trackRepository.getAllByMangaIdItemType(
        manga.id!,
        manga.itemType,
      ))
        if (tracksKind(track.syncId!, manga.itemType) &&
            trackRepository.findPreferenceBySyncId(track.syncId) != null)
          track,
    ];
    if (tracks.isEmpty) return;
    // Not on this ref: the reader or player it may belong to can close before
    // the tracker answers.
    final TrackerSync sync = ref.read(trackerSyncProvider.notifier);
    final seasons = TitleSeasons.of(manga);
    final listed = {
      for (final track in tracks)
        if (seasons.listedFor(track) != null) track.syncId!,
    };
    if (listed.isNotEmpty) {
      final TrackerLinks links = ref.read(trackerLinksProvider);
      unawaited(links.watched(manga, this, seasons, listed));
      tracks.removeWhere((track) => listed.contains(track.syncId));
    }
    final season = seasons.seasonOf(this);
    // The trackers that have an entry for this season which is linked.
    final ofSeason = {
      for (final track in tracks)
        if (season != null && track.season == season) track.syncId,
    };
    for (final track in tracks) {
      if (track.season == null && ofSeason.contains(track.syncId)) continue;
      final at = seasons.numberOn(track, this);
      if (at != null) {
        unawaited(sync.advance(track, manga.itemType, to: at.toInt()));
      }
    }

    // A season that has no entry linked sends nothing; its entry is offered.
    if (!seasons.all.skip(1).contains(season)) return;
    final without = {
      for (final track in tracks)
        if (!countsAllSeasons(track) && !ofSeason.contains(track.syncId))
          track.syncId!,
    };
    if (without.isNotEmpty) {
      ref
          .read(trackerLinksProvider)
          .offerSeason(manga, season!, without.toList()..sort());
    }
  }
}
