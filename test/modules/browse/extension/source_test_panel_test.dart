import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/extension/source_test_run.dart';
import 'package:mangayomi/modules/browse/extension/widgets/source_test_panel.dart';
import 'package:mangayomi/services/search.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';

import '../../../support/test_app.dart';

void main() {
  testWidgets('a panel rebuilt under the filter sheet still searches', (
    tester,
  ) async {
    final code = CodeLineEditingController();
    final run = SourceTestRun(
      Source(
        id: 1,
        name: 'Fixture',
        lang: 'en',
        filterList: '{"filters":[{"type_name":"HeaderFilter","name":"Order"}]}',
      )..sourceCodeLanguage = SourceCodeLanguage.mihon,
      code,
    )..select(2);
    addTearDown(code.dispose);
    addTearDown(run.dispose);
    Widget page(Key key) => ProviderScope(
      overrides: [
        searchProvider.overrideWith(
          (ref, args) async => MPages(list: [], hasNextPage: false),
        ),
      ],
      child: testApp(
        Scaffold(
          body: SourceTestPanel(key: key, run: run),
        ),
      ),
    );

    await tester.pumpWidget(page(const ValueKey('phone')));
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(page(const ValueKey('wide')));
    await tester.tap(find.text('Filter').last);
    await tester.pumpAndSettle();

    expect(run.result, isNotNull);
  });

  testWidgets('a panel shorter than its inputs scrolls them', (tester) async {
    final code = CodeLineEditingController();
    final run = SourceTestRun(null, code);
    addTearDown(code.dispose);
    addTearDown(run.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: SizedBox(height: 120, child: SourceTestPanel(run: run)),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
