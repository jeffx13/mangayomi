import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/extension_preferences_service.dart';
import 'package:mangayomi/utils/headers.dart';

import '../support/test_db.dart';

const _mirrorSource = '''
class DefaultExtension extends MProvider {
  getHeaders(url) {
    return {"Referer": new SharedPreferences().get("mirror")};
  }
  getSourcePreferences() {
    return [{key: "mirror", listPreference: {title: "Mirror", valueIndex: 0,
      entries: ["a", "b"], entryValues: ["https://a/", "https://b/"]}}];
  }
}
''';

void main() {
  late ProviderContainer container;

  setUpAll(() async {
    await openTestDb();
  });

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  /// What covers and pages of a source installed with [stored] headers send.
  Map<String, String> Function() headersOf(Source source, String stored) {
    source
      ..headers = stored
      ..isAdded = true
      ..isActive = true
      ..lang = 'en';
    isar.writeTxnSync(() => isar.sources.putSync(source));
    final provider = headersProvider(
      source: source.name!,
      lang: 'en',
      sourceId: source.id,
    );
    container.listen(provider, (_, _) {});
    return () => container.read(provider);
  }

  test('a changed source setting reaches its image headers', () async {
    final source = Source()
      ..id = 1
      ..name = 'Mirrored'
      ..sourceCodeLanguage = SourceCodeLanguage.javascript
      ..sourceCode = _mirrorSource;
    final headers = headersOf(source, '{"Referer": "https://old/"}');
    expect(headers(), {
      'Referer': 'https://old/',
    }, reason: 'drawn before the code has run');
    await pumpEventQueue();
    expect(headers(), {'Referer': 'https://a/'});

    // The default the source just read is stored by now.
    await dbWriteQueue.run(() async {});
    final preference = getSourcePreferenceEntry('mirror', 1);
    preference.listPreference!.valueIndex = 1;
    setPreferenceSetting(preference, source);
    await dbWriteQueue.run(() async {});
    await pumpEventQueue();

    expect(headers(), {'Referer': 'https://b/'});
    await dbWriteQueue.run(() async {});
    expect(
      isar.sources.getSync(1)!.headers,
      '{"Referer":"https://b/"}',
      reason: 'what the next start draws with',
    );
  });

  test('an Aidoku source no longer sends the browser agent it stored', () {
    final headers = headersOf(
      Source()
        ..id = 2
        ..name = 'Aidoku'
        ..baseUrl = 'https://aidoku.example'
        ..sourceCodeLanguage = SourceCodeLanguage.aidoku,
      '{"User-Agent": "Mozilla/5.0 stored at install"}',
    );

    expect(headers()['Referer'], 'https://aidoku.example/');
    expect(headers().keys, isNot(contains('User-Agent')));
  });
}
