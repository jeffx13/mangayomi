import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/over_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('a panel stands over its bar, and over the keyboard while one '
      'types in it', (tester) async {
    useScreen(tester, const Size(393, 852));
    final bar = GlobalKey();
    const panel = Key('panel');
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              key: bar,
              height: 80,
              child: TextButton(
                onPressed: () => showOverBar(
                  context,
                  bar: (screen) => placeOf(bar, screen),
                  glass: (_, _, child) => child,
                  child: const SizedBox(key: panel, height: 200),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    double foot() => tester.getRect(find.byKey(panel)).bottom;
    final top = tester.getRect(find.byKey(bar)).top;
    expect(foot(), top - ShioriSpace.s4);

    tester.view.viewInsets = FakeViewPadding(
      bottom: 336 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(foot(), 852 - 336 - ShioriSpace.s4);
  });
}
