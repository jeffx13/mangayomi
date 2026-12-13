/// Which imported files belong together. Pure Dart, so the importer and the
/// tests share it.
library;

final _extension = RegExp(
  r'\.(epub|mobi|azw3|azw|fb2|fbz|cbz|cbt|zip|tar|mp4|mov|avi|flv|wmv|mpeg|mkv)$',
  caseSensitive: false,
);
final _groups = RegExp(r'\([^)]*\)|\[[^\]]*\]');
final _volumeWords = RegExp(
  r'(?:\b(?:vol(?:ume)?|v|book|bk|part|pt|no|ch(?:apter)?|#)\.?\s*)\d+(?:\.\d+)?',
  caseSensitive: false,
);
final _cjkVolume = RegExp(r'第\s*\d+\s*[巻卷册冊話话部集]|[巻卷册冊]\s*\d+');
final _trailingNumber = RegExp(r'[\s_.\-]+\d+(?:\.\d+)?$');
final _edges = RegExp(r'^[\s_.\-:,]+|[\s_.\-:,]+$');

/// [name] without its extension, bracketed tags and volume or number tokens.
String _stem(String name) {
  var stem = name.replaceFirst(_extension, '');
  stem = stem
      .replaceAll(_groups, ' ')
      .replaceAll(_cjkVolume, ' ')
      .replaceAll(_volumeWords, ' ');
  stem = stem.replaceAll(RegExp(r'\s+'), ' ').replaceAll(_edges, '');
  return stem.replaceAll(_trailingNumber, '').replaceAll(_edges, '');
}

/// The title that file [names] are volumes of, when they all read the same
/// once volume and number tokens are removed ("Title v01", "Title v02");
/// null when they are different books, or there is only one.
String? seriesOf(List<String> names) {
  if (names.length < 2) return null;
  final stems = [for (final name in names) _stem(name)];
  final first = stems.first;
  if (first.isEmpty) return null;
  final same = stems.every((s) => s.toLowerCase() == first.toLowerCase());
  return same ? first : null;
}

/// [name] as a folder name: without the characters a file system refuses.
String fileSafeName(String name) {
  final safe = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
  return safe.isEmpty ? '_' : safe;
}
