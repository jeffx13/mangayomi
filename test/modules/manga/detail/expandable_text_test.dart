import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/modules/manga/detail/widgets/expandable_text.dart';

void main() {
  testWidgets('keeps the description chevron below the readable text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final changes = <bool>[];

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 240,
                child: ExpandableText(
                  List.filled(
                    12,
                    'A description line that should remain readable.',
                  ).join(' '),
                  maxLines: 3,
                  onExpandedChanged: changes.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final text = find.byType(SelectableText);
    final expand = find.byIcon(Symbols.keyboard_arrow_down_rounded);
    expect(text, findsOneWidget);
    expect(expand, findsOneWidget);
    expect(
      tester.getTopLeft(expand).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(text).dy),
    );
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('Show more'), findsWidgets);
    semantics.dispose();

    await tester.tap(expand);
    await tester.pumpAndSettle();

    final collapse = find.byIcon(Symbols.keyboard_arrow_up_rounded);
    expect(changes, [true]);
    expect(collapse, findsOneWidget);
    expect(
      tester.widget<SelectableText>(text).textSpan!.toPlainText(),
      endsWith('readable.'),
      reason: 'the hidden ellipsis is only for the collapsed text',
    );
    expect(
      tester.getTopLeft(collapse).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(text).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
