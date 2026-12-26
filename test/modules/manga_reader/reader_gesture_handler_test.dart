import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_gesture_handler.dart';

void main() {
  // Taps [at] on a 400 x 560 handler and returns what it asked for.
  Future<String> tap(
    WidgetTester tester,
    Offset at, {
    int layout = 0,
    int inversion = 0,
    bool rtl = false,
    bool zones = true,
  }) async {
    final calls = <String>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 560,
            child: ReaderGestureHandler(
              usePageTapZones: zones,
              isRTL: rtl,
              navigationLayout: layout,
              tappingInversion: inversion,
              onToggleUI: () => calls.add('ui'),
              onPreviousPage: () => calls.add('prev'),
              onNextPage: () => calls.add('next'),
            ),
          ),
        ),
      ),
    );
    final origin = tester.getTopLeft(find.byType(ReaderGestureHandler));
    await tester.tapAt(origin + at);
    return calls.join(',');
  }

  const left = Offset(30, 280);
  const right = Offset(370, 280);
  const center = Offset(200, 280);
  const topLeft = Offset(30, 30);
  const bottomRight = Offset(370, 530);

  testWidgets(
    'default layout turns pages at the sides, shows the bars at the centre',
    (tester) async {
      expect(await tap(tester, left), 'prev');
      expect(await tap(tester, right), 'next');
      expect(await tap(tester, center), 'ui');
    },
  );

  testWidgets('right to left swaps the side zones', (tester) async {
    expect(await tap(tester, left, rtl: true), 'next');
    expect(await tap(tester, right, rtl: true), 'prev');
  });

  testWidgets('horizontal inversion swaps the side zones only', (tester) async {
    expect(await tap(tester, left, inversion: 1), 'next');
    expect(await tap(tester, const Offset(200, 30), inversion: 1), 'prev');
    expect(await tap(tester, const Offset(200, 30), inversion: 2), 'next');
  });

  testWidgets('L-shaped layout follows right to left and the inversions', (
    tester,
  ) async {
    expect(await tap(tester, topLeft, layout: 1), 'prev');
    expect(await tap(tester, bottomRight, layout: 1), 'next');
    expect(await tap(tester, topLeft, layout: 1, rtl: true), 'next');
    expect(await tap(tester, topLeft, layout: 1, inversion: 1), 'next');
    expect(await tap(tester, topLeft, layout: 1, inversion: 3), 'prev');
    expect(await tap(tester, center, layout: 1), 'ui');
  });

  testWidgets('Kindle, Edge and Right and Left place their zones', (
    tester,
  ) async {
    expect(await tap(tester, const Offset(200, 50), layout: 2), 'ui');
    expect(await tap(tester, left, layout: 2), 'prev');
    expect(await tap(tester, center, layout: 3), 'ui');
    expect(await tap(tester, const Offset(10, 280), layout: 3), 'prev');
    expect(await tap(tester, center, layout: 4), 'next');
  });

  testWidgets('a disabled layout, or tap zones off, only toggles the bars', (
    tester,
  ) async {
    expect(await tap(tester, left, layout: 5), 'ui');
    expect(await tap(tester, right, zones: false), 'ui');
  });
}
