import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga_reader/managers/chapter_preload_manager.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';

final ch1 = Chapter(id: 101, mangaId: 1, name: 'Chapter 1', url: '/c1');
final ch2 = Chapter(id: 102, mangaId: 1, name: 'Chapter 2', url: '/c2');

UChapDataPreload page(Chapter ch, int index, {bool wide = false}) =>
    UChapDataPreload(ch, null, null, null, index, null, index)
      ..loadedWidth = wide ? 2000 : 1000
      ..loadedHeight = 1400;

List<UChapDataPreload> chapterPages(Chapter ch, int count, {int? wideAt}) => [
  for (var i = 0; i < count; i++) page(ch, i, wide: i == wideAt),
];

UChapDataPreload transition() => UChapDataPreload.transition(
  currentChapter: ch1,
  nextChapter: ch2,
  mangaName: 'Manga',
  pageIndex: 0,
);

GetChapterPagesModel _model(List<UChapDataPreload> pages) =>
    GetChapterPagesModel(
      path: null,
      pageUrls: [],
      isLocaleList: [],
      uChapDataPreload: pages,
      localImagePaths: [],
    );

Image _picture() {
  final recorder = PictureRecorder();
  Canvas(recorder);
  return recorder.endRecording().toImageSync(1, 1);
}

ReaderPageIndexMath doublePage(List<UChapDataPreload> pages) =>
    ReaderPageIndexMath(
      isDoublePageActive: true,
      singleFirst: false,
      pages: pages,
    );

