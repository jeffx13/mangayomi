/// The archive entry in [names] that an `<img src>` of a chapter points at,
/// or null. The src is relative to its chapter, which the reader doesn't
/// know, so the match is on the whole path below any leading `./` and `../`,
/// never on the file name alone.
String? matchEpubImage(Iterable<String> names, String src) {
  var path = src.split('#').first.split('?').first.replaceAll('\\', '/');
  try {
    path = Uri.decodeFull(path);
  } on FormatException {
    // Not percent-encoded after all.
  }
  path = path.replaceFirst(RegExp(r'^(\.{1,2}/|/)+'), '');
  if (path.isEmpty) return null;
  for (final fold in [false, true]) {
    final tail = fold ? path.toLowerCase() : path;
    for (final name in names) {
      final entry = fold ? name.toLowerCase() : name;
      if (entry == tail || entry.endsWith('/$tail')) return name;
    }
  }
  return null;
}
