import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/javascript/service.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/services/extension_preferences_service.dart';
import 'package:mangayomi/services/get_source_preference.dart';

/// #1064: Asura Scans and MangaDex could not be installed. The spinner ran,
/// stopped, and nothing was installed or said.
///
/// Installing asks the source for its headers, and both read one of their
/// own settings there. Nothing is saved for a source that is not installed
/// yet, so the default came from the stored copy of the source, which the
/// repository listing had saved without its code. That copy has no settings,
/// the lookup threw, and the install with it.
void main() {
  late Directory directory;

  const code = '''
class DefaultExtension extends MProvider {
    getHeaders(url) {
        return { "user-agent": new SharedPreferences().get("custom_user_agent") };
    }
    getSourcePreferences() {
        return [{
            key: "custom_user_agent",
            editTextPreference: {
                title: "User-Agent",
                summary: "",
                value: "test-agent",
                dialogTitle: "User-Agent",
                dialogMessage: "",
            },
        }];
    }
}
''';

  // As the repository listing stores it: everything but the code.
  Source listed() => Source(
    id: 1064,
    name: 'Settings in headers',
    lang: 'en',
    baseUrl: 'https://example.test',
    sourceCode: null,
  )..sourceCodeLanguage = SourceCodeLanguage.javascript;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
  });

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('install_source_prefs');
    isar = await Isar.open(
      [SourceSchema, SourcePreferenceSchema, SourcePreferenceStringValueSchema],
      directory: directory.path,
      name: 'install_source_prefs_${directory.path.hashCode}',
    );
    await isar.writeTxn(() => isar.sources.put(listed()));
  });

  tearDown(() async {
    await dbWriteQueue.run(() async {});
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  test('a source reading a setting in its headers can be installed', () {
    final installing = listed()..sourceCode = code;
    final service = JsExtensionService(installing);
    addTearDown(service.dispose);

    expect(service.getHeaders(), {'user-agent': 'test-agent'});
  });

  test(
    'an update brings stored settings to its code, keeping choices',
    () async {
      String code(String quality, String token) =>
          '''
class DefaultExtension extends MProvider {
    getSourcePreferences() {
        return [
            { key: "quality", listPreference: $quality },
            { key: "token", editTextPreference: { title: "Token", summary: "",
              value: $token, dialogTitle: "Token", dialogMessage: "" } },
        ];
    }
}
''';
      final previous = listed()
        ..version = '1.0.0'
        ..sourceCode = code(
          '{ title: "Quality", summary: "", valueIndex: 0, '
              'entries: ["1080p", "720p"], entryValues: ["1080", "720"] }',
          '"old"',
        );
      final updated = listed()
        ..version = '1.1.0'
        ..sourceCode = code(
          '{ title: "Quality", summary: "Now with 480p", valueIndex: 0, '
              'entries: ["480p", "720p", "1080p"], '
              'entryValues: ["480", "720", "1080"] }',
          '"new"',
        );
      // As 1.0.0 stored them: 720p picked, the token left at its default.
      final stored = getSourcePreference(source: previous);
      stored.firstWhere((p) => p.key == 'quality').listPreference!.valueIndex =
          1;
      await isar.writeTxn(() async {
        for (final p in stored) {
          await isar.sourcePreferences.put(p..sourceId = 1064);
        }
      });

      await refreshStoredPreferences(previous, updated);

      final quality = sourcePreferenceRepository
          .findByKey(1064, 'quality')!
          .listPreference!;
      expect(quality.entryValues![quality.valueIndex!], '720');
      expect(quality.summary, 'Now with 480p');
      final token = sourcePreferenceRepository.findByKey(1064, 'token')!;
      expect(token.editTextPreference!.value, 'new');
    },
  );
}