void main() {
  group('page counter in double-page mode', () {
    test('a page of the next chapter is labelled from its own spread', () {
      // Slot 5 of the list is the transition, not chapter 2's page 6.
      final pages = [
        ...chapterPages(ch1, 5),
        transition(),
        ...chapterPages(ch2, 8),
      ];

      final math = doublePage(pages);

      expect(math.chapterPageLabel(5, ch2.id), '5-6');
      expect(math.chapterPageLabel(0, ch2.id), '1-2');
    });

    test('a wide page earlier in the list does not shift the next chapter', () {
      final pages = [
        ...chapterPages(ch1, 6, wideAt: 2),
        transition(),
        ...chapterPages(ch2, 6),
      ];

      // Chapter 1's own spreads are 1-2, 3, 4-5, 6; chapter 2 pairs from 1.
      expect(doublePage(pages).chapterPageLabel(2, ch2.id), '3-4');
    });

    test('single-page mode shows the page number as is', () {
      final pages = chapterPages(ch1, 4);
      final math = ReaderPageIndexMath(
        isDoublePageActive: false,
        singleFirst: false,
        pages: pages,
      );

      expect(math.chapterPageLabel(2, ch1.id), '3');
    });

    test('a page that is not loaded falls back to its number', () {
      expect(doublePage(chapterPages(ch1, 4)).chapterPageLabel(9, 999), '10');
    });
  });

  group('the end of a chapter in a strip', () {
    final pages = [
      ...chapterPages(ch1, 3),
      transition(),
      ...chapterPages(ch2, 2),
    ];

    test('is seen once what follows the last page is on screen', () {
      expect(chapterEndShown(pages, 1, 2, atEnd: false), isFalse);
      expect(chapterEndShown(pages, 1, 3, atEnd: false), isTrue);
      // Reading chapter 2, its own end counts.
      expect(chapterEndShown(pages, 4, 5, atEnd: false), isFalse);
    });

    test('is seen with the strip scrolled to its end', () {
      expect(chapterEndShown(pages, 4, 5, atEnd: true), isTrue);
    });

    test('is not seen while the last page has yet to load', () {
      final loading = chapterPages(ch1, 3)..last.loadedHeight = null;
      expect(chapterEndShown(loading, 0, 2, atEnd: true), isFalse);
    });
  });

  group('cutting a page in parts', () {
    const halves = [
      Rect.fromLTWH(0, 0, 1000, 1400),
      Rect.fromLTWH(1000, 0, 1000, 1400),
    ];

    test('every later page moves one slot down', () {
      final manager = ChapterPreloadManager()..initialize(chapterPages(ch1, 4));
      final wide = manager.pages[1];

      manager.cutPage(1, halves);

      expect(manager.pages, hasLength(5));
      expect(manager.pages.map((p) => p.pageIndex), [0, 1, 2, 3, 4]);
      // The pages after the split still know which page of the chapter
      // they are.
      expect(manager.pages.map((p) => p.index), [0, 1, 1, 2, 3]);
      expect(manager.pages, isNot(contains(wide)));
    });

    test('the two halves get different widget keys', () {
      final manager = ChapterPreloadManager()..initialize(chapterPages(ch1, 2));
      manager.cutPage(1, halves);

      expect({for (final page in manager.pages) page.widgetKey}, hasLength(3));
      expect(manager.pages.first.widgetKey, '101-0');
    });

    test('put back together, each page is whole and where it was', () {
      final manager = ChapterPreloadManager()..initialize(chapterPages(ch1, 4));
      manager
        ..cutPage(2, halves)
        ..cutPage(1, halves);
      expect(manager.pages, hasLength(6));

      manager.joinCutPages();

      expect(manager.pages.map((p) => p.index), [0, 1, 2, 3]);
      expect(manager.pages.map((p) => p.pageIndex), [0, 1, 2, 3]);
      expect(manager.pages.map((p) => p.srcRect).nonNulls, isEmpty);
      expect(manager.pages[1].imageSize, const Size(2000, 1400));
    });
  });

  test('cropped anew, every page is measured again', () {
    final manager = ChapterPreloadManager()..initialize(chapterPages(ch1, 2));

    manager.forgetDecodedPages();

    expect(manager.pages.map((p) => p.loadedWidth).nonNulls, isEmpty);
    expect(manager.pages.map((p) => p.loadedHeight).nonNulls, isEmpty);
  });

  group('preloading', () {
    test('the next chapter follows at once', () async {
      final manager = ChapterPreloadManager()..initialize(chapterPages(ch1, 3));

      final added = await manager.preloadNextChapter(
        _model(chapterPages(ch2, 2)),
        ch1,
      );

      expect(added, isTrue);
      expect(manager.pages.map((p) => p.chapter?.id), [
        for (var i = 0; i < 3; i++) 101,
        102,
        102,
      ]);
    });

    test('with something to say between them, a page says it', () async {
      final manager = ChapterPreloadManager()..initialize(chapterPages(ch1, 3));

      final added = await manager.preloadNextChapter(
        _model(chapterPages(ch2, 2)),
        ch1,
        toSay: true,
      );

      expect(added, isTrue);
      expect(manager.pages[3].isTransitionPage, isTrue);
      expect(manager.pages.sublist(4).map((p) => p.chapter?.id), [102, 102]);
      expect(manager.pages.sublist(4).map((p) => p.pageIndex), [4, 5]);
    });

    test(
      'only the chapters around the current one keep their images',
      () async {
        final ch3 = Chapter(id: 103, mangaId: 1, name: 'Chapter 3', url: '/c3');
        final ch4 = Chapter(id: 104, mangaId: 1, name: 'Chapter 4', url: '/c4');
        final manager = ChapterPreloadManager()
          ..initialize(chapterPages(ch1, 2));
        for (final ch in [ch2, ch3, ch4]) {
          await manager.preloadNextChapter(_model(chapterPages(ch, 2)), ch1);
        }

        for (final page in manager.pages.where((p) => !p.isTransitionPage)) {
          page.decodedImage = _picture();
        }

        manager.evictOldChapters(ch3);

        expect(
          {
            for (final page in manager.pages)
              if (page.decodedImage != null) page.chapter?.id,
          },
          {102, 103, 104},
        );
        expect(manager.isChapterLoaded(ch1), isTrue);
      },
    );

    test('a next chapter that did not load leaves the way on to it', () async {
      final manager = ChapterPreloadManager()..initialize(chapterPages(ch1, 3));

      expect(manager.addNextChapterTransition(ch1, ch2), isTrue);
      expect(manager.pages.last.nextChapter, ch2);
      expect(manager.addNextChapterTransition(ch1, ch2), isFalse);

      // Loaded after all, its pages follow the same transition page.
      await manager.preloadNextChapter(_model(chapterPages(ch2, 2)), ch1);
      expect(manager.pages.where((p) => p.isTransitionPage), hasLength(1));
      expect(manager.pages, hasLength(6));
    });
  });
}
