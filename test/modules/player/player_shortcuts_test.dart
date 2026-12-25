import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/player/utils/player_shortcuts.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';

import '../../support/test_app.dart';

void main() {
  test('the Anime4K keys are listed only with the mpv config on', () {
    bool listsShaders(bool shaders) =>
        playerShortcutKeys(shaders: shaders)
            .any((entry) => entry.$1 == PlayerShortcut.shaders);
    expect(listsShaders(false), isFalse);
    expect(listsShaders(true), isTrue);
  });

  test('each shortcut is listed once, the list of them last', () {
    final shortcuts = [
      for (final (shortcut, _) in playerShortcutKeys(shaders: true)) shortcut,
    ];
    expect(shortcuts.toSet().length, shortcuts.length);
    expect(shortcuts.last, PlayerShortcut.showShortcuts);
    expect(shortcuts.toSet(), PlayerShortcut.values.toSet());
  });

  testWidgets('the list names the seconds each key seeks', (tester) async {
    late BuildContext host;
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) {
            host = context;
            return const SizedBox.expand();
          },
        ),
        theme: testTheme(brightness: Brightness.dark),
      ),
    );
    final l10n = AppLocalizations.of(host)!;

    showPlayerShortcuts(host, skipIntroSeconds: 85);
    await tester.pumpAndSettle();
    expect(find.text(l10n.keyboard_shortcuts), findsOneWidget);
    expect(
      find.text(l10n.shortcut_seek_forward(playerShortSeekSeconds)),
      findsOneWidget,
    );
    expect(
      find.text(l10n.shortcut_seek_back(playerLongSeekSeconds)),
      findsOneWidget,
    );
    expect(find.text(l10n.shortcut_skip_intro(85)), findsOneWidget);
    expect(find.text(l10n.shortcut_shaders), findsNothing);
  });
}
