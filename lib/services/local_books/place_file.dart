import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

String _withoutPrivate(String path) =>
    path.startsWith('/private/') ? path.substring('/private'.length) : path;

/// Whether [path] lies in one of [roots], whichever way iOS spells /private.
bool isWithinAny(String path, Iterable<String> roots) {
  final file = _withoutPrivate(path);
  return roots.any((root) => p.isWithin(_withoutPrivate(root), file));
}

/// Puts [source] into [dir] under its own name, numbered if another file
/// has it ("Book (2).epub"). The same book, with the same name and bytes,
/// is not added again: [existed] says the file was already there. A file in
/// [notDownloaded] (iCloud Drive keeps it off the device) can't be compared:
/// its name is taken, and it is never overwritten. A [temporary] source is
/// moved or removed; anything else is copied.
Future<({String path, bool existed})> placeFile(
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
    final offloaded =
        notDownloaded.contains(target) ||
        await File(p.join(dir, '.${p.basename(target)}.icloud')).exists();
    if (!offloaded && !await there.exists()) break;
    if (!offloaded &&
        await there.length() == size &&
        await _sameBytes(source, target)) {
      if (temporary) await _remove(source);
      return (path: target, existed: true);
    }
    target = p.join(dir, '$name ($n)$extension');
  }
  if (temporary) {
    try {
      await File(source).rename(target);
      return (path: target, existed: false);
    } on FileSystemException {
      // Another volume, like iCloud Drive: copied below.
    }
  }
  await File(source).copy(target);
  if (temporary) await _remove(source);
  return (path: target, existed: false);
}

/// Whether [other] is [source] again: the same bytes, or, for a file iCloud
/// Drive keeps off the device, of [offDeviceSize], the same size.
Future<bool> sameFile(String source, String other, {int? offDeviceSize}) async {
  final size = await File(source).length();
  if (offDeviceSize != null) return offDeviceSize == size;
  final there = File(other);
  return await there.exists() &&
      await there.length() == size &&
      await _sameBytes(source, other);
}

/// Whether the two files, of one size, hold the same bytes.
Future<bool> _sameBytes(String a, String b) async {
  final left = StreamIterator(File(a).openRead());
  final right = StreamIterator(File(b).openRead());
  try {
    var l = <int>[];
    var r = <int>[];
    while (true) {
      if (l.isEmpty && await left.moveNext()) l = left.current;
      if (r.isEmpty && await right.moveNext()) r = right.current;
      if (l.isEmpty || r.isEmpty) return l.isEmpty && r.isEmpty;
      // The two streams cut their chunks differently.
      final n = min(l.length, r.length);
      for (var i = 0; i < n; i++) {
        if (l[i] != r[i]) return false;
      }
      l = l.sublist(n);
      r = r.sublist(n);
    }
  } finally {
    await left.cancel();
    await right.cancel();
  }
}

Future<void> _remove(String path) async {
  try {
    await File(path).delete();
  } catch (_) {}
}
