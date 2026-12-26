import 'dart:async';
import 'dart:io';

import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/downloads/providers/chapter_download.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_playlist.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/skip_show.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:path/path.dart' as p;

/// An episode's video, a file or a stream, with what plays along: the sound
/// kept apart from it, subtitles, comments and skip times.
class EpisodeDownload extends ChapterDownload {
  EpisodeDownload(
    super.ref,
    super.place, {
    required super.shouldStop,
    required super.stopped,
  });

  late Video _video;

  /// The separate sound track that is watched, saved beside the video.
  Track? _sound;

  /// Set where the video is a stream rather than a file.
  M3u8Downloader? _stream;

  File get _file =>
      File(p.join(place.mangaDirectory.path, '${place.name}.mp4'));

  @override
  Future<void> prepare() async {
    final value = await ref.read(getVideoListProvider(episode: chapter).future);
    final choice = VideoDownloadChoice.fromIndex(
      settingsRepository.current.downloadVideoQuality,
    );
    // The dub or sub one watches, where one of those can be downloaded.
    final watched = videosInLanguageOf(
      value.$1,
      pickedQualityOf?.call(chapter.mangaId),
    );
    Track? soundOf(Video video) =>
        watchedAudioOf?.call(chapter.mangaId, video.audios ?? const []);
    var video =
        chooseVideoToDownload([
          for (final v in watched)
            if (soundOf(v) != null) v,
        ], choice) ??
        chooseVideoToDownload(watched, choice) ??
        chooseVideoToDownload(value.$1, choice);
    var isFile = video != null && isDirectVideo(video);
    if (video == null) {
      Future<bool?> ask(Video v) async {
        final request = await requestOf(
          v.url.trim(),
          v.headers ?? {},
          fileName: '',
        );
        return M3u8Downloader.answersWithPlaylist(
          request.url,
          request.headers!,
        );
      }

      final asked =
          await askVideoToDownload(watched, choice, ask) ??
          await askVideoToDownload(
            [
              for (final v in value.$1)
                if (!watched.contains(v)) v,
            ],
            choice,
            ask,
          );
      video = asked?.$1;
      isFile = asked?.$2 == false;
    }
    if (video == null) {
      throw localizedMessage((l10n) => l10n.download_no_video);
    }
    _video = video;
    // Where none was picked, the one the player would start with: the video
    // may have no sound of its own.
    _sound =
        soundOf(video) ??
        startingAudioOf?.call(chapter.mangaId, video.audios ?? const []);
    if (ref.read(enableAniSkipStateProvider)) {
      unawaited(
        keepSkipTimes(chapter, webInfo: ref.read(webEpisodeInfoStateProvider)),
      );
    }
    if (ref.read(danmakuOptionsStateProvider).download) {
      unawaited(
        danmakuToKeep(
          chapter,
          ref.read(androidProxyServerStateProvider),
          ref.read(danmakuSearchFactoryProvider),
        ).then((found) async {
          if (found.failed) {
            await downloadRepository.change(
              chapter.id!,
              (record) => record.commentsMissing = true,
            );
          }
          await saveDanmaku(found.comments, place.mangaDirectory, place.name);
        }),
      );
    }
    if (isFile) return;
    _stream = M3u8Downloader(
      m3u8Url: video.url,
      downloadDir: place.chapterDirectory.path,
      headers: video.headers ?? {},
      subtitles: video.subtitles,
      fileName: _file.path,
      chapter: chapter,
      smallestVariant: choice == VideoDownloadChoice.smallest,
      shouldStop: shouldStop,
    );
  }

  @override
  Future<bool> fetch() async {
    var sound = _sound;
    // A stream may keep its sound in renditions, apart from the picture.
    var rendition = false;
    if (sound == null && _stream != null) {
      sound = _soundRendition(
        chapter.mangaId,
        await _stream!.soundRenditions(),
      );
      rendition = sound != null;
    }
    if (sound case final track?) {
      if (rendition || isHlsUrl(track.file ?? '')) {
        _stream?.separateSound = true;
      }
      await _saveSound(
        track,
        playlist: rendition || isHlsUrl(track.file ?? ''),
      );
      // It may have been the last to come before a pause or a cancel.
      if (await stopped()) return false;
    }
    if (_stream case final stream?) {
      await stream.download(report);
      await written;
    } else {
      await _fetchFile();
    }
    final folder = place.chapterDirectory;
    if (await folder.exists() && await folder.list().isEmpty) {
      await folder.delete();
    }
    return true;
  }

  Future<void> _fetchFile() async {
    final file = _file;
    // What a failed attempt left under the video's name would count as done.
    if (!(downloadRepository.getById(chapter.id!)?.isDownload ?? false) &&
        file.existsSync()) {
      try {
        file.deleteSync();
      } catch (_) {}
    }
    final missing = <PageUrl>[];
    if (!await file.exists()) {
      await keepOutOfGallery();
      missing.add(
        await requestOf(
          _video.url.trim(),
          _video.headers ?? {},
          fileName: file.path,
        ),
      );
    }
    if (missing.isEmpty) {
      await finish();
    } else {
      await fetchFiles(
        missing,
        subtitles: _video.subtitles,
        subtitleHeaders: _video.headers,
      );
    }
  }

  /// A failure fails the download: the video alone would be silent or in
  /// another language.
  Future<void> _saveSound(Track track, {required bool playlist}) async {
    final directory = Directory(
      p.join(place.mangaDirectory.path, downloadedSoundFolder(place.name)),
    );
    final url = track.file?.trim() ?? '';
    final file = File(
      p.join(directory.path, soundTrackFileName(track, playlist: playlist)),
    );
    if (!url.startsWith('http') && !url.startsWith('data:')) return;
    if (await file.exists()) return;
    await directory.create(recursive: true);
    final headers = _video.headers ?? {};
    if (playlist) {
      final downloader = M3u8Downloader(
        m3u8Url: url,
        downloadDir: directory.path,
        headers: headers,
        subtitles: null,
        fileName: file.path,
        chapter: chapter,
        shouldStop: shouldStop,
      )..separateSound = true;
      await downloader.download((_) {});
      return;
    }
    await MDownloader(
      chapter: chapter,
      pageUrls: [await requestOf(url, headers, fileName: file.path)],
      subtitles: null,
      subDownloadDir: null,
      shouldStop: shouldStop,
    ).download((_) {});
  }
}

/// The sound to save beside a stream; null where it is in the picture.
Track? _soundRendition(int? seriesId, List<M3u8Sound> renditions) {
  if (renditions.isEmpty) return null;
  M3u8Sound? watched(String? Function(M3u8Sound) named) {
    final tracks = [for (final r in renditions) Track(label: named(r))];
    final track = watchedAudioOf?.call(seriesId, tracks);
    return track == null ? null : renditions[tracks.indexOf(track)];
  }

  final sound =
      watched((r) => r.name) ??
      watched((r) => r.language) ??
      renditions.firstWhere((r) => r.isDefault, orElse: () => renditions.first);
  return sound.url == null ? null : Track(label: sound.name, file: sound.url);
}
