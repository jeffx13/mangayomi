import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/modules/widgets/tabbed_sheet.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../support/pump_until.dart';
import '../support/test_app.dart';
import '../support/test_db.dart';

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  /// Opens the sheet with a short tab A and a tab B of [lines] lines.
  Future<void> open(
    WidgetTester tester, {
    int lines = 40,
    ValueChanged<double>? onSlide,
    ValueListenable<bool>? seeThrough,
    Size size = const Size(400, 900),
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(
      testApp(
        theme: testTheme(brightness: Brightness.dark),
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showTabbedSheet(
                context,
                of: SheetOf.library,
                besideWhenWide: true,
                seeThroughTab: 1,
                seeThrough: seeThrough,
                tabs: const [
                  Tab(text: 'A'),
                  Tab(text: 'B'),
                ],
                children: [
                  Column(
                    children: [
                      const Text('alpha'),
                      Slider(value: 0.5, onChanged: onSlide ?? (_) {}),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('beta'),
                      for (var i = 0; i < lines; i++) Text('line $i'),
                    ],
                  ),
                ],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester) => tester.getTopLeft(find.text('A')).dy;

  testWidgets('keeps its height from tab to tab, by a tap and by a swipe', (
    tester,
  ) async {
    await open(tester, lines: 12);
    expect(find.text('alpha'), findsOneWidget);
    final height = top(tester);

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('beta'), findsOneWidget);
    expect(find.text('line 11').hitTestable(), findsOneWidget);
    expect(top(tester), height);

    await tester.fling(find.text('beta'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('alpha'), findsOneWidget);
    expect(top(tester), height);
    await unmountAndClose(tester, db);
  });

  testWidgets('two thirds of the screen at most, until it is drawn up', (
    tester,
  ) async {
    await open(tester);
    final height = top(tester);
    expect(height, greaterThan(300));

    // By its head and by what it shows.
    await tester.drag(find.text('A'), const Offset(0, -200));
    await tester.pumpAndSettle();
    final up = top(tester);
    expect(up, lessThan(height - 150));
    await tester.drag(find.text('A'), const Offset(0, 180));
    await tester.pumpAndSettle();
    expect(top(tester), moreOrLessEquals(height, epsilon: 1));
    await tester.drag(find.text('alpha'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(top(tester), moreOrLessEquals(up, epsilon: 1));

    await tester.fling(find.text('A'), const Offset(0, 500), 3000);
    await tester.pumpAndSettle();
    expect(find.byType(TabBarView), findsNothing);
    expect(tester.takeException(), isNull);
    await unmountAndClose(tester, db);
  });

  testWidgets('opens at the tab it was closed on', (tester) async {
    await open(tester);
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.byType(TabBarView), findsNothing);
    await pumpUntil(
      tester,
      () => settingsRepository.current.sheetTabs?.first == 1,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('beta'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('dragging a slider in a tab moves the slider, not the tab', (
    tester,
  ) async {
    double? slid;
    await open(tester, onSlide: (v) => slid = v);
    await tester.drag(find.byType(Slider), const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(slid, isNotNull);
    expect(find.text('alpha'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('beside the page on a screen wider than tall', (tester) async {
    await open(tester, size: const Size(844, 390));
    final tabs = tester.getRect(find.byType(TabBarView));
    expect(tabs.left, greaterThan(844 / 2));
    expect(tabs.bottom, 390);

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('beta'), findsOneWidget);
    await tester.drag(find.text('beta'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Symbols.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(TabBarView), findsNothing);
    await unmountAndClose(tester, db);
  });

  testWidgets('turns see-through on its tab while asked to', (tester) async {
    final clear = ValueNotifier(true);
    await open(tester, seeThrough: clear);
    double alpha() {
      final box = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first,
      );
      return (box.decoration! as BoxDecoration).color!.a;
    }

    // Opaque on another tab, whatever is asked.
    expect(alpha(), 1);
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(alpha(), lessThan(1));

    clear.value = false;
    await tester.pumpAndSettle();
    expect(alpha(), 1);
    await unmountAndClose(tester, db);
  });
}
