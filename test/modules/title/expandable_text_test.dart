import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/title/widgets/expandable_text.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('ends in More within its lines, then Less', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <bool>[];
    final long = List.filled(
      12,
      'A description line that should remain readable.',
    ).join(' ');

    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 240,
                child: ExpandableText(
                  long,
                  maxLines: 3,
                  onExpandedChanged: changes.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    String shown() => tester
        .widget<SelectableText>(find.byType(SelectableText))
        .textSpan!
        .toPlainText(includeSemanticsLabels: false);
    final editable = tester
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable;
    int lines() => editable
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: shown().length),
        )
        .map((box) => box.top.round())
        .toSet()
        .length;
    expect(shown(), endsWith('… More'));
    expect(lines(), 3, reason: 'More stands on the last line');
    expect(find.semantics.byLabel('Show more'), findsOne);

    await tester.tap(find.byType(SelectableText));
    await tester.pumpAndSettle();
    expect(changes, [true]);
    expect(shown(), '$long Less');
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('an English description reads from the left in an Arabic app', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(body: ExpandableText('A cat inherits a desk.')),
        locale: Locale('ar'),
      ),
    );
    final text = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(text.textDirection, TextDirection.ltr);
  });
}
