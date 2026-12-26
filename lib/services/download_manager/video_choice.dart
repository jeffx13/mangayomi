import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:path/path.dart' as p;

/// Which of an episode's videos a download takes. The index is what the
/// setting stores.
enum VideoDownloadChoice {
  /// What the source lists first, a direct file before a playlist.
  first,
  best,
  smallest;

  static VideoDownloadChoice fromIndex(int? index) =>
      index != null && index >= 0 && index < values.length
      ? values[index]
      : first;
}

/// What a quality label says of the language: "sub" or "dub" in its group.
final languageMark = RegExp(r'\b(?:soft|hard)?(sub|dub)(?:bed)?\b');

/// What a quality label says of the sound, as far as it says it: whether it is
/// dubbed, and the language spoken.
typedef _Sound = ({bool? dubbed, String? language});

final _dubbed = RegExp(r'\bdub(?:bed)?\b|配音|中配|[国國台臺粤粵英韩韓]配');
final _original = RegExp(
  r'\b(?:soft|hard)?sub(?:bed|s|titled?|titles)?\b|原[声聲版]|中字|字幕',
);

/// A language named before "sub" is that of the subtitles.
final _subtitleLanguage = RegExp(
  r'\b(?!dub(?:bed)?\b)[a-z]+[\s_-]*(?=(?:soft|hard)?sub(?:bed|s|titled?|titles)?\b)',
);

final _spoken = {
  'chinese': RegExp(r'\b(?:chinese|mandarin)\b|国语|國語|普通[话話]|中文配音|[中国國台臺]配'),
  'cantonese': RegExp(r'\bcantonese\b|[粤粵][语語配]'),
  'japanese': RegExp(r'\bjapanese\b|日[语語]|日文配音|日配'),
  'english': RegExp(r'\benglish\b|英[语語配]'),
  'korean': RegExp(r'\bkorean\b|[韩韓][语語配]'),
  for (final name in const [
    'arabic',
    'french',
    'german',
    'hindi',
    'indonesian',
    'italian',
    'portuguese',
    'russian',
    'spanish',
    'thai',
    'vietnamese',
  ])
    name: RegExp('\\b$name\\b'),
};

_Sound _soundOf(String label) {
  final text = label.toLowerCase().replaceAll(_subtitleLanguage, ' ');
  return (
    dubbed: _dubbed.hasMatch(text)
        ? true
        : _original.hasMatch(text)
        ? false
        : null,
    language: _spoken.entries
        .where((e) => e.value.hasMatch(text))
        .firstOrNull
        ?.key,
  );
}

/// The quality picked while watching the series [seriesId], wired up at start.
String? Function(int? seriesId)? pickedQualityOf;

/// The one of a video's separate sound [tracks] picked while watching the
/// series [seriesId], wired up at start.
Track? Function(int? seriesId, List<Track> tracks)? watchedAudioOf;

/// The one of them a player of that series starts with, wired up at start.
Track? Function(int? seriesId, List<Track> tracks)? startingAudioOf;

/// Those of [videos] that sound like the one named [picked], dubbed or not and
/// in its language; all of them where [picked] says neither, or none does.
List<Video> videosInLanguageOf(List<Video> videos, String? picked) {
  final heard = _soundOf(picked ?? '');
  if (heard == (dubbed: null, language: null)) return videos;
  var same = [
    for (final video in videos)
      if (_soundOf(video.quality) == heard) video,
  ];
  // Sources say more or less of it: the language decides where both name one.
  if (same.isEmpty) {
    same = [
      for (final video in videos)
        if (_soundOf(video.quality) case final other
            when heard.language != null && other.language != null
                ? heard.language == other.language
                : heard.dubbed != null && heard.dubbed == other.dubbed)
          video,
    ];
  }
  return same.isEmpty ? videos : same;
}

final _size = RegExp(r'(?<!\d)\d{3,4}\s*[x×*]\s*(\d{3,4})(?!\d)');
final _progressive = RegExp(r'(?<!\d)(\d{3,4})\s*p(?![a-z])');
final _kilo = RegExp(r'(?<![a-z0-9])([248])\s*k(?![a-z0-9])');
const _kiloHeights = {'2': 1440, '4': 2160, '8': 4320};
const _namedHeights = {'蓝光': 1080, '超清': 720, '高清': 480, '标清': 360, '流畅': 240};

