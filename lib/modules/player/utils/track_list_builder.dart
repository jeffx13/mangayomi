import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:media_kit/media_kit.dart';

/// A row of a TV's quality, subtitle or audio list.
typedef TrackOption = ({String label, bool selected, VoidCallback onTap});

/// The video, subtitle and audio lists the sheet and the TV panel show.
List<VideoPrefs> buildVideoQualityOptions({
  required Player player,
  required List<vid.Video> videos,
  required bool isLocal,
}) {
  final videoQuality = player.state.tracks.video
      .where((element) => element.w != null && element.h != null && isLocal)
      .toList()
      .map((e) => VideoPrefs(videoTrack: e, isLocal: true))
      .toList();

  if (videos.isNotEmpty && !isLocal) {
    for (var video in videos) {
      videoQuality.add(
        VideoPrefs(
          videoTrack: VideoTrack(video.url, video.quality, video.quality),
          headers: video.headers,
          isLocal: false,
        ),
      );
    }
  }
  return videoQuality;
}

/// The names mpv lists an added file under: it keeps the ones it was added
/// with, which tell it from the stream's own tracks.
(String, String) _addedAs(String? label) =>
    (label ?? 'external', label ?? 'auto');

/// The stream's own subtitles and those of [video], the one playing.
List<VideoPrefs> buildUniqueSubtitleOptions({
  required Player player,
  required vid.Video video,
  required bool isLocal,
}) {
  final files = video.subtitles ?? const <vid.Track>[];
  final added = {for (final sub in files) _addedAs(sub.label)};
  List<VideoPrefs> videoSubtitle = player.state.tracks.subtitle
      .where((e) => e.id != 'auto' && e.id != 'no')
      .where((e) => !added.contains((e.title, e.language)))
      .map((e) => VideoPrefs(isLocal: true, subtitle: e))
      .toList();

  for (final sub in files) {
    final file = sub.file!;
    final label = sub.label;
    videoSubtitle.add(
      VideoPrefs(
        isLocal: isLocal,
        subtitle: (file.startsWith("http") || file.startsWith("file"))
            ? SubtitleTrack.uri(file, title: label, language: label)
            : SubtitleTrack.data(file, title: label, language: label),
      ),
    );
  }

  videoSubtitle = videoSubtitle
      .map((e) {
        final label = subtitleTrackLabel(e.subtitle);
        e.title = (label.isNotEmpty && label != 'None')
            ? label
            : (e.subtitle?.title ??
                  e.subtitle?.language ??
                  e.subtitle?.channels ??
                  (e.subtitle?.id != 'auto' && e.subtitle?.id != 'no'
                      ? e.subtitle?.id
                      : null) ??
                  "");
        return e;
      })
      .toList()
      .where((element) => element.title!.isNotEmpty)
      .toList();

  final seen = <String>{};
  final uniqueSubtitle = <VideoPrefs>[];
  for (var element in videoSubtitle) {
    final key = element.subtitle?.id ?? element.title ?? '';
    if (key.isNotEmpty && seen.add(key)) {
      uniqueSubtitle.add(element);
    }
  }
  uniqueSubtitle.sort((a, b) => (a.title ?? '').compareTo(b.title ?? ''));
  uniqueSubtitle.insert(
    0,
    VideoPrefs(isLocal: false, subtitle: SubtitleTrack.no()),
  );
  return uniqueSubtitle;
}

List<VideoPrefs> buildUniqueAudioOptions({
  required Player player,
  required vid.Video video,
  String Function(int number)? numbered,
}) {
  final files = video.audios ?? const <vid.Track>[];
  final added = {for (final audio in files) _addedAs(audio.label)};
  List<VideoPrefs> videoAudio = player.state.tracks.audio
      .where((e) => e.id != 'auto' && e.id != 'no')
      .where((e) => !added.contains((e.title, e.language)))
      .map((e) => VideoPrefs(isLocal: true, audio: e))
      .toList();

  for (final audio in files) {
    videoAudio.add(
      VideoPrefs(
        isLocal: false,
        audio: AudioTrack.uri(
          audio.file!,
          title: audio.label,
          language: audio.label,
        ),
      ),
    );
  }

  final tracks = [for (final e in videoAudio) e.audio!];
  videoAudio = videoAudio
      .map((e) {
        final label = audioTrackLabel(
          e.audio,
          tracks: tracks,
          numbered: numbered,
        );
        e.title = (label.isNotEmpty && label != 'None')
            ? label
            : (e.audio?.title ??
                  e.audio?.language ??
                  e.audio?.channels ??
                  (e.audio?.id != 'auto' && e.audio?.id != 'no'
                      ? e.audio?.id
                      : null) ??
                  "");
        return e;
      })
      .toList()
      .where((element) => element.title!.isNotEmpty)
      .toList();

  final seen = <String>{};
  final uniqueAudio = <VideoPrefs>[];
  for (var element in videoAudio) {
    final key = element.audio?.id ?? element.title ?? '';
    if (key.isNotEmpty && seen.add(key)) {
      uniqueAudio.add(element);
    }
  }
  uniqueAudio.sort((a, b) => (a.title ?? '').compareTo(b.title ?? ''));
  uniqueAudio.insert(0, VideoPrefs(isLocal: false, audio: AudioTrack.no()));
  return uniqueAudio;
}
