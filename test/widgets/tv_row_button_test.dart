import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

void main() {
  testWidgets('a row takes no release of an OK pressed elsewhere', (
    tester,
  ) async {
    final elsewhere = FocusNode();
    final row = FocusNode();
    addTearDown(elsewhere.dispose);
    addTearDown(row.dispose);
    var taps = 0;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Column(
            children: [
              Focus(focusNode: elsewhere, child: const SizedBox()),
              TvRowButton(
                focusNode: row,
                onTap: () => taps++,
                onLongPress: () {},
                child: const Text('Row'),
              ),
            ],
          ),
        ),
      ),
    );
    elsewhere.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    // As when a sheet closes on the press and the row has focus again.
    row.requestFocus();
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    expect(taps, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    expect(taps, 1);
  });
}
