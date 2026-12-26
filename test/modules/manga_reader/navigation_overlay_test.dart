import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/widgets/navigation_overlay.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester,
    int layout, {
    bool rtl = false,
  }) async {
    final calls = <String>[];
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: ReaderNavigationOverlay(
            navigationLayout: layout,
            tappingInversion: 0,
            isRTL: rtl,
            onClose: () => calls.add('close'),
          ),
        ),
        theme: testTheme(brightness: Brightness.dark),
        locale: const Locale('fr'),
      ),
    );
    return calls;
  }

  testWidgets("names the zones in the reader's language", (tester) async {
    await pump(tester, 4);
    expect(find.text('Précédente'), findsOneWidget);
    expect(find.text('Suivante'), findsOneWidget);
    expect(find.text('PREV'), findsNothing);
    expect(find.text("Touchez n'importe où pour continuer"), findsOneWidget);
  });

  testWidgets('a tap anywhere closes it', (tester) async {
    final calls = await pump(tester, 0);
    expect(find.text('Menu'), findsWidgets);
    await tester.tapAt(const Offset(200, 300));
    expect(calls, ['close']);
  });

  testWidgets('the L-shaped map names the top-left zone as the handler acts', (
    tester,
  ) async {
    await pump(tester, 1, rtl: true);
    // Right to left: the top-left corner turns on.
    expect(
      tester.getTopLeft(find.text('Suivante')).dy,
      lessThan(tester.getTopLeft(find.text('Précédente')).dy),
    );
  });

  testWidgets('narrow zones show the arrow without a label', (tester) async {
    useScreen(tester, const Size(360, 640));
    await pump(tester, 3);
    expect(find.text('Précédente'), findsNothing);
    expect(find.byIcon(Symbols.arrow_back_rounded), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
  });
}
