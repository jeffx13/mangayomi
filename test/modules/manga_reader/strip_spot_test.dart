import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/utils/strip_spot.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

void main() {
  UChapDataPreload page(int index) =>
      UChapDataPreload(null, null, null, false, index, null, null);

  // Page 1 is cut in two.
  final pages = [page(0), page(1), page(1), page(2)];
  const extents = [900.0, 2000.0, 1000.0, 900.0];

  testWidgets('less than a pixel of the page above is not the page read', (
    tester,
  ) async {
    final list = ListController();
    final scroll = ScrollController();
    addTearDown(list.dispose);
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SuperListView.builder(
          controller: scroll,
          listController: list,
          itemCount: pages.length,
          itemBuilder: (_, i) => SizedBox(height: extents[i]),
        ),
      ),
    );

    Future<int> first(double offset) async {
      scroll.jumpTo(offset);
      await tester.pump();
      final (first, last) = list.visibleRange!;
      return firstOnShow(list, scroll.position, first, last);
    }

    // The first page is 900 tall.
    expect(await first(899.5), 1);
    expect(await first(898), 0);
    expect(await first(900), 1);
  });

  for (final direction in [AxisDirection.down, AxisDirection.left]) {
    testWidgets('a strip reopens where it was left within a page, scrolling '
        '${direction.name}', (tester) async {
      final vertical = direction == AxisDirection.down;

      /// A strip with every page laid out, or only those in view, their
      /// sizes guessed until then.
      Future<(ListController, ScrollController)> open(
        Key key, {
        bool inViewOnly = false,
      }) async {
        final list = ListController();
        final scroll = ScrollController();
        addTearDown(list.dispose);
        addTearDown(scroll.dispose);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SuperListView.builder(
              key: key,
              scrollDirection: vertical ? Axis.vertical : Axis.horizontal,
              reverse: !vertical,
              controller: scroll,
              listController: list,
              itemCount: pages.length,
              cacheExtent: inViewOnly ? 0 : 6000,
              extentEstimation: (_, _) => 1200,
              itemBuilder: (_, i) => SizedBox(
                height: vertical ? extents[i] : null,
                width: vertical ? null : extents[i],
              ),
            ),
          ),
        );
        return (list, scroll);
      }

      var (list, scroll) = await open(const Key('first'));
      scroll.jumpTo(3200);
      await tester.pumpAndSettle();
      // 2300 of the 3000 that page 1 takes: in its second part.
      final spot = stripSpot(list, scroll.position, pages, 2)!;
      expect(spot, closeTo(2300 / 3000, 0.001));

      (list, scroll) = await open(const Key('again'), inViewOnly: true);
      // As the reader does, again as the pages' sizes come in.
      for (var i = 0; i < 3; i++) {
        jumpToStripSpot(list, scroll, pages, 1, spot);
        await tester.pumpAndSettle();
      }
      expect(stripSpot(list, scroll.position, pages, 2), closeTo(spot, 0.001));
    });
  }
}
