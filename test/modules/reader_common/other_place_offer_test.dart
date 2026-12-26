// The line that offers a place another device moved on to.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/reader_common/widgets/other_place_offer.dart';
import 'package:mangayomi/services/sync/pulled_places.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

PulledPlace _place(int chapter, {bool current = false, String? device}) =>
    PulledPlace(
      mangaId: 1,
      chapterId: chapter,
      current: current,
      device: device,
      lastPageRead: '13',
    );

void main() {
  var went = 0;

  Future<void> pump(WidgetTester tester, {int page = 2}) => tester.pumpWidget(
    testApp(
      Scaffold(
        body: OtherPlaceOffer(
          mangaId: 1,
          chapterId: 10,
          here: page,
          offer: (place) => (
            place: 'Page 14 of ${place.chapterId}',
            go: () => went++,
            back: null,
            backTo: null,
          ),
        ),
      ),
    ),
  );

  setUp(() {
    went = 0;
    pulledPlaces.value = const [];
  });

  testWidgets('it offers, goes only on a tap, and goes away with a page turn', (
    tester,
  ) async {
    await pump(tester);
    pulledPlaces.value = [_place(10, device: 'PC')];
    await tester.pump();
    expect(find.text('Page 14 of 10 on your PC'), findsOneWidget);
    expect(went, 0);
    await tester.tap(find.text('Go there'));
    await tester.pump();
    expect(went, 1);
    expect(find.text('Go there'), findsNothing);

    pulledPlaces.value = [_place(10)];
    await tester.pump();
    expect(find.text('Page 14 of 10 on your other device'), findsOneWidget);
    await pump(tester, page: 3);
    await tester.pump();
    expect(find.text('Go there'), findsNothing);
  });

  testWidgets('where the title went goes before the chapter open, and another '
      'title is left alone', (tester) async {
    await pump(tester);
    pulledPlaces.value = [
      const PulledPlace(mangaId: 2, chapterId: 10, current: true),
    ];
    await tester.pump();
    expect(find.text('Go there'), findsNothing);
    pulledPlaces.value = [_place(10), _place(11, current: true)];
    await tester.pump();
    expect(find.textContaining('of 11'), findsOneWidget);
  });
}
