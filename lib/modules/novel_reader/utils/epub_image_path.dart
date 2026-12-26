/// The entry an `<img src>` points at, by its whole path below any `./` and
/// `../`, never the name alone: the chapter it is relative to is unknown.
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
