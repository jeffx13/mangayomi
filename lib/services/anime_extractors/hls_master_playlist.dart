class HlsVariant {
  const HlsVariant(this.url, this.quality);

  final String url;

  /// "720p" from RESOLUTION, else "1200kbps" from BANDWIDTH, else "Auto".
  final String quality;
}

final _resolution = RegExp(r'RESOLUTION=\d+x(\d+)');
final _bandwidth = RegExp(r'(?<![-\w])BANDWIDTH=(\d+)');

/// The variants of an HLS master playlist, each URL resolved against [base].
/// A media playlist gives one entry for [base] itself; any other body (an
/// error page, an empty response) gives none.
List<HlsVariant> parseMasterPlaylist(String body, Uri base) {
  final lines = body.split(RegExp(r'\r\n|\n|\r')).map((l) => l.trim()).toList();
  final variants = <HlsVariant>[];
  for (var i = 0; i < lines.length; i++) {
    final attrs = lines[i];
    if (!attrs.startsWith('#EXT-X-STREAM-INF')) continue;
    final uri = lines
        .skip(i + 1)
        .firstWhere(
          (l) => l.isNotEmpty && !l.startsWith('#'),
          orElse: () => '',
        );
    if (uri.isEmpty) continue;
    final height = _resolution.firstMatch(attrs)?.group(1);
    final bandwidth = int.tryParse(
      _bandwidth.firstMatch(attrs)?.group(1) ?? '',
    );
    variants.add(
      HlsVariant(
        base.resolve(uri).toString(),
        height != null
            ? '${height}p'
            : bandwidth != null
            ? '${bandwidth ~/ 1000}kbps'
            : 'Auto',
      ),
    );
  }
  if (variants.isEmpty &&
      lines.any(
        (l) => l.startsWith('#EXTINF') || l.startsWith('#EXT-X-TARGETDURATION'),
      )) {
    return [HlsVariant(base.toString(), 'Auto')];
  }
  return variants;
}
