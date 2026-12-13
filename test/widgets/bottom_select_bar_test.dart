import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

Widget _host({required bool visible, double inset = 0}) => MaterialApp(
  theme: buildShioriTheme(
    brightness: Brightness.light,
    colors: FlexColor.schemesList[2].light,
    tintSurfaces: false,
    blendLevel: 10,
    density: ShioriDensity.phone,
  ),
  home: MediaQuery(
    data: MediaQueryData(viewPadding: EdgeInsets.only(bottom: inset)),
    child: Scaffold(
      bottomNavigationBar: BottomSelectBar(
        isVisible: visible,
        actions: [
          BottomSelectButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            onPressed: () {},
          ),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets('the bar clears the home indicator', (tester) async {
    await tester.pumpWidget(_host(visible: true));
    await tester.pumpAndSettle();
    final plain = tester.getSize(find.byType(BottomSelectBar)).height;
    await tester.pumpWidget(_host(visible: true, inset: 34));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(BottomSelectBar)).height, plain + 34);
  });

  testWidgets('a hidden bar keeps its actions out of the semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(visible: true));
    await tester.pumpAndSettle();
    expect(find.semantics.byAction(SemanticsAction.tap), findsWidgets);
    await tester.pumpWidget(_host(visible: false));
    await tester.pumpAndSettle();
    expect(find.semantics.byAction(SemanticsAction.tap), findsNothing);
    handle.dispose();
  });
}
