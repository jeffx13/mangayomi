import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/title/widgets/detail_header_action.dart';
import 'package:shiori/shiori.dart';

import '../support/test_app.dart';

final _theme = testTheme();

Widget _host(Widget child) => MaterialApp(
  theme: _theme,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('a full target; a long press runs its own action, not the tap', (
    tester,
  ) async {
    var taps = 0, longPresses = 0;
    await tester.pumpWidget(
      _host(
        DetailHeaderAction(
          icon: Symbols.favorite_rounded,
          label: 'In library',
          active: true,
          onPressed: () => taps++,
          onLongPress: () => longPresses++,
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(InkWell)).height,
      greaterThanOrEqualTo(ShioriDensity.phone.minTarget),
    );
    await tester.longPress(find.text('In library'));
    expect((taps, longPresses), (0, 1));
    await tester.tap(find.text('In library'));
    expect((taps, longPresses), (1, 1));
  });
}
