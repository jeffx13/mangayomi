import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';

import '../../support/test_db.dart';

void main() {
  test('a value of the wrong type falls back to its default', () {
    final o = BookReaderOptions.fromJson({
      'fontSize': 'big',
      'lineHeight': 'tall',
      'justify': 3,
      'theme': 'sepia',
    });
    final d = BookReaderOptions();
    expect(o.fontSize, d.fontSize);
    expect(o.lineHeight, d.lineHeight);
    expect(o.justify, d.justify);
    expect(o.theme, 'sepia');
  });

  test('corrupt voices and rules do not reset the rest', () {
    final o = BookReaderOptions.fromJson({
      'theme': 'night',
      'voices': {
        'en': 'Ava',
        'zh': {'name': 'Yue', 'locale': 'zh-CN'},
      },
      'speechRules': 'none',
    });
    expect(o.theme, 'night');
    expect(o.voices, {
      'zh': {'name': 'Yue', 'locale': 'zh-CN'},
    });
    expect(o.speechRules, isEmpty);
  });

  test('Auto is dark when the app is, whoever decides that', () async {
    final device =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    addTearDown(device.clearPlatformBrightnessTestValue);
    await openTestDb();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final read = container.listen(bookReaderOptionsProvider, (_, _) {}).read;
    final options = container.read(bookReaderOptionsProvider.notifier);
    final byDevice = container.read(followSystemThemeStateProvider.notifier);
    final byHand = container.read(themeModeStateProvider.notifier);
    device.platformBrightnessTestValue = Brightness.light;

    byDevice.set(false);
    byHand.setDarkTheme();
    expect(read().colors.id, 'night');
    options.set((o) => o.fontSize = 120);
    expect(read().colors.id, 'night');
    options.reset();
    expect(read().colors.id, 'night');

    device.platformBrightnessTestValue = Brightness.dark;
    byHand.setLightTheme();
    expect(read().colors.id, 'white');
    byDevice.set(true);
    expect(read().colors.id, 'night');
  });

  test("a removed font is named by no look, a book's own neither", () async {
    await openTestDb();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final read = container.listen(bookReaderOptionsProvider, (_, _) {}).read;
    final options = container.read(bookReaderOptionsProvider.notifier);
    options.set((o) => o.font = 'own:a.ttf');
    options.setIn('7', (o) => o.fontZh = 'own:a.ttf');

    options.dropFont('own:a.ttf');
    expect(read().font, 'original');
    expect(read().forBook('7').fontZh, 'original');
  });
}
