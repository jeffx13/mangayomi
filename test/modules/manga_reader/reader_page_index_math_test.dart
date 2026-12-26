import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_page_index_math.dart';

void main() {
  group('Chapter-Aware Double Page Spreads (ReaderPageIndexMath)', () {
    final ch1 = Chapter(id: 101, mangaId: 101, name: 'Chapter 1');
    final ch2 = Chapter(id: 102, mangaId: 102, name: 'Chapter 2');

    UChapDataPreload makePage(
      Chapter ch,
      int pageIdx,
      int index, {
      double? width,
      double? height,
    }) {
      final p = UChapDataPreload(ch, null, null, null, index, null, pageIdx);
      p.loadedWidth = width;
      p.loadedHeight = height;
      return p;
    }

    UChapDataPreload makeTransition(Chapter cur, Chapter next, int pageIdx) {
      return UChapDataPreload.transition(
        currentChapter: cur,
        nextChapter: next,
        mangaName: 'Test Manga',
        pageIndex: pageIdx,
      );
    }

    test('Odd-length chapter endpoint does NOT pair with transition page', () {
      final pages = [
        makePage(ch1, 0, 0),
        makePage(ch1, 1, 1),
        makePage(ch1, 2, 2),
        makeTransition(ch1, ch2, 3),
        makePage(ch2, 4, 0),
        makePage(ch2, 5, 1),
      ];

      final spreads = ReaderPageIndexMath.buildSpreads(pages);
      expect(spreads.length, 4);

      // Chapter 1 first spread: pages 0 and 1
      expect(spreads[0], const DoublePageSpread(0, 1));
      // Chapter 1 last page: page 2 alone (NOT paired with transition!)
      expect(spreads[1], const DoublePageSpread(2));
      expect(spreads[1].isSingle, isTrue);
      // Transition page: index 3 stands alone
      expect(spreads[2], const DoublePageSpread(3));
      expect(spreads[2].isSingle, isTrue);
      // Chapter 2 spread: pages 4 and 5
      expect(spreads[3], const DoublePageSpread(4, 5));
    });

    test('Chapter-aware spreads with singleFirst = true', () {
      final pages = [
        makePage(ch1, 0, 0),
        makePage(ch1, 1, 1),
        makePage(ch1, 2, 2),
        makeTransition(ch1, ch2, 3),
        makePage(ch2, 4, 0),
        makePage(ch2, 5, 1),
      ];

      final spreads = ReaderPageIndexMath.buildSpreads(
        pages,
        singleFirst: true,
      );
      expect(spreads.length, 5);
      expect(spreads[0], const DoublePageSpread(0));
      expect(spreads[1], const DoublePageSpread(1, 2));
      expect(spreads[2], const DoublePageSpread(3));
      expect(spreads[3], const DoublePageSpread(4));
      expect(spreads[4], const DoublePageSpread(5));
    });

    test('Adjacent chapters without transition page never pair across chapter boundary', () {
      final pages = [makePage(ch1, 0, 0), makePage(ch2, 1, 0)];

      final spreads = ReaderPageIndexMath.buildSpreads(pages);
      expect(spreads.length, 2);
      expect(spreads[0], const DoublePageSpread(0));
      expect(spreads[1], const DoublePageSpread(1));
    });

    test(
      'ReaderPageIndexMath round-trip indexing with chapter transitions',
      () {
        final pages = [
          makePage(ch1, 0, 0),
          makePage(ch1, 1, 1),
          makePage(ch1, 2, 2),
          makeTransition(ch1, ch2, 3),
          makePage(ch2, 4, 0),
          makePage(ch2, 5, 1),
        ];

        final math = ReaderPageIndexMath(
          isDoublePageActive: true,
          singleFirst: false,
          pages: pages,
        );

        expect(math.pageViewPageCount, 4);

        // actualToPageViewIndex
        expect(math.actualToPageViewIndex(0), 0);
        expect(math.actualToPageViewIndex(1), 0);
        expect(math.actualToPageViewIndex(2), 1); // solo page 2
        expect(math.actualToPageViewIndex(3), 2); // transition page
        expect(math.actualToPageViewIndex(4), 3); // ch2 page 0
        expect(math.actualToPageViewIndex(5), 3); // ch2 page 1

        // pageViewToActualIndex
        expect(math.pageViewToActualIndex(0), 0);
        expect(math.pageViewToActualIndex(1), 2);
        expect(math.pageViewToActualIndex(2), 3);
        expect(math.pageViewToActualIndex(3), 4);

        // currentIndexLabel
        expect(math.currentIndexLabel(0), '1-2');
        expect(math.currentIndexLabel(1), '1-2');
        expect(math.currentIndexLabel(2), '3');
        expect(math.currentIndexLabel(3), ''); // transition page label is empty
        expect(math.currentIndexLabel(4), '1-2');
      },
    );

    test('Wide page (landscape spread) is isolated as a single spread', () {
      final pages = [
        makePage(ch1, 0, 0, width: 800, height: 1200),
        makePage(ch1, 1, 1, width: 2000, height: 1200),
        makePage(ch1, 2, 2, width: 800, height: 1200),
        makePage(ch1, 3, 3, width: 800, height: 1200),
      ];

      final spreads = ReaderPageIndexMath.buildSpreads(pages);
      expect(spreads.length, 3);
      expect(spreads[0], const DoublePageSpread(0));
      expect(spreads[0].isSingle, isTrue);
      expect(spreads[1], const DoublePageSpread(1));
      expect(spreads[1].isSingle, isTrue);
      expect(spreads[2], const DoublePageSpread(2, 3));
      expect(spreads[2].isSingle, isFalse);

      final math = ReaderPageIndexMath(
        isDoublePageActive: true,
        singleFirst: false,
        pages: pages,
      );

      expect(math.actualToPageViewIndex(0), 0);
      expect(math.actualToPageViewIndex(1), 1);
      expect(math.actualToPageViewIndex(2), 2);
      expect(math.actualToPageViewIndex(3), 2);

      expect(math.pageViewToActualIndex(0), 0);
      expect(math.pageViewToActualIndex(1), 1);
      expect(math.pageViewToActualIndex(2), 2);

      expect(math.currentIndexLabel(0), '1');
      expect(math.currentIndexLabel(1), '2');
      expect(math.currentIndexLabel(2), '3-4');
      expect(math.currentIndexLabel(3), '3-4');
    });

    test('Multiple wide pages in sequence are each isolated', () {
      final pages = [
        makePage(ch1, 0, 0, width: 2000, height: 1200),
        makePage(ch1, 1, 1, width: 1900, height: 1200),
        makePage(ch1, 2, 2, width: 800, height: 1200),
      ];

      final spreads = ReaderPageIndexMath.buildSpreads(pages);
      expect(spreads.length, 3);
      expect(spreads[0], const DoublePageSpread(0));
      expect(spreads[1], const DoublePageSpread(1));
      expect(spreads[2], const DoublePageSpread(2));
    });

    test(
      'Continuous chapter mode toggle preserves active page in chapter 2',
      () {
        final pages = [
          makePage(ch1, 0, 0),
          makePage(ch1, 1, 1),
          makePage(ch1, 2, 2),
          makePage(ch1, 3, 3),
          makeTransition(ch1, ch2, 4),
          makePage(ch2, 5, 0),
          makePage(ch2, 6, 1),
          makePage(ch2, 7, 2),
          makePage(ch2, 8, 3),
        ];

        // Spreads: 0-1, 2-3, the transition, 5-6, 7-8.
        final mathDouble = ReaderPageIndexMath(
          isDoublePageActive: true,
          singleFirst: false,
          pages: pages,
        );

        const int actualCh2Index = 6;
        final ch2Page = pages[actualCh2Index];
        expect(ch2Page.chapter?.id, ch2.id);
        expect(ch2Page.index, 1);

        final targetSpread = mathDouble.actualToPageViewIndex(actualCh2Index);
        expect(targetSpread, 3);
        expect(mathDouble.spreads[targetSpread].firstIndex, 5);
        expect(mathDouble.spreads[targetSpread].secondIndex, 6);

        final actualFromSpread = mathDouble.pageViewToActualIndex(targetSpread);
        expect(actualFromSpread, 5);
        expect(pages[actualFromSpread].chapter?.id, ch2.id);
      },
    );

    test('the last page on a spread is its second page, or the lone one', () {
      final pages = [
        makePage(ch1, 0, 0),
        makePage(ch1, 1, 1),
        makePage(ch1, 2, 2),
        makeTransition(ch1, ch2, 3),
      ];
      ReaderPageIndexMath math(bool double) => ReaderPageIndexMath(
        isDoublePageActive: double,
        singleFirst: false,
        pages: pages,
      );

      expect(math(true).lastActualIndexOnSpread(0), 1);
      expect(math(true).lastActualIndexOnSpread(1), 1);
      expect(math(true).lastActualIndexOnSpread(2), 2);
      expect(math(true).lastActualIndexOnSpread(3), 3);
      expect(math(false).lastActualIndexOnSpread(0), 0);
    });
  });

  group('one chapter of pages not yet measured', () {
    List<UChapDataPreload> chapter(int count) {
      final ch = Chapter(id: 1, mangaId: 1, name: 'Chapter 1');
      return [
        for (var i = 0; i < count; i++)
          UChapDataPreload(ch, null, null, null, i, null, i),
      ];
    }

    ReaderPageIndexMath math(int count, {required bool singleFirst}) =>
        ReaderPageIndexMath(
          isDoublePageActive: true,
          singleFirst: singleFirst,
          pages: chapter(count),
        );

    test('single first page: spreads, mapping and labels', () {
      final m = math(7, singleFirst: true);
      expect(m.pageViewPageCount, 4);
      expect(m.actualToPageViewIndex(2), 1);
      expect(m.pageViewToActualIndex(3), 5);
      expect(m.currentIndexLabel(0), '1');
      expect(m.currentIndexLabel(2), '2-3');
      expect(m.currentIndexLabel(6), '6-7');
    });

    test('an odd last page is labelled alone', () {
      final m = math(5, singleFirst: false);
      expect(m.currentIndexLabel(4), '5');
      expect(m.currentIndexLabel(1), '1-2');
    });

    test('empty and off mode', () {
      expect(math(0, singleFirst: true).pageViewPageCount, 0);
      final off = ReaderPageIndexMath(
        isDoublePageActive: false,
        singleFirst: true,
        pages: chapter(9),
      );
      expect(off.pageViewToActualIndex(4), 4);
      expect(off.currentIndexLabel(4), '5');
    });
  });
}
