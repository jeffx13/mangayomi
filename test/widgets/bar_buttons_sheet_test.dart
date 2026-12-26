import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/modules/widgets/bar_buttons_sheet.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../support/pump_until.dart';
import '../support/test_app.dart';
import '../support/test_db.dart';

ShioriBarAction _action(String id, String name) => ShioriBarAction(
  id: id,
  icon: const Icon(Symbols.grid_view_rounded),
  label: name,
  onPressed: () {},
);

final _actions = [
  _action('chapters', 'Chapters'),
  _action('pages', 'Pages'),
  _action('crop', 'Crop'),
  _action('settings', 'Settings'),
];

Widget _app() => ProviderScope(
  child: testApp(
    Scaffold(
      bottomNavigationBar: ChosenActionBar(bar: BarOf.manga, actions: _actions),
    ),
  ),
);

/// The names in the bar, from the start.
List<String> _inBar(WidgetTester tester) {
  final names = find.descendant(
    of: find.byType(ShioriActionBar),
    matching: find.byType(Text),
  );
  return [for (final text in tester.widgetList<Text>(names)) text.data!];
}

void main() {
  setUp(openTestDb);

  tearDown(() {
    debugIsTvOverride = null;
  });

  testWidgets('a hold opens the list, and a change shows in the bar', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    expect(_inBar(tester), ['Chapters', 'Pages', 'Crop', 'Settings']);

    await tester.longPress(find.text('Pages'));
    await tester.pumpAndSettle();
    expect(find.text('Buttons in the bar'), findsOneWidget);
    expect(find.text('always there'), findsOneWidget);
    // Three buttons and Names under the buttons: Settings has no switch.
    expect(find.byType(Switch), findsNWidgets(4));
    expect(find.byTooltip('Move up'), findsNothing);

    await tester.tap(find.widgetWithText(ListTile, 'Pages'));
    await tester.pumpAndSettle();
    expect(_inBar(tester), ['Chapters', 'Crop', 'Settings']);

    await tester.tap(find.text('Names under the buttons'));
    await tester.pumpAndSettle();
    expect(_inBar(tester), isEmpty);
    await pumpUntil(tester, () => settingsRepository.current.barNames == false);
    expect(
      BarButtons.of(BarOf.manga, settingsRepository.current.barButtons).leftOut,
      contains('pages'),
    );

    await tester.tap(find.text('Names under the buttons'));
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(_inBar(tester), ['Chapters', 'Pages', 'Crop', 'Settings']);
    await unmountAndClose(tester, isar);
  });

  testWidgets('a remote puts the buttons in order by arrows', (tester) async {
    debugIsTvOverride = true;
    await tester.pumpWidget(_app());
    await tester.longPress(find.text('Pages'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Symbols.drag_handle_rounded), findsNothing);
    final up = find.byTooltip('Move up');
    // The first can't go further.
    await tester.tap(up.first);
    await tester.tap(up.at(2));
    await tester.pumpAndSettle();
    expect(_inBar(tester), ['Chapters', 'Crop', 'Pages', 'Settings']);
    await unmountAndClose(tester, isar);
  });
}
