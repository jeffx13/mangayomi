import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_grid.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';

void main() {
  /// Opens a grid of [count] pages of a phone's width, none on the disk yet.
  Future<({List<int> picked, List<int> asked, List<Completer<void>> loads})>
  pump(
    WidgetTester tester, {
    required int count,
    required int shown,
    bool rtl = false,
  }) async {
    useScreen(tester, const Size(393, 600));
    final picked = <int>[];
    final asked = <int>[];
    final loads = <Completer<void>>[];
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: PageGrid(
              pages: [
                for (var i = 0; i < count; i++)
                  UChapDataPreload(
                    null,
                    null,
                    null,
                    true,
                    i,
                    null,
                    i,
                    localImagePath: 'no-such-page-$i.png',
                  ),
              ],
              shown: {shown},
              rtl: rtl,
              strip: false,
              fetch: (page) {
                asked.add(page.index!);
                loads.add(Completer<void>());
                return loads.last.future;
              },
              onPick: picked.add,
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    return (picked: picked, asked: asked, loads: loads);
  }

  testWidgets('pages run left to right, or right to left as read', (
    tester,
  ) async {
    await pump(tester, count: 9, shown: 0);
    double x(String number) => tester.getCenter(find.text(number)).dx;
    expect(x('1'), lessThan(x('2')));

    final rtl = await pump(tester, count: 9, shown: 0, rtl: true);
    expect(x('1'), greaterThan(x('2')));
    await tester.tap(find.text('7'));
    expect(rtl.picked, [6]);
  });

  testWidgets('it opens on the page read, with pages before and after to go '
      'to', (tester) async {
    final grid = await pump(tester, count: 60, shown: 39);
    final screen = Offset.zero & const Size(393, 600);
    expect(screen.contains(tester.getCenter(find.text('40'))), isTrue);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.text('37'));
    await tester.tap(find.text('45'));
    expect(grid.picked, [36, 44]);
  });

  testWidgets('pages not on the disk load three at a time, the next as one '
      'ends', (tester) async {
    final grid = await pump(tester, count: 60, shown: 0);
    await pumpUntil(tester, () => grid.asked.length == 3);
    await tester.pump();
    expect(grid.asked, hasLength(3));
    final first = grid.asked.toSet();

    grid.loads.first.complete();
    await pumpUntil(tester, () => grid.asked.length == 4);
    expect(first, isNot(contains(grid.asked.last)));
    // Every cell built asks in its turn, and none near the chapter's end is.
    final cells = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell, skipOffstage: false),
      skipOffstage: false,
    );
    await pumpUntil(tester, () {
      for (final load in grid.loads) {
        if (!load.isCompleted) load.complete();
      }
      return grid.asked.length == cells.evaluate().length;
    });
    expect(grid.asked.length, lessThan(30));
    expect(grid.asked.every((page) => page < 30), isTrue);
  });
}
