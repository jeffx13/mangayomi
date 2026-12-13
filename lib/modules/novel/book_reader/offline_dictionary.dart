import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/modules/novel/book_reader/dictionary.dart';
import 'package:path_provider/path_provider.dart';

/// The offline English-Chinese dictionary on this device: ECDICT (MIT, by
/// skywind3000), packed by dev/ecdict.py and published as an asset of this
/// fork's `ecdict-1` pre-release, which the update check never offers.
/// Settings downloads it; the lookup card reads it when Youdao can't answer.
class OfflineDictionaryFiles {
  OfflineDictionaryFiles._();

  static final instance = OfflineDictionaryFiles._();

  static final source = Uri.parse(
    'https://github.com/jeffx13/mangayomi/releases/download/ecdict-1/ecdict.bin.gz',
  );

  /// What [source] weighs, for the download button.
  static const downloadSize = '8.4 MB';

  /// The download's progress from 0 to 1, or null when none is running.
  final progress = ValueNotifier<double?>(null);

  /// Bumped when the dictionary is downloaded or deleted.
  final changed = ValueNotifier<int>(0);

  OfflineDictionary? _open;
  Future<File>? _file;

  Future<File> get file => _file ??= getApplicationSupportDirectory().then(
    (d) => File('${d.path}/dictionaries/ecdict.bin'),
  );

  /// The dictionary, opened on first use; null when it isn't downloaded or
  /// can't be read.
  Future<OfflineDictionary?> get dictionary async {
    if (_open case final open?) return open;
    try {
      final f = await file;
      if (!f.existsSync()) return null;
      return _open = OfflineDictionary.open(f.path);
    } catch (_) {
      return null;
    }
  }

  /// Its size on the device in bytes, or null when it isn't downloaded.
  Future<int?> size() async {
    final f = await file;
    return f.existsSync() ? f.lengthSync() : null;
  }

  /// Downloads and unpacks it, replacing any copy only once the new one
  /// opens. Throws when the download fails.
  Future<void> download() async {
    if (progress.value != null) return;
    progress.value = 0;
    final f = await file;
    final part = File('${f.path}.part');
    final client = http.Client();
    try {
      final response = await client.send(http.Request('GET', source));
      if (response.statusCode != 200) {
        throw HttpException('${source.host}: ${response.statusCode}');
      }
      final total = response.contentLength ?? 0;
      var received = 0;
      part.parent.createSync(recursive: true);
      final sink = part.openWrite();
      try {
        await sink.addStream(
          response.stream
              .map((chunk) {
                received += chunk.length;
                if (total > 0) progress.value = received / total;
                return chunk;
              })
              .transform(gzip.decoder),
        );
      } finally {
        // Closed even after an error, so the part file can be deleted.
        await sink.close().then((_) {}, onError: (Object _) {});
      }
      final check = OfflineDictionary.open(part.path);
      if (check == null) throw const FormatException('not a dictionary');
      check.close();
      _open?.close();
      _open = null;
      part.renameSync(f.path);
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
    _open?.close();
    _open = null;
    final f = await file;
    if (f.existsSync()) f.deleteSync();
    changed.value++;
  }
}