/// The height in pixels a quality [label] names ("1080p", "Server A - 720P",
/// "1920x1080", "4K", "蓝光"), or null when it names none.
int? qualityHeight(String label) {
  final text = label.toLowerCase();
  final size = _size.firstMatch(text)?.group(1);
  if (size != null) return int.parse(size);
  final progressive = _progressive.firstMatch(text)?.group(1);
  if (progressive != null) return int.parse(progressive);
  final kilo = _kilo.firstMatch(text)?.group(1);
  if (kilo != null) return _kiloHeights[kilo];
  for (final entry in _namedHeights.entries) {
    if (text.contains(entry.key)) return entry.value;
  }
  return null;
}

// By the path too, as a signed link ends in a token.
bool isHlsUrl(String url) =>
    _isDataPlaylist(url) ||
    [
      url,
      Uri.tryParse(url)?.path ?? url,
    ].any((u) => u.endsWith('.m3u8') || u.endsWith('.m3u'));

bool _isDataPlaylist(String url) =>
    url.startsWith('data:') &&
    url.split(',').first.toLowerCase().contains('mpegurl');

bool _isHls(Video v) => isHlsUrl(v.originalUrl) || isHlsUrl(v.url);

/// The file a source's separate sound [track] is saved as, named by its label,
/// which the player reads back; a [playlist]'s segments are joined into a .ts.
String soundTrackFileName(Track track, {required bool playlist}) {
  final label = (track.label ?? '').replaceForbiddenCharacters('_').trim();
  final url = track.file ?? '';
  final own = p.url.extension(Uri.tryParse(url)?.path ?? url);
  final extension = playlist
      ? '.ts'
      : RegExp(r'^\.[a-zA-Z0-9]{2,4}$').hasMatch(own)
      ? own
      : '.m4a';
  return '${label.isEmpty ? 'audio' : label}$extension';
}

/// Whether [video] is a file to fetch as it is, not a playlist.
bool isDirectVideo(Video video) =>
    video.originalUrl.isMediaVideo() || video.url.isMediaVideo();

/// By the height in the label; at equal height a file before a playlist, then
/// the source's order.
Video? chooseVideoToDownload(List<Video> videos, VideoDownloadChoice choice) {
  final usable = [
    for (final v in videos)
      if (isDirectVideo(v) || _isHls(v)) v,
  ];
  return usable.isEmpty ? null : _chosen(usable, choice);
}

/// Where no address says what it is by its ending, each is asked in the order
/// of the choice: [ask] is true for a playlist, false for a video file and null
/// for neither.
Future<(Video, bool)?> askVideoToDownload(
  List<Video> videos,
  VideoDownloadChoice choice,
  Future<bool?> Function(Video video) ask,
) async {
  final rest = [
    for (final v in videos)
      if (v.url.startsWith('http')) v,
  ];
  while (rest.isNotEmpty) {
    final video = _chosen(rest, choice);
    final playlist = await ask(video);
    if (playlist != null) return (video, playlist);
    rest.remove(video);
  }
  return null;
}

Video _chosen(List<Video> usable, VideoDownloadChoice choice) {
  if (choice == VideoDownloadChoice.first) {
    return usable.firstWhere(isDirectVideo, orElse: () => usable.first);
  }
  final sign = choice == VideoDownloadChoice.best ? -1 : 1;
  var chosen = usable.first;
  for (final v in usable.skip(1)) {
    final a = qualityHeight(v.quality);
    final b = qualityHeight(chosen.quality);
    final int order;
    if (a == null || b == null) {
      order = a == b ? 0 : (a == null ? 1 : -1);
    } else {
      order = a == b ? 0 : sign * a.compareTo(b);
    }
    final direct = isDirectVideo(v) && !isDirectVideo(chosen);
    if (order < 0 || (order == 0 && direct)) chosen = v;
  }
  return chosen;
}
