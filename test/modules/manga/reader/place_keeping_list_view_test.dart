import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/reader/widgets/place_keeping_list_view.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// A page of the strip: [height] for each pixel of its width.
typedef _Page = ({String name, double height});

void main() {
  late ListController list;
  late ScrollController scroll;
  late List<_Page> pages;
  late StateSetter rebuild;

  Future<void> open(
    WidgetTester tester, {
    double height = 675 / 390,
    int at = 10,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    list = ListController();
    scroll = ScrollController();
    pages = [for (var i = 0; i < 30; i++) (name: 'page $i', height: height)];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return PlaceKeepingListView.builder(
              listController: list,
              controller: scroll,
              physics: const ClampingScrollPhysics(),
              cacheExtent: 2000,
              itemCount: pages.length,
              findChildIndexCallback: (key) => pages.indexWhere(
                (page) => page.name == (key as ValueKey<String>).value,
              ),
              itemBuilder: (context, i) => AspectRatio(
                key: ValueKey(pages[i].name),
                aspectRatio: 1 / pages[i].height,
                child: Text(pages[i].name),
              ),
            );
          },
        ),
      ),
    );
    list.jumpToItem(index: at, scrollController: scroll, alignment: 0);
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String name) =>
      tester.getTopLeft(find.text(name, skipOffstage: false)).dy;

  void grow(int i, double height) =>
      rebuild(() => pages[i] = (name: pages[i].name, height: height));

  testWidgets('a page above that loads leaves the one read where it is', (
    tester,
  ) async {
    await open(tester);
    expect(top(tester, 'page 10'), moreOrLessEquals(0));

    grow(8, 5);
    await tester.pump();

    expect(top(tester, 'page 10'), moreOrLessEquals(0));
    expect(top(tester, 'page 9'), moreOrLessEquals(-675));
  });

  testWidgets('one growing past the pages kept ready does too', (tester) async {
    await open(tester);

    grow(8, 40);
    await tester.pump();

    expect(top(tester, 'page 10'), moreOrLessEquals(0));
  });

  testWidgets('scrolled back, the page coming in grows upwards', (
    tester,
  ) async {
    await open(tester);
    final finger = await tester.startGesture(const Offset(200, 200));
    await finger.moveBy(const Offset(0, 60));
    await finger.moveBy(const Offset(0, 240));
    await tester.pump();
    final read = top(tester, 'page 10');
    expect(read, greaterThan(100));

    grow(9, 5);
    await tester.pump();
    expect(top(tester, 'page 10'), moreOrLessEquals(read));

    // Under the same finger, the strip goes on from there.
    await finger.moveBy(const Offset(0, 50));
    await tester.pump();
    expect(top(tester, 'page 10'), moreOrLessEquals(read + 50));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a fling goes on past a page that loads above it', (
    tester,
  ) async {
    await open(tester);
    await tester.fling(find.text('page 10'), const Offset(0, -300), 2000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final before = top(tester, 'page 11');

    grow(9, 5);
    await tester.pump(const Duration(milliseconds: 16));
    final after = top(tester, 'page 11');

    expect(after, lessThan(before));
    expect(after, greaterThan(before - 100));
    await tester.pumpAndSettle();
  });

  testWidgets('a page cut in parts above keeps the place', (tester) async {
    await open(tester);

    rebuild(() {
      pages.replaceRange(8, 9, [
        for (var part = 0; part < 4; part++) (name: 'part $part', height: 4),
      ]);
      list.removeItem(8);
      for (var part = 0; part < 4; part++) {
        list.addItem(8 + part);
      }
    });
    await tester.pump();

    expect(top(tester, 'page 10'), moreOrLessEquals(0));
    expect(list.visibleRange?.$1, 13);
  });

  testWidgets('a jump lands on its page among pages of other heights', (
    tester,
  ) async {
    await open(tester, at: 0);
    rebuild(() {
      for (var i = 1; i < 20; i++) {
        pages[i] = (name: 'page $i', height: 1 + i / 7);
      }
    });
    await tester.pump();

    for (final i in [18, 5, 12]) {
      list.jumpToItem(index: i, scrollController: scroll, alignment: 0);
      await tester.pump();
      expect(top(tester, 'page $i'), moreOrLessEquals(0), reason: 'page $i');
    }
  });

  testWidgets('pages shrinking near the start stop at the start', (
    tester,
  ) async {
    await open(tester, at: 1);

    grow(0, 0.1);
    await tester.pump();
    expect(top(tester, 'page 1'), moreOrLessEquals(0));

    scroll.jumpTo(20);
    await tester.pump();
    grow(0, 3);
    await tester.pump();
    expect(scroll.offset, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('turned on its side, a long page stays at the same point', (
    tester,
  ) async {
    // Each page is five screens tall, so none starts on the screen.
    await open(tester, height: 10);
    scroll.jumpTo(scroll.offset + 3900 * 0.6);
    await tester.pump();
    expect(top(tester, 'page 10'), moreOrLessEquals(-3900 * 0.6));

    tester.view.physicalSize = const Size(844, 390);
    await tester.pump();
    expect(top(tester, 'page 10'), moreOrLessEquals(-8440 * 0.6));

    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    expect(top(tester, 'page 10'), moreOrLessEquals(-3900 * 0.6));
  });
}
