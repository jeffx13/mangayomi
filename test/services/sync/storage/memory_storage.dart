import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';

/// Files in a map, as a storage several devices share.
class MemoryStorage implements SyncStorage {
  final files = <String, Uint8List>{};

  /// What was asked, such as `list sync` or `write sync/a.part`.
  final asked = <String>[];

  /// No request gets through.
  var down = false;

  /// Writes are refused as when the storage is full.
  var full = false;

  /// What it says to the file at a path, null where it takes it.
  StorageRefused? Function(String path)? refuse;

  var _clock = DateTime(2026);
  final _written = <String, DateTime>{};

  void _ask(String what) {
    if (down) throw SyncHostUnreachable('down');
    asked.add(what);
  }

  /// The names of the finished files.
  List<String> get names => [
    for (final path in files.keys)
      if (!path.endsWith('.part')) path.split('/').last,
  ]..sort();

  @override
  Future<List<StorageFile>> list(String folder) async {
    _ask('list $folder');
    return [
      for (final MapEntry(key: path, value: bytes) in files.entries)
        if (path.startsWith('$folder/') &&
            !path.substring(folder.length + 1).contains('/'))
          StorageFile(
            path.substring(folder.length + 1),
            size: bytes.length,
            modified: _written[path],
          ),
    ];
  }

  @override
  Future<Uint8List> read(String path) async {
    _ask('read $path');
    return files[path] ??
        (throw const StorageRefused(StorageProblem.notFound, 404));
  }

  @override
  Future<void> write(String path, Uint8List bytes) async {
    _ask('write $path');
    if (full) throw const StorageRefused(StorageProblem.full, 507);
    if (refuse?.call(path) case final refused?) throw refused;
    files[path] = bytes;
    _written[path] = _clock = _clock.add(const Duration(seconds: 1));
  }

  @override
  Future<void> move(String from, String to) async {
    _ask('move $from');
    files[to] = files.remove(from)!;
    _written[to] = _written.remove(from)!;
  }

  @override
  Future<void> delete(String path) async {
    _ask('delete $path');
    files.remove(path);
  }

  @override
  Future<List<StorageFile>> listAll(String folder) async {
    _ask('listAll $folder');
    return [
      for (final MapEntry(key: path, value: bytes) in files.entries)
        if (path.startsWith('$folder/'))
          StorageFile(path.substring(folder.length + 1), size: bytes.length),
    ];
  }

  @override
  Future<void> upload(String path, File from) =>
      write(path, from.readAsBytesSync());

  @override
  Future<void> download(
    String path,
    File to, {
    void Function(int got, int? total)? onProgress,
    Future<void>? cancel,
  }) async {
    final bytes = await read(path);
    await saveStream(
      Stream.value(bytes),
      to,
      total: bytes.length,
      onProgress: onProgress,
      cancel: cancel,
    );
  }
}
