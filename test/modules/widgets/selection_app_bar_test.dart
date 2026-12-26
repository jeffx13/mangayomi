import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/selection_app_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/shots.dart';
import '../../support/test_app.dart';

void main() {
  setUpAll(() async {
    if (shots != null) await loadShotFonts();
  });

  testWidgets('all at once, the other ways to select by name behind ⋮', (
    tester,
  ) async {
    useScreen(tester, const Size(393, 400));
    final done = <String>[];
    const key = ValueKey('page');
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: shotApp(
          Scaffold(
            appBar: SelectionAppBar(
              count: 2,
              onClose: () => done.add('close'),
              onAll: () => done.add('all'),
              onBetween: () => done.add('between'),
              onInvert: () => done.add('invert'),
            ),
          ),
        ),
      ),
    );
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.tap(find.byTooltip('Close'));
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    if (shots case final folder?) {
      await saveShot(tester, key, '$folder/selection_bar.png');
    }
    await tester.tap(find.text('Invert selection'));
    await tester.pumpAndSettle();
    expect(done, ['all', 'close', 'invert']);
  });
}
