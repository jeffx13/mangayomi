import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:path_provider/path_provider.dart';

/// The offline English-Chinese dictionary on this device: ECDICT (MIT, by
/// skywind3000), packed by tool/ecdict.py and published as an asset of this
/// fork's `ecdict-1` pre-release, which the update check never offers.
/// Settings downloads it; the lookup card reads it when Youdao can't answer.
class OfflineDictionaryFiles {
  OfflineDictionaryFiles._();

  static final instance = OfflineDictionaryFiles._();

  static final source = Uri.parse(
    'https://github.com/jeffx13/mangayomi/releases/download/ecdict-1/ecdict.bin.gz',
  );

  /// How long the download may stall before it fails.
  static const _idle = Duration(seconds: 30);

  /// What [source] weighs in bytes, for the download button.
  static const downloadBytes = 8808038;

  /// The download's progress from 0 to 1, or null when none is running.
  final progress = ValueNotifier<double?>(null);

  /// Bumped when the dictionary is downloaded or deleted.
  final changed = ValueNotifier<int>(0);

  Future<OfflineDictionary?>? _opening;
  Future<File>? _file;

  static const _channel = MethodChannel('com.kodjodevf.mangayomi.lookup');

  /// Keeps a downloaded copy out of iOS's backups, which count it against
  /// the user's iCloud space.
  Future<void> _excludeFromBackup(File f) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<bool>('excludeFromBackup', f.path);
    } on PlatformException {
      // Backed up, which only costs space.
    }
  }

  Future<File> get file => _file ??= getApplicationSupportDirectory().then(
    (d) => File('${d.path}/dictionaries/ecdict.bin'),
  );

  /// The dictionary, opened once however many ask at a time; null when it
  /// isn't downloaded or can't be read.
  Future<OfflineDictionary?> get dictionary => _opening ??= () async {
    try {
      final f = await file;
      if (!f.existsSync()) return null;
      await _excludeFromBackup(f);
      return OfflineDictionary.open(f.path);
    } catch (_) {
      return null;
    }
  }();

  Future<void> _close() async {
    final opening = _opening;
    _opening = null;
    (await opening)?.close();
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
      final response = await client
          .send(http.Request('GET', source))
          .timeout(_idle);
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
              .timeout(_idle)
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
      await _close();
      part.renameSync(f.path);
      await _excludeFromBackup(f);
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
    await _close();
    final f = await file;
    if (f.existsSync()) f.deleteSync();
    changed.value++;
  }
}
