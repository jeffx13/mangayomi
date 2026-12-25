import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/backup_exclusion.dart';
import 'package:path_provider/path_provider.dart';

/// A file the reader asks for once (a dictionary, a font), kept on this device
/// and out of its backups.
class DownloadedFile {
  DownloadedFile(this.path, String source, this.downloadBytes)
    : source = Uri.parse(source);

  /// Its place in the app's support folder.
  final String path;

  /// Where it comes from; a `.gz` is unpacked.
  final Uri source;

  /// What [source] weighs in bytes, for the download button.
  final int downloadBytes;

  /// How long the download may stall before it fails.
  static const _idle = Duration(seconds: 30);

  /// The download's progress from 0 to 1, or null when none is running.
  final progress = ValueNotifier<double?>(null);

  /// Bumped when the file is downloaded or deleted.
  final changed = ValueNotifier<int>(0);

  Future<File>? _file;

  Future<File> get file => _file ??= getApplicationSupportDirectory().then(
    (d) => File('${d.path}/$path'),
  );

  /// Its size on the device in bytes, or null when it isn't downloaded.
  Future<int?> size() async {
    final f = await file;
    return f.existsSync() ? f.lengthSync() : null;
  }

  /// Whether [download] is all there and what it should be.
  @protected
  bool isWhole(File download) => download.lengthSync() == downloadBytes;

  /// Lets go of the file, which is about to be replaced or deleted.
  @protected
  Future<void> release() async {}

  /// Downloads it, replacing any copy only once the new one is whole. Throws
  /// when the download fails.
  Future<void> download() async {
    if (progress.value != null) return;
    progress.value = 0;
    final f = await file;
    final part = File('${f.path}.part');
    final client = http.Client();
    try {
      final response = await client
          .send(http.Request('GET', source))
          .timeout(_idle);
      if (response.statusCode != 200) {
        throw HttpException('${source.host}: ${response.statusCode}');
      }
      final total = response.contentLength ?? downloadBytes;
      var received = 0;
      part.parent.createSync(recursive: true);
      final bytes = response.stream.timeout(_idle).map((chunk) {
        received += chunk.length;
        progress.value = min(1, received / total);
        return chunk;
      });
      final sink = part.openWrite();
      try {
        await sink.addStream(
          source.path.endsWith('.gz') ? bytes.transform(gzip.decoder) : bytes,
        );
      } finally {
        // Closed even after an error, so the part file can be deleted.
        await sink.close().then((_) {}, onError: (Object _) {});
      }
      if (!isWhole(part)) throw FormatException('not whole: $path');
      await release();
      part.renameSync(f.path);
      await excludeFromBackup(f.path);
      changed.value++;
    } finally {
      client.close();
      progress.value = null;
      try {
        if (part.existsSync()) part.deleteSync();
      } on FileSystemException {
        // Left for the next download, which overwrites it.
      }
    }
  }

  Future<void> delete() async {
    await release();
    final f = await file;
    if (f.existsSync()) f.deleteSync();
    changed.value++;
  }
}
