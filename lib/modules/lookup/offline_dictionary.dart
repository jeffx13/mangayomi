import 'dart:async';
import 'dart:io';

import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/services/backup_exclusion.dart';
import 'package:mangayomi/services/downloaded_file.dart';

const _releases = 'https://github.com/jeffx13/mangayomi/releases/download';

/// An offline dictionary on this device, an asset of one of this fork's
/// pre-releases, which the update check never offers. Settings downloads it;
/// the lookup card reads it when the dictionary chosen can't answer.
class OfflineDictionaryFiles extends DownloadedFile {
  OfflineDictionaryFiles._(super.path, super.source, super.downloadBytes);

  /// English to Chinese: ECDICT (MIT, by skywind3000), packed by
  /// tool/ecdict.py.
  static final english = OfflineDictionaryFiles._(
    'dictionaries/ecdict.bin',
    '$_releases/ecdict-1/ecdict.bin.gz',
    8808038,
  );

  /// Chinese to English: CC-CEDICT (CC BY-SA 4.0), packed by tool/cedict.py.
  static final chinese = OfflineDictionaryFiles._(
    'dictionaries/cedict.bin',
    '$_releases/cedict-1/cedict.bin.gz',
    4303779,
  );

  Future<OfflineDictionary?>? _opening;

  /// The dictionary, opened once however many ask at a time; null when it
  /// isn't downloaded or can't be read.
  Future<OfflineDictionary?> get dictionary => _opening ??= () async {
    try {
      final f = await file;
      if (!f.existsSync()) return null;
      await excludeFromBackup(f.path);
      return OfflineDictionary.open(f.path);
    } catch (_) {
      return null;
    }
  }();

  @override
  bool isWhole(File download) {
    final opened = OfflineDictionary.open(download.path);
    opened?.close();
    return opened != null;
  }

  @override
  Future<void> release() async {
    final opening = _opening;
    _opening = null;
    (await opening)?.close();
  }
}
