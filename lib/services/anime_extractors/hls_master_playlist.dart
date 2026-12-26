import 'package:mangayomi/services/download_manager/m3u8/m3u8_playlist.dart';

class HlsVariant {
  const HlsVariant(this.url, this.quality);

  final String url;

  /// "720p" from RESOLUTION, else "1200kbps" from BANDWIDTH, else "Auto".
  final String quality;
}

final _segments = RegExp(
  r'^\s*#(EXTINF|EXT-X-TARGETDURATION)',
  multiLine: true,
);

/// A media playlist gives one entry, [base] itself; anything else gives none.
List<HlsVariant> parseMasterPlaylist(String body, Uri base) {
  final variants = [
    for (final v in m3u8Variants('$base', body))
      HlsVariant(
        v.url,
        v.height != null
            ? '${v.height}p'
            : v.bandwidth != null
            ? '${v.bandwidth! ~/ 1000}kbps'
            : 'Auto',
      ),
  ];
  return variants.isEmpty && _segments.hasMatch(body)
      ? [HlsVariant('$base', 'Auto')]
      : variants;
}
