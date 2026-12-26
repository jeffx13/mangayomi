import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/utils/webtoon_scroll_physics.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_gesture_handler.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a tap that stops a flung strip does nothing else', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    var toggles = 0, turns = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            ListView.builder(
              controller: scroll,
              itemExtent: 100,
              itemBuilder: (_, i) => Text('$i'),
            ),
            ReaderGestureHandler(
              usePageTapZones: true,
              isRTL: false,
              strip: scroll,
              onToggleUI: () => toggles++,
              onPreviousPage: () => turns++,
              onNextPage: () => turns++,
            ),
          ],
        ),
      ),
    );
    final size = tester.getSize(find.byType(MaterialApp));
    final middle = size.center(Offset.zero);
    final edge = Offset(size.width - 20, size.height / 2);

    // Flung by the finger, or set gliding as a zoomed strip is.
    for (final (spot, fling) in [
      (middle, () => tester.flingFrom(middle, const Offset(0, -200), 3000)),
      (edge, () async => glideStrip(scroll, 3000)),
    ]) {
      await fling();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(spot);
      final stopped = scroll.offset;
      await tester.pumpAndSettle();
      expect(scroll.offset, stopped);
    }
    expect((toggles, turns), (0, 0));

    // At rest, and while the reader scrolls by itself, taps count.
    await tester.tapAt(middle);
    scroll.animateTo(
      scroll.offset + 500,
      duration: const Duration(seconds: 1),
      curve: Curves.linear,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(edge);
    await tester.pumpAndSettle();
    expect((toggles, turns), (1, 1));
  });
}
