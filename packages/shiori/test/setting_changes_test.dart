import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

import 'support/host.dart';

void main() {
  testWidgets('a row tells of the change a person makes, not of others', (
    tester,
  ) async {
    final told = <String>[];
    var on = false;
    var size = 1;
    var cache = '3 MB';
    late StateSetter rebuild;
    await tester.pumpWidget(
      host(
        ShioriSettingChanges(
          onChanged: told.add,
          child: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return Column(
                children: [
                  ShioriSwitchRow(
                    title: 'Switch',
                    value: on,
                    onChanged: (v) => setState(() => on = v),
                  ),
                  ShioriValueRow<int>(
                    title: 'Size',
                    value: size,
                    options: const [
                      ShioriChoice(1, 'Small'),
                      ShioriChoice(2, 'Large'),
                    ],
                    onChanged: (v) => setState(() => size = v),
                  ),
                  ShioriSettingRow(
                    title: 'Clear cache',
                    value: cache,
                    arrow: false,
                    onTap: () => setState(() => cache = '0 B'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    // A value that changes by itself is nobody's change.
    rebuild(() => size = 2);
    await tester.pumpAndSettle();
    expect(told, isEmpty);

    await tester.tap(find.text('Switch'));
    await tester.tap(find.text('Size'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Small'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear cache'));
    await tester.pumpAndSettle();
    expect(told, ['Switch', 'Size']);
  });
}
