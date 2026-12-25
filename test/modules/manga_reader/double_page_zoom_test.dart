import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/widgets/double_page_view.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_gesture_handler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';

import '../../support/test_db.dart';

void main() {
  setUpAll(openTestDb);

  testWidgets('a double tap whose finger moves up or down zooms with it', (
    tester,
  ) async {
    late PhotoViewController controller;
    final pages = PageController();
    addTearDown(pages.dispose);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            PageView(
              controller: pages,
              children: [
                DoublePageView.paged(
                  pages: const [null, null],
                  backgroundColor: BackgroundColor.black,
                  scrollDirection: Axis.horizontal,
                  onControllerChanged: (c, attached) => controller = c,
                ),
                const SizedBox(),
              ],
            ),
            ReaderGestureHandler(
              usePageTapZones: true,
              isRTL: false,
              onToggleUI: () => taps++,
              onPreviousPage: () => taps++,
              onNextPage: () => taps++,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final center = tester.getCenter(find.byType(DoublePageView));
    const off = Offset(50, 40);

    Future<void> doubleTapAndDrag(Offset by) async {
      await tester.tapAt(center + off);
      await tester.pump(const Duration(milliseconds: 50));
      final finger = await tester.startGesture(center + off);
      for (var i = 0; i < 20; i++) {
        await finger.moveBy(by / 20);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await tester.pumpAndSettle();
    }

    await doubleTapAndDrag(const Offset(0, -200));
    expect(controller.scale, greaterThan(2));
    // The spot first under the finger is still where it was.
    expect(
      controller.position + off * controller.scale!,
      offsetMoreOrLessEquals(off, epsilon: 0.5),
    );

    // A double tap whose finger only shakes is a double tap still.
    await doubleTapAndDrag(const Offset(2, 1));
    expect((controller.scale, controller.position), (1, Offset.zero));
    await doubleTapAndDrag(const Offset(0, -200));

    // Back out with the finger, to nothing left of the zoom: it turns again.
    await doubleTapAndDrag(const Offset(0, 250));
    expect((controller.scale, controller.position), (1, Offset.zero));
    expect(taps, 0);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 2000);
    await tester.pumpAndSettle();
    expect(pages.page, 1);
  });

  testWidgets('a double tap zooms about the finger, and out again', (
    tester,
  ) async {
    late PhotoViewController controller;
    await tester.pumpWidget(
      MaterialApp(
        home: DoublePageView.paged(
          pages: const [null, null],
          backgroundColor: BackgroundColor.black,
          scrollDirection: Axis.horizontal,
          onControllerChanged: (c, attached) => controller = c,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final center = tester.getCenter(find.byType(DoublePageView));
    final tap = center + const Offset(200, 100);

    Future<void> doubleTap() async {
      await tester.tapAt(tap);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(tap);
    }

    /// Where the spot of the pages first under the finger now is.
    Offset spot() =>
        center +
        controller.position +
        const Offset(200, 100) * controller.scale!;

    await doubleTap();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.scale, inExclusiveRange(1.0, 2.0));
    expect(spot(), offsetMoreOrLessEquals(tap, epsilon: 0.5));
    await tester.pumpAndSettle();
    expect(controller.scale, 2);
    expect(spot(), offsetMoreOrLessEquals(tap, epsilon: 0.5));

    // Zoomed by some other amount, it still goes back without a jump.
    controller.scale = 1.6;
    await tester.pump();
    final before = controller.position;
    await doubleTap();
    await tester.pump();
    expect(controller.position, offsetMoreOrLessEquals(before, epsilon: 1));
    expect(controller.scale, closeTo(1.6, 0.01));
    await tester.pumpAndSettle();
    expect((controller.scale, controller.position), (1, Offset.zero));
  });
}
