import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/aidoku/defaults.dart';
import 'package:mangayomi/eval/aidoku/src/store/settings_store.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/extension_preferences_service.dart';

import '../support/test_db.dart';

void main() {
  setUpAll(() async {
    await openTestDb();
  });

  test('what a source saves is there after a restart', () async {
    final source = Source()
      ..id = 7
      ..name = 'Saving'
      ..sourceCodeLanguage = SourceCodeLanguage.aidoku;
    isar.writeTxnSync(() => isar.sources.putSync(source));
    final defaults = AidokuDefaults(source);
    final store = SettingsStore.shared;
    final saved = {
      'token': 'abc',
      'numeric': '12',
      'seen': 3,
      'on': true,
      'tags': ['a', 'b'],
    };
    for (final MapEntry(:key, :value) in saved.entries) {
      defaults.keep('s.en', 's.en.$key', value);
    }
    defaults.keep('s.en', 's.en.gone', 'x');
    defaults.keep('s.en', 's.en.gone', null);
    await dbWriteQueue.run(() async {});

    // A new start of the app knows nothing but the database.
    store.clear();
    defaults.restore('s.en');

    for (final MapEntry(:key, :value) in saved.entries) {
      expect(store.object('s.en.$key'), value, reason: key);
    }
    expect(store.object('s.en.gone'), isNull);

    setPreferenceSetting(
      SourcePreference(
        key: 'token',
        sourceId: 7,
        editTextPreference: EditTextPreference(value: 'typed'),
      ),
      source,
    );
    await dbWriteQueue.run(() async {});
    store.clear();
    defaults.restore('s.en');
    expect(store.object('s.en.token'), 'typed');
  });
}
