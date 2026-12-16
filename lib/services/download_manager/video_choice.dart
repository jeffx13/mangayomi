import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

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

bool _isHls(Video v) => [
  v.originalUrl,
  v.url,
].any((u) => u.endsWith('.m3u8') || u.endsWith('.m3u'));

/// Whether [video] is a file to fetch as it is, not a playlist.
bool isDirectVideo(Video video) =>
    video.originalUrl.isMediaVideo() || video.url.isMediaVideo();

/// The video a download takes from [videos], or null when none is a direct
/// file or an HLS playlist.
///
/// [VideoDownloadChoice.first] keeps the source's order, a direct file before
/// a playlist. The others go by the height the label names; labels that name
/// none come after those that do, and at equal height a direct file comes
/// before a playlist, then the source's order.
Video? chooseVideoToDownload(List<Video> videos, VideoDownloadChoice choice) {
  final usable = [
    for (final v in videos)
      if (isDirectVideo(v) || _isHls(v)) v,
  ];
  if (usable.isEmpty) return null;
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
