import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;
import 'package:mangayomi/models/source.dart';

/// What [source]'s .aix says of itself, read without loading the source.
class AidokuPackage {
  final Source source;
  AidokuPackage(this.source);

  late final List<aidoku.Filter> filters = () {
    try {
      final archive = _readArchive();
      final f = archive?.files
          .where(
            (f) => f.name == 'filters.json' || f.name.endsWith('/filters.json'),
          )
          .firstOrNull;
      if (f == null) return <aidoku.Filter>[];
      final parsed = jsonDecode(utf8.decode(f.content as List<int>));
      if (parsed is! List) return <aidoku.Filter>[];
      return parsed
          .map((e) => aidoku.Filter.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <aidoku.Filter>[];
    }
  }();

  Archive? _readArchive() {
    final code = source.sourceCode ?? '';
    if (code.isEmpty) return null;
    final file = File(code);
    final bytes = file.existsSync()
        ? file.readAsBytesSync()
        : base64Decode(code);
    return ZipDecoder().decodeBytes(bytes);
  }

  static const _noSettings = (settings: <aidoku.Setting>[], key: null);

  late final ({List<aidoku.Setting> settings, String? key}) settings = () {
    try {
      final archive = _readArchive();
      if (archive == null) return _noSettings;
      ArchiveFile? findFile(String name) {
        for (final f in archive.files) {
          if (f.name == name || f.name.endsWith('/$name')) return f;
        }
        return null;
      }

      final sourceJsonFile = findFile('source.json');
      if (sourceJsonFile == null) return _noSettings;
      final sourceInfo = aidoku.SourceInfo.fromJson(
        jsonDecode(utf8.decode(sourceJsonFile.content as List<int>))
            as Map<String, dynamic>,
      );
      var staticSettings = <aidoku.Setting>[];
      final settingsFile = findFile('settings.json');
      if (settingsFile != null) {
        final parsed = jsonDecode(
          utf8.decode(settingsFile.content as List<int>),
        );
        if (parsed is List) {
          staticSettings = parsed
              .map((e) => aidoku.Setting.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
      final key = aidoku.Source.settingsNamespace(
        sourceInfo.info.id,
        source.lang,
      );
      final allUrls = <String>[?sourceInfo.info.url, ...?sourceInfo.info.urls];
      return (
        settings: aidoku.Source.initSettings(
          sourceInfo.config,
          sourceInfo.info.languages,
          allUrls,
          staticSettings,
          key,
          defaultLanguage: source.lang,
        ),
        key: key,
      );
    } catch (_) {
      return _noSettings;
    }
  }();

  /// The namespace the source's settings are filed under, read from the
  /// package without loading the source; null when it has none.
  static String? settingsKeyOf(Source source) {
    final code = source.sourceCode ?? '';
    if (code.isEmpty) return null;
    try {
      final file = File(code);
      final bytes = file.existsSync()
          ? file.readAsBytesSync()
          : base64Decode(code);
      final info = ZipDecoder()
          .decodeBytes(bytes)
          .files
          .firstWhere(
            (f) => f.name == 'source.json' || f.name.endsWith('/source.json'),
          );
      final id = aidoku.SourceInfo.fromJson(
        jsonDecode(utf8.decode(info.content as List<int>))
            as Map<String, dynamic>,
      ).info.id;
      return aidoku.Source.settingsNamespace(id, source.lang);
    } catch (_) {
      return null;
    }
  }
}
