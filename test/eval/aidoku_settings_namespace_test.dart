import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/aidoku/src/source.dart';
import 'package:mangayomi/eval/aidoku/src/store/settings_store.dart';

void main() {
  test('language rows of one package keep their own defaults', () {
    const languages = ['en', 'fr'];
    for (final lang in languages) {
      Source.initSettings(
        null,
        languages,
        const [],
        const [],
        Source.settingsNamespace('multi.pkg', lang),
        defaultLanguage: lang,
      );
    }
    final store = SettingsStore.shared;
    expect(store.object('multi.pkg.en.languages'), ['en']);
    expect(store.object('multi.pkg.fr.languages'), ['fr']);
  });
}
