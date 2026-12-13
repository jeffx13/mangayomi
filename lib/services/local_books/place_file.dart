import 'dart:io';

import 'package:path/path.dart' as p;

String _withoutPrivate(String path) =>
    path.startsWith('/private/') ? path.substring('/private'.length) : path;

/// Whether [path] lies in one of [roots], whichever way iOS spells /private.
bool isWithinAny(String path, Iterable<String> roots) {
  final file = _withoutPrivate(path);
  return roots.any((root) => p.isWithin(_withoutPrivate(root), file));
}

/// Puts [source] into [dir] under its own name, numbered if another file
/// has it ("Book 2.epub"). A file there with the same name and size, or one
/// in [notDownloaded] (iCloud Drive keeps it off the device), counts as the
/// same file. A [temporary] source is moved or removed; anything else is
/// copied.
Future<String> placeFile(
  String source,
  String dir, {
  required bool temporary,
  required Set<String> notDownloaded,
}) async {
  final name = p.basenameWithoutExtension(source);
  final extension = p.extension(source);
  final size = await File(source).length();
  var target = p.join(dir, '$name$extension');
  for (var n = 2; ; n++) {
    final there = File(target);
    final same =
        notDownloaded.contains(target) ||
        (await there.exists() && await there.length() == size);
    if (same) {
      if (temporary) await _remove(source);
      return target;
    }
    if (!await there.exists()) break;
    target = p.join(dir, '$name $n$extension');
  }
  if (temporary) {
    try {
      await File(source).rename(target);
      return target;
    } on FileSystemException {
      // Another volume, like iCloud Drive: copied below.
    }
  }
  await File(source).copy(target);
  if (temporary) await _remove(source);
  return target;
}

Future<void> _remove(String path) async {
  try {
    await File(path).delete();
  } catch (_) {}
}
