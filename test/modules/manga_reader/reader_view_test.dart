import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/image_view_vertical.dart';
import 'package:mangayomi/modules/manga_reader/image_view_webtoon.dart';
import 'package:mangayomi/modules/manga_reader/manga_reader_view.dart';
import 'package:mangayomi/modules/manga_reader/providers/manga_reader_provider.dart';
import 'package:mangayomi/modules/manga_reader/reader_view.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_grid.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_indicator.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_top_bar.dart';
import 'package:mangayomi/modules/manga_reader/widgets/strip_zoom.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/lookup/page_lookup.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/manga_reader/words/page_texts.dart';
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';
import 'package:mangayomi/services/picture_text/picture_reader.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_transition_page.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/router/router.dart' show transitionPage;
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';

/// Two frames of one pixel.
final _animatedGif = base64Decode(
  'R0lGODlhAQABAIAAAAAAAP///yH/C05FVFNDQVBFMi4wAwEAAAAh+QQACgAAACwAAAAAAQAB'
  'AAACAkQBACH5BAAKAAAALAAAAAABAAEAAAICTAEAOw==',
);

void main() {
  late Directory directory;

  setUpAll(() async {
    KeepAwake.apply = (_) async {};
    // A phone's reader: no window to ask about.
    debugPlatformOverride = TargetPlatform.iOS;
  });

  /// Says the network changed, to what connects.
  MockStreamHandlerEventSink? network;

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(
            onListen: (_, events) {
              network = events;
            },
          ),
        );
    directory = testFolder();
    await openTestDb();
  });

  test('the one default of before is manga\'s, unless never changed', () async {
    ReaderMode manga() {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      return container.read(defaultReadingModeStateProvider);
    }

    expect(manga(), ReaderMode.rtl);
    await isar.writeTxn(
      () async => isar.settings.put(
        (await isar.settings.get(227))!..defaultReaderMode = ReaderMode.webtoon,
      ),
    );
    expect(manga(), ReaderMode.webtoon);
  });

  /// Opens the reader at page 2 of a chapter of three pages [height] pixels
  /// tall and 20 wide, of a series with no genres.
  Future<Chapter> open(
    WidgetTester tester, {
    required int height,
    ReaderMode? picked,
    bool knownStrip = false,
    bool moving = false,
    Locale locale = const Locale('en'),
    GoRouter? router,
    int? id,
    double? leftAt,
    bool scrolling = false,
    ReadPicture? reader,
    List<String>? translated,
    bool unreachable = false,
  }) async {
    final manga = Manga(
      id: id,
      source: 'src',
      author: null,
      artist: null,
      genre: [],
      imageUrl: null,
      lang: 'en',
      link: null,
      name: 'Series',
      status: Status.unknown,
      description: null,
      sourceId: 1,
      isLocalArchive: true,
    );
    late Chapter chapter;
    isar.writeTxnSync(() {
      isar.mangas.putSync(manga);
      chapter = Chapter(mangaId: manga.id, name: 'Chapter 1', lastPageRead: '2')
        ..manga.value = manga;
      if (leftAt != null) {
        chapter
          ..pageSpot = leftAt
          ..pageSpotAt = chapter.updatedAt;
      }
      isar.chapters.putSync(chapter);
      chapter.manga.saveSync();
      final settings = isar.settings.getSync(227)!;
      isar.settings.putSync(
        settings
          ..personalReaderModeList = [
            if (picked != null)
              PersonalReaderMode()
                ..mangaId = manga.id
                ..readerMode = picked,
          ]
          ..longStripTitles = [if (knownStrip) manga.id!]
          ..autoScrollPages = [
            if (scrolling)
              AutoScrollPages(
                mangaId: manga.id,
                autoScroll: true,
                pageOffset: 1,
              ),
          ],
      );
    });
    final png = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.white, BlendMode.src);
      final image = await recorder.endRecording().toImage(20, height);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!;
    });
    final bytes = moving ? _animatedGif : png!.buffer.asUint8List();
    final files = [
      for (var i = 0; i < 3; i++)
        File('${directory.path}/$i.png')..writeAsBytesSync(bytes),
    ];
    final model = GetChapterPagesModel(
      path: directory,
      pageUrls: [for (var i = 0; i < 3; i++) PageUrl('')],
      isLocaleList: [true, true, true],
      uChapDataPreload: [],
      localImagePaths: [for (final file in files) file.path],
    );
    model.uChapDataPreload.addAll([
      for (final (i, file) in files.indexed)
        UChapDataPreload(
          chapter,
          directory,
          null,
          true,
          i,
          model,
          i,
          localImagePath: file.path,
        ),
    ]);
    final gallery = MangaChapterPageGallery(
      chapter: chapter,
      chapterUrlModel: model,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (reader != null) readPictureProvider.overrideWithValue(reader),
          if (translated != null)
            translatePageProvider.overrideWithValue((
              lines, {
              required by,
              required lang,
              required target,
              required o,
              stop,
            }) async {
              translated.addAll(lines);
              return (
                done: <String, String>{
                  if (!unreachable)
                    for (final line in lines) line: 'übersetzt',
                },
                failure: unreachable
                    ? const TranslateFailure('google', 'reach')
                    : null,
              );
            }),
        ],
        child: router == null
            ? testApp(
                gallery,
                theme: testTheme(brightness: Brightness.dark),
                locale: locale,
              )
            : testRouterApp(router, locale: locale),
      ),
    );
    if (router != null) {
      unawaited(router.push('/reader', extra: gallery));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    return chapter;
  }

  /// Lets the app's writes reach the database. The queue may hand on to the
  /// real clock, and history reads before it writes, so it fills again.
  Future<void> written(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      var done = false;
      unawaited(dbWriteQueue.run(() => done = true));
      await pumpUntil(tester, () => done);
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    await written(tester);
    // The queue outlives the test: its last future has to be the real clock's.
    await tester.runAsync(() async => unawaited(dbWriteQueue.run(() {})));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await unmountAndClose(tester, isar);
  }

  testWidgets('tall pages turn the paged default into one strip, at the page '
      'read, and save nothing', (tester) async {
    await open(tester, height: 80);
    expect(find.byType(PageView), findsOneWidget);

    await pumpUntil(
      tester,
      () => find.byType(ImageViewWebtoon).evaluate().isNotEmpty,
    );
    final strip = tester.widget<ImageViewWebtoon>(
      find.byType(ImageViewWebtoon),
    );
    expect(strip.readerMode, ReaderMode.webtoon);
    expect(strip.initialScrollIndex, 1);
    final settings = isar.settings.getSync(227)!;
    expect(settings.personalReaderModeList, isEmpty);
    expect(settings.longStripTitles, [isar.mangas.where().findFirstSync()!.id]);
    // Scrolled, it also closes cleanly.
    await tester.drag(find.byType(ImageViewWebtoon), const Offset(0, -100));
    await tester.pump(const Duration(milliseconds: 500));
    await close(tester);
  });

  testWidgets('a title known for a long strip opens as one', (tester) async {
    await open(tester, height: 20, knownStrip: true);
    expect(find.byType(ImageViewWebtoon), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    await close(tester);
  });

  testWidgets('a mode picked for the title stays', (tester) async {
    // A long strip told by its pages is remembered for the whole run, so this
    // title takes an id that no test before it had.
    await open(tester, height: 80, picked: ReaderMode.ltr, id: 9);
    // The pages have told their shapes by then, which changes nothing here.
    await pumpUntil(
      tester,
      () => isar.settings.getSync(227)!.longStripTitles!.isNotEmpty,
      what: 'the pages to tell a long strip',
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PageView), findsOneWidget);
    expect(find.byType(ImageViewWebtoon), findsNothing);
    await close(tester);
  });

  testWidgets('a default reading mode changed while reading changes the '
      'title too', (tester) async {
    await open(tester, height: 20, knownStrip: true);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PageView), findsNothing);

    ProviderScope.containerOf(
      tester.element(find.byType(MangaChapterPageGallery)),
    ).read(stripReadingModeStateProvider.notifier).set(ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PageView), findsOneWidget);
    await close(tester);
  });

  testWidgets('a moving page moves in a strip too', (tester) async {
    await open(tester, height: 20, picked: ReaderMode.webtoon, moving: true);
    await pumpUntil(
      tester,
      () => find
          .descendant(
            of: find.byType(ImageViewWebtoon),
            matching: find.byType(Image),
          )
          .evaluate()
          .isNotEmpty,
    );
    await close(tester);
  });

  testWidgets('a tall page shown in slices has no gap through it', (
    tester,
  ) async {
    await open(tester, height: 100, picked: ReaderMode.verticalContinuous);
    final parts = find.byType(ImageViewVertical, skipOffstage: false);
    List<UChapDataPreload> shown() => [
      for (final part in tester.widgetList<ImageViewVertical>(parts)) part.data,
    ];
    await pumpUntil(
      tester,
      () => shown().length > 1 && shown()[1].srcRect != null,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(shown()[1].index, shown()[0].index);
    expect(tester.getRect(parts.at(1)).top, tester.getRect(parts.at(0)).bottom);
    await close(tester);
  });

  testWidgets('a tall page is cut in slices with its borders cropped too', (
    tester,
  ) async {
    isar.writeTxnSync(
      () => isar.settings.putSync(
        isar.settings.getSync(227)!..cropBorders = true,
      ),
    );
    await open(tester, height: 100, picked: ReaderMode.verticalContinuous);
    final part = tester.widget<ImageViewVertical>(
      find.byType(ImageViewVertical, skipOffstage: false).first,
    );
    // The size the decoder tells of the cropped picture.
    expect(part.onImageSize!(20, 90), isTrue);
    await tester.pump();
    await close(tester);
  });

  /// Where the default tap zones are on the test's 800x600 screen.
  const previous = Offset(60, 300);
  const middle = Offset(400, 300);
  const next = Offset(740, 300);

  Future<void> tapAt(WidgetTester tester, Offset spot) async {
    await tester.tapAt(spot);
    // Past the double tap a page waits for, and the turn after it.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  for (final over in [true, false]) {
    testWidgets('the title in the bar goes to the title\'s page, opened from '
        '${over ? 'it' : 'elsewhere'}', (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Text('library')),
          // As the app's router builds it: a page without a name.
          GoRoute(
            path: '/manga-reader/detail',
            pageBuilder: (_, state) => transitionPage(
              key: state.pageKey,
              child: const Text('its page'),
            ),
          ),
          GoRoute(
            path: '/reader',
            builder: (_, state) => state.extra! as Widget,
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(child: testRouterApp(router)));
      Future<void> settled() async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }

      if (over) {
        // The title the reader is about to open.
        final id = isar.mangas.countSync() + 1;
        unawaited(router.push('/manga-reader/detail', extra: id));
        await settled();
      }
      await open(tester, height: 30, picked: ReaderMode.ltr, router: router);
      await tapAt(tester, middle);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Series'));
      await settled();
      expect(find.byType(MangaChapterPageGallery), findsNothing);
      expect(find.text('its page'), findsOneWidget);
      // One step back, never the same page twice.
      router.pop();
      await settled();
      expect(find.text('library'), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('the bar\'s Scroll button lights as auto-scroll is switched on', (
    tester,
  ) async {
    await open(tester, height: 100, picked: ReaderMode.webtoon);
    await tester.pump(const Duration(seconds: 1));
    await tapAt(tester, middle);
    await tester.pump(const Duration(seconds: 1));
    bool? lit() => tester
        .widget<ReaderBottomBar>(find.byType(ReaderBottomBar))
        .actions
        .firstWhere((action) => action.id == 'autoScroll')
        .on;
    expect(lit(), isFalse);

    await tester.tap(find.text('Scroll'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(Switch));
    await tester.pump(const Duration(milliseconds: 100));

    expect(lit(), isTrue);
    await tester.tap(find.byType(Switch));
    await close(tester);
  });

  testWidgets('"Use the default" turns the open reader to it at once', (
    tester,
  ) async {
    await open(tester, height: 20, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PageView), findsOneWidget);
    await tapAt(tester, middle);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Mode'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Use the default'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(PageView), findsNothing);
    await close(tester);
  });

  testWidgets('auto-scroll takes up again back in a strip', (tester) async {
    await open(tester, height: 100, knownStrip: true);
    await tester.pump(const Duration(seconds: 1));
    await tapAt(tester, middle);
    await tester.tap(find.text('Scroll'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(Switch));
    await tester.pump(const Duration(milliseconds: 100));

    final kinds = ProviderScope.containerOf(
      tester.element(find.byType(MangaChapterPageGallery)),
    ).read(stripReadingModeStateProvider.notifier);
    for (final mode in [ReaderMode.ltr, ReaderMode.webtoon]) {
      kinds.set(mode);
      await tester.pump(const Duration(seconds: 1));
    }
    double offset() => tester
        .widget<ImageViewWebtoon>(find.byType(ImageViewWebtoon))
        .scrollController
        .offset;
    Future<double> moved() async {
      final before = offset();
      // Shorter than a hold.
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      return offset() - before;
    }

    expect(await moved(), greaterThan(0));
    // Under a finger the strip stands still, or a held word would be gone.
    await tapAt(tester, middle);
    final finger = await tester.startGesture(middle);
    final under = await moved();
    // Lifted, it was a tap, which takes the bars away.
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    final after = await moved();
    await tapAt(tester, middle);
    await tester.tap(find.text('Scroll'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(Switch));
    expect((under, after > 0), (0, true));
    await close(tester);
  });

  testWidgets('a title that scrolls by itself opens where it was left', (
    tester,
  ) async {
    await open(
      tester,
      height: 100,
      knownStrip: true,
      leftAt: 0.5,
      scrolling: true,
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Half way down the second page, of pages 4000 tall, and a little on.
    final strip = tester.widget<ImageViewWebtoon>(
      find.byType(ImageViewWebtoon),
    );
    expect(strip.scrollController.offset, inExclusiveRange(6000, 6100));
    await close(tester);
  });

  testWidgets('a tall last page ends its chapter with its end on screen, not '
      'with its start', (tester) async {
    final chapter = await open(
      tester,
      height: 100,
      knownStrip: true,
      leftAt: 0.5,
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    final scroll = tester
        .widget<ImageViewWebtoon>(find.byType(ImageViewWebtoon))
        .scrollController;
    Future<Chapter> at(double offset) async {
      scroll.jumpTo(offset);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 5));
      await written(tester);
      return isar.chapters.getSync(chapter.id!)!;
    }

    // Until it is scrolled by hand, the strip stays where it opened.
    final finger = await tester.startGesture(middle);
    for (var i = 0; i < 4; i++) {
      await finger.moveBy(const Offset(0, -30));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    // Its three pages are 4000 tall each, the window 600.
    final inside = await at(9000);
    expect((inside.isRead, inside.lastPageRead), (false, '3'));
    expect(inside.pageSpot, closeTo(0.25, 0.01));

    final over = await at(scroll.position.maxScrollExtent);
    expect((over.isRead, over.lastPageRead), (true, '1'));
    await close(tester);
  });

  testWidgets('a mode turns the same way in a language read from the right', (
    tester,
  ) async {
    await open(
      tester,
      height: 30,
      picked: ReaderMode.ltr,
      locale: const Locale('ar'),
    );
    await tester.pump(const Duration(seconds: 1));
    final pages = find.byType(PageView);
    int page() => tester.widget<PageView>(pages).controller!.page!.round();

    await tapAt(tester, next);
    expect(page(), 2);
    await tester.fling(pages, const Offset(300, 0), 1000);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(page(), 1);
    await close(tester);
  });

  testWidgets('a screen reader gets three named zones and hears the page', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        if (message case {
          'type': 'announce',
          'data': {'message': String text},
        }) {
          said.add(text);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    final handle = tester.ensureSemantics();
    await open(tester, height: 30, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    for (final name in ['Previous', 'Menu', 'Next']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(label: name, isButton: true, hasTapAction: true),
      );
    }
    said.clear();
    tester.semantics.tap(find.semantics.byLabel('Next'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(said, ['Page 3 of 3']);

    // With the bars up the columns lie between them.
    tester.semantics.tap(find.semantics.byLabel('Menu'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final menu = tester.getRect(find.bySemanticsLabel('Menu'));
    expect(
      menu.top,
      greaterThanOrEqualTo(tester.getRect(find.byType(ReaderTopBar)).bottom),
    );
    expect(
      menu.bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(ReaderBottomBar)).top),
    );
    handle.dispose();
    await close(tester);
  });

  testWidgets('glanced at after the app was away, nothing is dated anew', (
    tester,
  ) async {
    final chapter = await open(tester, height: 30, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 6));
    await written(tester);
    Future<void> away() async {
      const states = [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ];
      states.forEach(tester.binding.handleAppLifecycleStateChanged);
      await written(tester);
      for (final state in [
        ...states.reversed.skip(1),
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await written(tester);
    }

    (int?, String?) dates() => (
      isar.chapters.getSync(chapter.id!)!.updatedAt,
      historyRepository.findFirstByMangaId(chapter.mangaId)!.date,
    );
    final opened = dates();
    await away();
    expect(dates(), opened);

    await tester.tapAt(next);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    await away();
    expect(dates().$1, greaterThan(opened.$1!));
    expect(int.parse(dates().$2!), greaterThan(int.parse(opened.$2!)));
    await close(tester);
  });

  testWidgets('with less motion asked for, a page turns at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, height: 30, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(next);
    // Past the double tap a page waits for, and no time for a slide.
    await tester.pump(const Duration(milliseconds: 400));
    final view = tester.widget<PageView>(find.byType(PageView));
    expect(view.controller!.page, 2);
    await close(tester);
  });

  testWidgets('a right click on a page and the menu open what can be done '
      'with it', (tester) async {
    await open(tester, height: 30, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    Future<void> sheetOpens() =>
        pumpUntil(tester, () => find.text('Share').evaluate().isNotEmpty);

    await tester.tapAt(middle, buttons: kSecondaryButton);
    await sheetOpens();
    await tester.tapAt(const Offset(400, 10));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Share'), findsNothing);

    await tapAt(tester, middle);
    await tester.tap(find.byType(ShioriMenuButton));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Page options'));
    await sheetOpens();
    await close(tester);
  });

  final padlock = find.byKey(const ValueKey('reader-unlock'));

  testWidgets('locked, the zones still turn and every other touch only shows '
      'the padlock', (tester) async {
    await open(tester, height: 30, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    double page() =>
        tester.widget<PageView>(find.byType(PageView)).controller!.page!;

    await tapAt(tester, middle);
    await tester.tap(find.byTooltip('Lock'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(readerLock.locked.value, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester.widget<ShioriToastCard>(find.byType(ShioriToastCard)).message,
      startsWith('Screen locked'),
    );
    expect(find.byTooltip('Lock').hitTestable(), findsNothing);

    await tapAt(tester, next);
    expect(page(), 2);
    await tapAt(tester, previous);
    expect(page(), 1);
    expect(padlock, findsNothing);

    await tapAt(tester, middle);
    expect(padlock, findsOneWidget);
    expect(find.byTooltip('Lock').hitTestable(), findsNothing);
    expect(page(), 1);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(padlock, findsNothing);

    // Held, the page's own menu stays shut.
    await tester.longPressAt(middle);
    await tester.pump(const Duration(milliseconds: 500));
    expect(padlock, findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);

    await tester.tap(padlock);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(readerLock.locked.value, isFalse);
    expect(padlock, findsNothing);
    expect(find.byTooltip('Lock').hitTestable(), findsOneWidget);
    await close(tester);
  });

  testWidgets('read right to left, the grid of pages turns forward and back', (
    tester,
  ) async {
    await open(tester, height: 30, picked: ReaderMode.rtl);
    await tester.pump(const Duration(seconds: 1));
    double page() =>
        tester.widget<PageView>(find.byType(PageView)).controller!.page!;

    Future<void> goTo(String number) async {
      await tester.tap(find.byTooltip('All pages'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(
        find.descendant(of: find.byType(PageGrid), matching: find.text(number)),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(PageGrid), findsNothing);
    }

    await tapAt(tester, middle);
    expect(page(), 1);
    await goTo('3');
    expect(page(), 2);
    await goTo('1');
    expect(page(), 0);
    await close(tester);
  });

  testWidgets('zoomed, a strip read from the right follows the finger past '
      'the edge of the page', (tester) async {
    await open(tester, height: 10, picked: ReaderMode.horizontalContinuousRTL);
    await tester.pump(const Duration(seconds: 1));
    double offset() => tester
        .widget<ImageViewWebtoon>(find.byType(ImageViewWebtoon))
        .scrollController
        .offset;
    await tester.tapAt(middle);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(middle);
    await tester.pump(const Duration(seconds: 1));

    final before = offset();
    // Further than the zoomed page reaches: the rest moves the strip on.
    await tester.timedDragFrom(
      middle,
      const Offset(380, 0),
      const Duration(seconds: 1),
    );
    await tester.timedDragFrom(
      middle,
      const Offset(380, 0),
      const Duration(seconds: 1),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(offset(), greaterThan(before));
    await close(tester);
  });

  testWidgets('a strip is zoomed from the keyboard and with Ctrl and the '
      'wheel, which then doesn\'t scroll it', (tester) async {
    await open(tester, height: 80, picked: ReaderMode.webtoon);
    await tester.pump(const Duration(seconds: 1));
    double scale() => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(StripZoom),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .getMaxScaleOnAxis();
    double offset() => tester
        .widget<ImageViewWebtoon>(find.byType(ImageViewWebtoon))
        .scrollController
        .offset;

    Future<void> zoomed() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await zoomed();
    expect(scale(), closeTo(1.5, 0.01));
    await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
    await zoomed();
    expect(scale(), closeTo(1, 0.01));

    final before = offset();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    final mouse = TestPointer(1, PointerDeviceKind.mouse)..hover(middle);
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
    await zoomed();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(scale(), closeTo(1.2, 0.01));
    expect(offset(), before);
    await close(tester);
  });

  testWidgets('a TV remote opens the bars with OK, moves about on them and '
      'puts them away with Back', (tester) async {
    debugIsTvOverride = true;
    addTearDown(() => debugIsTvOverride = null);
    await open(tester, height: 20, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    bool onBars() =>
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<ReaderChromeGate>() !=
        null;
    final page = tester.widget<PageView>(find.byType(PageView)).controller!;
    Future<void> turned() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    // Frame by frame, as the bars fade in.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(onBars(), isTrue);
    final at = page.page;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await turned();
    expect(page.page, at, reason: 'the arrows are the bars\'');
    // Down from the top, past the page slider, to the buttons under it.
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await turned();
    }
    expect(page.page, at);
    expect(
      FocusManager.instance.primaryFocus!.rect.top,
      greaterThan(500),
      reason: 'on the bottom row',
    );

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(onBars(), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await turned();
    expect(page.page, isNot(at));
    await close(tester);
  });

  testWidgets("locked, a strip's zones still move it, and closing it unlocks", (
    tester,
  ) async {
    await open(tester, height: 80, picked: ReaderMode.webtoon);
    await tester.pump(const Duration(seconds: 1));
    double offset() => tester
        .widget<ImageViewWebtoon>(find.byType(ImageViewWebtoon))
        .scrollController
        .offset;

    await tapAt(tester, middle);
    await tester.tap(find.byTooltip('Lock'));
    await tester.pump(const Duration(seconds: 1));

    final before = offset();
    await tapAt(tester, next);
    await tester.pump(const Duration(seconds: 1));
    final further = offset();
    expect(further, greaterThan(before));
    await tapAt(tester, previous);
    await tester.pump(const Duration(seconds: 1));
    expect(offset(), lessThan(further));
    expect(padlock, findsNothing);

    await tapAt(tester, middle);
    expect(padlock, findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));

    final still = offset();
    await tester.drag(find.byType(ImageViewWebtoon), const Offset(0, -200));
    await tester.pump(const Duration(seconds: 1));
    expect(offset(), greaterThan(still));

    await close(tester);
    expect(readerLock.locked.value, isFalse);
  });

  /// Opens chapter [at] (from 0) of a series whose chapters have as many pages
  /// as [chapters] says, each saved where [places] says, read left to right.
  Future<List<int>> openSeries(
    WidgetTester tester, {
    required List<int> chapters,
    int at = 0,
    List<String>? places,
    List<String>? names,
    PageMode? pageMode,
  }) async {
    final manga = Manga(
      source: 'src',
      author: null,
      artist: null,
      genre: [],
      imageUrl: null,
      lang: 'en',
      link: null,
      name: 'Series',
      status: Status.unknown,
      description: null,
      sourceId: 1,
      isLocalArchive: true,
    );
    final ids = <int>[];
    isar.writeTxnSync(() {
      isar.mangas.putSync(manga);
      for (var i = 0; i < chapters.length; i++) {
        final chapter = Chapter(
          mangaId: manga.id,
          name: names?[i] ?? 'Chapter ${i + 1}',
          lastPageRead: places?[i] ?? '1',
        )..manga.value = manga;
        ids.add(isar.chapters.putSync(chapter));
        chapter.manga.saveSync();
      }
      final settings = isar.settings.getSync(227)!;
      isar.settings.putSync(
        settings
          ..personalReaderModeList = [
            PersonalReaderMode()
              ..mangaId = manga.id
              ..readerMode = ReaderMode.ltr,
          ]
          ..personalPageModeList = [
            if (pageMode != null)
              PersonalPageMode()
                ..mangaId = manga.id
                ..pageMode = pageMode,
          ],
      );
    });
    final png = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.white, BlendMode.src);
      final image = await recorder.endRecording().toImage(20, 30);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!;
    });
    final file = File('${directory.path}/page.png')
      ..writeAsBytesSync(png!.buffer.asUint8List());
    // Anew at every asking: a reader that closes empties its pages.
    GetChapterPagesModel pagesOf(int id) {
      final chapter = isar.chapters.getSync(id)!;
      final count = chapters[ids.indexOf(id)];
      final model = GetChapterPagesModel(
        path: directory,
        pageUrls: [for (var i = 0; i < count; i++) PageUrl('')],
        isLocaleList: [for (var i = 0; i < count; i++) true],
        uChapDataPreload: [],
        localImagePaths: [for (var i = 0; i < count; i++) file.path],
      );
      model.uChapDataPreload.addAll([
        for (var i = 0; i < count; i++)
          UChapDataPreload(
            chapter,
            directory,
            null,
            true,
            i,
            model,
            i,
            localImagePath: file.path,
          ),
      ]);
      return model;
    }

    final router = GoRouter(
      initialLocation: '/series',
      routes: [
        GoRoute(path: '/series', builder: (_, _) => const Scaffold()),
        GoRoute(path: '/readerMode', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/mangaReaderView',
          builder: (_, state) {
            final id = state.extra! as int;
            return MangaReaderView(
              key: ValueKey('mangaReader-$id'),
              chapterId: id,
            );
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getChapterPagesProvider.overrideWith(
            (ref, chapter) async => pagesOf(chapter.id!),
          ),
          mangaReaderProvider.overrideWith(
            (ref, id) async => ChapterWithPages(
              chapter: isar.chapters.getSync(id)!,
              pages: pagesOf(id),
            ),
          ),
        ],
        child: testRouterApp(
          router,
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    unawaited(router.push('/mangaReaderView', extra: ids[at]));
    await pumpUntil(tester, () => find.byType(PageView).evaluate().isNotEmpty);
    await tester.pump(const Duration(seconds: 1));
    return ids;
  }

  /// The page or spread on show, from 0.
  int shownPage(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!.page!.round();

  String? placeOf(int id) => isar.chapters.getSync(id)!.lastPageRead;
  bool isReadStored(int id) => isar.chapters.getSync(id)!.isRead ?? false;

  testWidgets('turned back from a chapter\'s first page, the one before opens '
      'at its end and keeps its place until more of it is read', (
    tester,
  ) async {
    final ids = await openSeries(tester, chapters: [3, 3], at: 1);

    await tapAt(tester, previous);
    await pumpUntil(
      tester,
      () =>
          find.byType(PageView).evaluate().isNotEmpty && shownPage(tester) == 2,
    );
    await tester.pump(const Duration(seconds: 5));
    await written(tester);
    expect(placeOf(ids[0]), '1');
    expect(isReadStored(ids[0]), isFalse);

    await tapAt(tester, previous);
    expect(shownPage(tester), 1);
    await tester.pump(const Duration(seconds: 5));
    await written(tester);
    expect(placeOf(ids[0]), '2');
    await close(tester);
  });

  testWidgets('turned back into a chapter just finished, it counts its own '
      'pages and keeps its place', (tester) async {
    final ids = await openSeries(tester, chapters: [3, 5]);
    int total() =>
        tester.widget<PageIndicator>(find.byType(PageIndicator)).totalPages;
    String? stored() => placeOf(ids[0]);
    // Its end, and the next chapter's first page.
    for (var i = 0; i < 3; i++) {
      await tapAt(tester, next);
    }
    expect(total(), 5);
    await written(tester);
    expect(isReadStored(ids[0]), isTrue);

    await tapAt(tester, previous);
    expect(total(), 3);
    await tapAt(tester, previous);
    expect(shownPage(tester), 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await written(tester);
    expect(stored(), '1');
    expect(isar.chapters.getSync(ids[0])!.pageCount, 3);
    await close(tester);
  });

  testWidgets('the next chapter follows the last page at once, named for a '
      'moment', (tester) async {
    final ids = await openSeries(tester, chapters: [2, 2]);
    expect(isReadStored(ids[0]), isFalse);
    await tapAt(tester, next);
    await tapAt(tester, next);
    expect(find.byType(ChapterTransitionPage), findsNothing);
    expect(
      tester.widget<PageIndicator>(find.byType(PageIndicator)).totalPages,
      2,
    );
    expect(find.text('Chapter 2'), findsOneWidget);
    await written(tester);
    expect(isReadStored(ids[0]), isTrue);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Chapter 2'), findsNothing);
    await close(tester);
  });

  testWidgets('a number nobody has keeps a page between the two chapters', (
    tester,
  ) async {
    await openSeries(
      tester,
      chapters: [2, 2],
      names: ['Chapter 1', 'Chapter 3'],
    );
    await tapAt(tester, next);
    await tapAt(tester, next);
    expect(find.byType(ChapterTransitionPage), findsOneWidget);
    await close(tester);
  });

  testWidgets('a jump of more than two pages offers the way back, for three '
      'pages turned', (tester) async {
    await openSeries(tester, chapters: [12]);
    await tapAt(tester, middle);
    Future<void> slide(int to) async {
      final bar = tester.widget<ReaderBottomBar>(find.byType(ReaderBottomBar));
      bar.onSliderChanged(to);
      await tester.pump();
      bar.onSliderChangeEnd(to);
      await tester.pump(const Duration(seconds: 1));
    }

    await slide(2);
    expect(find.textContaining('Back to page'), findsNothing);
    await slide(7);
    await tester.tap(find.text('Back to page 3'));
    await tester.pump(const Duration(seconds: 1));
    expect(shownPage(tester), 2);
    expect(find.textContaining('Back to page'), findsNothing);

    await slide(7);
    // A slider dragged again shows its page there instead.
    final bar = tester.widget<ReaderBottomBar>(find.byType(ReaderBottomBar));
    bar.onSliderChanged(9);
    await tester.pump();
    expect(find.text('Back to page 3'), findsNothing);
    bar.onSliderChangeEnd(7);
    await tester.pump(const Duration(seconds: 1));

    await tapAt(tester, middle);
    for (var i = 0; i < 3; i++) {
      await tapAt(tester, next);
    }
    expect(find.text('Back to page 3'), findsOneWidget);
    await tapAt(tester, next);
    expect(find.text('Back to page 3'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await close(tester);
  });

  testWidgets('a chapter that comes in under the end page follows at once', (
    tester,
  ) async {
    final chapters = [2];
    final ids = await openSeries(tester, chapters: chapters);
    await tapAt(tester, next);
    await tapAt(tester, next);
    expect(find.byType(ChapterTransitionPage), findsOneWidget);

    // As a library update adds it.
    final manga = isar.mangas.where().findFirstSync()!;
    isar.writeTxnSync(() {
      final chapter = Chapter(mangaId: manga.id, name: 'Chapter 2')
        ..manga.value = manga;
      chapters.add(2);
      ids.add(isar.chapters.putSync(chapter));
      chapter.manga.saveSync();
    });
    await pumpUntil(
      tester,
      () => find.byType(ChapterTransitionPage).evaluate().isEmpty,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(shownPage(tester), 2);
    await tester.tap(find.byType(PageView));
    await tester.pump(const Duration(seconds: 3));
    await close(tester);
  });

  testWidgets('a page picked with the slider is saved, both of a spread '
      'counted', (tester) async {
    final ids = await openSeries(
      tester,
      chapters: [4],
      pageMode: PageMode.doublePage,
    );
    await tapAt(tester, middle);
    await tester.pump(const Duration(seconds: 1));
    final bar = tester.widget<ReaderBottomBar>(find.byType(ReaderBottomBar));
    bar.onSliderChanged(2);
    await tester.pump();
    bar.onSliderChangeEnd(2);
    await tester.pump(const Duration(seconds: 5));
    expect(shownPage(tester), 1);
    await written(tester);
    expect(isReadStored(ids[0]), isTrue);
    await close(tester);
  });

  testWidgets('under the settings it opens, and while read aloud reads, the '
      "volume buttons are the system's", (tester) async {
    const channel = MethodChannel('com.kodjodevf.mangayomi.volume_keys');
    final calls = <String>[];
    VolumeKeys.debugSupported = true;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() {
      VolumeKeys.debugSupported = null;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });
    isar.writeTxnSync(
      () => isar.settings.putSync(
        isar.settings.getSync(227)!..volumeKeysPaging = true,
      ),
    );
    await openSeries(tester, chapters: [3]);
    expect(calls.last, 'enable');

    // Read aloud's volume is what they change while it reads.
    VolumeKeys.sounds('a voice', on: true);
    await tester.pump();
    expect(calls.last, 'disable');
    VolumeKeys.sounds('a voice', on: false);
    await tester.pump();
    expect(calls.last, 'enable');

    await tapAt(tester, middle);
    Future<void> settled() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.tap(find.byTooltip('Settings'));
    await settled();
    await tester.tap(find.text('General'));
    await settled();
    await tester.tap(find.text('All reader settings'));
    await settled();
    expect(calls.last, 'disable');

    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    await settled();
    expect(calls.last, 'enable');
    await close(tester);
  });

  testWidgets('a chapter that failed is opened again once a network is back, '
      'and after its page on the site', (tester) async {
    var asked = 0;
    isar.writeTxnSync(() {
      final manga = Manga(
        source: 'src',
        author: null,
        artist: null,
        genre: [],
        imageUrl: null,
        lang: 'en',
        link: null,
        name: 'Series',
        status: Status.unknown,
        description: null,
        sourceId: 1,
      );
      isar.mangas.putSync(manga);
      final chapter = Chapter(mangaId: manga.id, name: 'Chapter 1', url: '/1')
        ..manga.value = manga;
      isar.chapters.putSync(chapter);
      chapter.manga.saveSync();
      isar.sources.putSync(
        Source(id: 1, name: 'src', lang: 'en', baseUrl: 'https://example.com')
          ..isAdded = true
          ..sourceCode = 'code',
      );
    });
    final id = isar.chapters.where().findFirstSync()!.id!;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => MangaReaderView(chapterId: id),
        ),
        GoRoute(path: '/mangawebview', builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          mangaReaderProvider.overrideWith((ref, id) async {
            asked++;
            throw Exception('no network');
          }),
        ],
        child: testRouterApp(
          router,
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    Future<void> failed(int times) async {
      await pumpUntil(
        tester,
        () => asked == times && find.text('Retry').evaluate().isNotEmpty,
      );
    }

    await failed(1);
    network!.success(['wifi']);
    await failed(2);

    await tester.tap(find.text('Web view'));
    await tester.pump(const Duration(seconds: 1));
    router.pop();
    await failed(3);
    await close(tester);
  });

  /// One bubble over the whole of a picture of one pixel, a word on each of
  /// its two lines.
  Future<PictureReading> twoWords(
    Uint8List picture, {
    required PictureReader by,
    required String language,
    Offset? at,
  }) async {
    PictureLine line(String text, double top) =>
        PictureLine(text, Rect.fromLTWH(0, top, 1, 0.25), [
          for (var i = 0; i < text.length; i++)
            Rect.fromLTWH(i / text.length, top, 1 / text.length, 0.25),
        ], vertical: false);
    return (
      size: const Size(1, 1),
      bubbles: joinLines([line('TOP', 0.2), line('FOOT', 0.55)]),
    );
  }

  testWidgets('a held bubble opens the card on the word under the finger, '
      'and a tap beside it closes it', (tester) async {
    isar.writeTxnSync(
      () => isar.settings.putSync(
        isar.settings.getSync(227)!..learningOptions = '{"holdBubble":true}',
      ),
    );
    // A moving page, which needs no native decoder to be shown.
    await open(
      tester,
      height: 30,
      picked: ReaderMode.ltr,
      moving: true,
      reader: twoWords,
    );
    await pumpUntil(
      tester,
      () => find.byType(RawImage).evaluate().isNotEmpty,
      what: 'the page',
    );
    await tester.pump(const Duration(seconds: 1));
    // The picture stands 600 wide in the middle of 800 by 600.
    await tester.longPressAt(const Offset(400, 195));
    await pumpUntil(
      tester,
      () => find.byType(BookLookupCard).evaluate().isNotEmpty,
      what: 'the card',
    );
    String word() =>
        tester.widget<BookLookupCard>(find.byType(BookLookupCard)).lookup.text;
    expect(word(), 'top');
    await tester.pump(const Duration(seconds: 1));
    // Another word of the bubble, above the card.
    await tester.tapAt(const Offset(400, 345));
    await pumpUntil(tester, () => word() == 'foot', what: 'the other word');
    await tester.pump(const Duration(seconds: 1));
    // Off the page.
    await tester.tapAt(const Offset(40, 100));
    await pumpUntil(
      tester,
      () => find.byType(BookLookupCard).evaluate().isEmpty,
      what: 'the card to close',
    );
    await close(tester);
  });

  testWidgets('a page turned while it is read takes the sign away', (
    tester,
  ) async {
    isar.writeTxnSync(
      () => isar.settings.putSync(
        isar.settings.getSync(227)!..learningOptions = '{"holdBubble":true}',
      ),
    );
    final read = Completer<PictureReading>();
    await open(
      tester,
      height: 30,
      picked: ReaderMode.ltr,
      moving: true,
      reader: (picture, {required by, required language, at}) => read.future,
    );
    await pumpUntil(
      tester,
      () => find.byType(RawImage).evaluate().isNotEmpty,
      what: 'the page',
    );
    await tester.longPressAt(const Offset(400, 195));
    Finder sign() => find.byType(CircularProgressIndicator);
    await pumpUntil(
      tester,
      () => sign().evaluate().isNotEmpty,
      what: 'the sign',
    );
    await tapAt(tester, next);
    expect(find.text('2 / 3'), findsNothing);
    read.complete((size: const Size(1, 1), bubbles: <PictureBubble>[]));
    await tester.pump(const Duration(seconds: 1));
    expect(sign(), findsNothing);
    expect(find.text('Translate the page'), findsNothing);
    await close(tester);
  });

  testWidgets('the page\'s menu translates its bubbles, all in one go, until '
      'the reader closes', (tester) async {
    final asked = <String>[];
    await open(
      tester,
      height: 30,
      picked: ReaderMode.ltr,
      moving: true,
      reader: twoWords,
      translated: asked,
    );
    await pumpUntil(
      tester,
      () => find.byType(RawImage).evaluate().isNotEmpty,
      what: 'the page',
    );
    await tester.longPressAt(const Offset(400, 300));
    await pumpUntil(
      tester,
      () => find.text('Translate the page').evaluate().isNotEmpty,
      what: 'the menu',
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Translate the page'));
    await pumpUntil(tester, () => asked.isNotEmpty, what: 'the translation');
    // The page shown; its neighbors follow as they come.
    expect(asked.first, 'Top foot');
    expect(PageWords.translating, isTrue);
    await pumpUntil(
      tester,
      () => find.text('Translating…').evaluate().isEmpty,
      what: 'the page to be translated',
    );
    await close(tester);
    expect(PageWords.translating, isFalse);
  });

  testWidgets('a page that could not be translated is not asked for again by '
      'itself', (tester) async {
    final asked = <String>[];
    await open(
      tester,
      height: 30,
      picked: ReaderMode.ltr,
      moving: true,
      reader: twoWords,
      translated: asked,
      unreachable: true,
    );
    await pumpUntil(
      tester,
      () => find.byType(RawImage).evaluate().isNotEmpty,
      what: 'the page',
    );
    await tester.longPressAt(const Offset(400, 300));
    await pumpUntil(
      tester,
      () => find.text('Translate the page').evaluate().isNotEmpty,
      what: 'the menu',
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Translate the page'));
    await pumpUntil(tester, () => asked.isNotEmpty, what: 'the translation');
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(asked, ['Top foot']);
    await close(tester);
  });

  testWidgets('a page typed at the slider\'s number is gone to, with the way '
      'back', (tester) async {
    await open(tester, height: 30, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 1));
    await tapAt(tester, middle);
    await tester.pump(const Duration(seconds: 1));
    final number = find.descendant(
      of: find.byType(ReaderBottomBar),
      matching: find.text('2'),
    );
    await tester.tap(number);
    // The sheet slides up.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField), '3');
    await tester.pump();
    await tester.tap(find.text('Go'));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.descendant(
        of: find.byType(ReaderBottomBar),
        matching: find.text('3'),
      ),
      // The number at the slider, and the chapter's count.
      findsNWidgets(2),
    );
    await close(tester);
  });

  testWidgets('a saved word\'s page opens without moving the reading place, '
      'and leads back to it', (tester) async {
    addTearDown(() => pendingPlace = null);
    // The chapter the helper makes is the first of the database.
    pendingPlace = (chapterId: 1, place: placeOfPage(2));
    final chapter = await open(tester, height: 30, picked: ReaderMode.ltr);
    await tester.pump(const Duration(seconds: 6));
    await written(tester);
    expect(isar.chapters.getSync(chapter.id!)!.lastPageRead, '2');
    // Nor does History move to the visited chapter.
    expect(isar.historys.countSync(), 0);
    expect(find.text('Back to page 2'), findsOneWidget);
    await tester.tap(find.text('Back to page 2'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2 / 3'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a chapter that failed offers another group\'s copy, else the '
      'next one', (tester) async {
    late List<int> ids;
    isar.writeTxnSync(() {
      final manga = Manga(
        source: 'src',
        author: null,
        artist: null,
        genre: [],
        imageUrl: null,
        lang: 'en',
        link: null,
        name: 'Series',
        status: Status.unknown,
        description: null,
        sourceId: 1,
      );
      isar.mangas.putSync(manga);
      ids = [
        for (final (name, group) in [
          ('Chapter 3', 'A'),
          ('Chapter 2', 'A'),
          ('Chapter 1', 'B'),
          ('Chapter 1', 'A'),
        ])
          isar.chapters.putSync(
            Chapter(mangaId: manga.id, name: name, scanlator: group)
              ..manga.value = manga,
          ),
      ];
      for (final id in ids) {
        isar.chapters.getSync(id)!.manga
          ..value = manga
          ..saveSync();
      }
    });
    Future<void> failed(int id, String offered, int then) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => MangaReaderView(chapterId: id),
          ),
          GoRoute(
            path: '/mangaReaderView',
            builder: (_, state) => Text('reader ${state.extra}'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          retry: (_, _) => null,
          overrides: [
            mangaReaderProvider.overrideWith(
              (ref, id) async => throw Exception('gone'),
            ),
          ],
          child: testRouterApp(router),
        ),
      );
      await pumpUntil(tester, () => find.text(offered).evaluate().isNotEmpty);
      await tester.tap(find.text(offered));
      await pumpUntil(
        tester,
        () => find.text('reader $then').evaluate().isNotEmpty,
      );
      await tester.pumpWidget(const SizedBox());
      ReaderChapterNavigation.consume();
    }

    await failed(ids[3], 'Read from B', ids[2]);
    // That one fails as well: not back to the first.
    await failed(ids[2], 'Next chapter', ids[1]);
    await failed(ids[1], 'Next chapter', ids[0]);
    await close(tester);
  });
}
