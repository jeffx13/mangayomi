import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/novel_reader/novel_pages.dart';
import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_progress_slider.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_text_look.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

/// Nothing here saves a place.
class _Controller extends Fake implements NovelReaderController {}

final _html = '<p>The lantern swung above the door all night.</p>' * 80;

const NovelTextLook _look = (
  fontSize: 14,
  lineHeight: 1.5,
  padding: 16,
  fontFamily: null,
  removeExtraSpacing: false,
  textAlign: TextAlign.left,
  textColor: Colors.black,
  backgroundColor: Colors.white,
);

void main() {
  late NovelPlace place;
  late NovelPages pages;

  setUp(() {
    place = NovelPlace(
      _Controller(),
      Chapter(mangaId: 1, name: 'One'),
      openAt: 0,
    );
    pages = NovelPages(place);
  });
  tearDown(() {
    pages.dispose();
    place.dispose();
  });

  /// The pages cut to the room left, as the paged view cuts them.
  final cut = Expanded(
    child: LayoutBuilder(
      builder: (context, constraints) {
        pages.layout(context, _html, constraints.biggest, _look);
        return const SizedBox();
      },
    ),
  );

  testWidgets('the slider hears of pages cut after it was built', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Column(
            children: [
              NovelProgressSlider(
                place: place,
                pages: pages,
                paged: true,
                isDouble: false,
              ),
              cut,
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final count = pages.pagination!.pageCount;
    expect(count, greaterThan(1));
    expect(find.text('$count'), findsOneWidget);
  });

  testWidgets('a turned phone stays where it was scrolled to', (tester) async {
    void show(PageMode pageMode, ReaderMode readerMode) => pages.sync(
      pageMode: pageMode,
      readerMode: readerMode,
      autoScroll: ValueNotifier(false),
      stopAutoScroll: () {},
      startAutoScroll: () {},
    );
    await tester.pumpWidget(testApp(Column(children: [cut])));
    // Read in pages first, which are then left for scrolling.
    show(PageMode.onePage, ReaderMode.ltr);
    await tester.pumpWidget(
      testApp(
        SingleChildScrollView(
          controller: place.scrollController,
          child: const SizedBox(height: 5000),
        ),
      ),
    );
    show(PageMode.onePage, ReaderMode.verticalContinuous);
    await tester.pumpAndSettle();
    place.scrollController.jumpTo(2000);

    show(PageMode.doublePage, ReaderMode.verticalContinuous);
    tester.binding.scheduleFrame();
    await tester.pump();
    expect(place.scrollController.offset, 2000);
    await tester.pumpWidget(const SizedBox());
  });
}
