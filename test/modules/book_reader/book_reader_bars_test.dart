import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/book_reader/book_reader_view.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import 'reader_harness.dart';

void main() {
  useReader();

  journey('locked, its bars give way to the padlock, which Escape and closing '
      'undo too', (tester) async {
    final page = await openAndShow(tester, 1);
    final lock = find.byTooltip('Lock');
    final padlock = find.byKey(const ValueKey('reader-unlock'));
    bool? sentLocked() =>
        (page.calls.lastWhere((c) => c.$1 == 'setOptions').$2.single
                as Map)['locked']
            as bool?;
    Future<void> lockIt() async {
      await tester.tap(lock);
      await settle(tester);
      expect(sentLocked(), isTrue);
      expect(lock.hitTestable(), findsNothing);
      expect(find.byType(BackButtonIcon).hitTestable(), findsNothing);
    }

    page.send('chrome');
    await settle(tester);
    await lockIt();
    expect(padlock, findsNothing);

    // The page's tap asks for it, for a moment.
    page.send('locked');
    await tester.pump(const Duration(milliseconds: 500));
    expect(padlock, findsOneWidget);
    // A padlock without a word, which still has its name once it is in sight.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('Unlock'), findsOneWidget);
    expect(find.text('Unlock'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(padlock, findsNothing);
    // Back, too, only asks for it.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookReaderView), findsOne);
    expect(padlock, findsOneWidget);

    await tester.tap(padlock);
    await settle(tester);
    expect(sentLocked(), isFalse);
    expect(lock.hitTestable(), findsOne);

    await lockIt();
    page.send('escape');
    await settle(tester);
    expect(sentLocked(), isFalse);
    expect(lock.hitTestable(), findsOne);

    await lockIt();
    await close(tester);
    expect(readerLock.locked.value, isFalse);
  });

  journey('moving by itself, it waits for the bars and keeps them up', (
    tester,
  ) async {
    final page = await openAndShow(tester, 1);
    Map<String, dynamic> told() =>
        page.calls.lastWhere((c) => c.$1 == 'autoScroll').$2.single
            as Map<String, dynamic>;
    final bars = find.byTooltip('Lock').hitTestable();
    final control = find.byTooltip('Faster').hitTestable();
    page.send('chrome');
    await settle(tester);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Auto scroll'));
    await settle(tester);
    expect(told(), {'on': true, 'wpm': 200, 'hold': false});
    await tester.tap(control);
    await settle(tester);
    expect(told()['wpm'], 220);
    // The control goes by itself, and a tap brings it back before the bars.
    await tester.pump(const Duration(seconds: 5));
    expect(control, findsNothing);
    page.send('chrome');
    await settle(tester);
    expect((control.evaluate().length, bars.evaluate().length), (1, 0));
    page.send('chrome');
    await settle(tester);
    expect((bars.evaluate().length, told()['hold']), (1, true));
    // Its own movement leaves them up, and a hand's does not.
    page.send('relocate', {'index': 0, 'reason': 'scroll', 'auto': true});
    await settle(tester);
    expect(bars, findsOne);
    page.show(0, 0.5, 'scroll');
    await settle(tester);
    expect((bars.evaluate().length, told()['hold']), (0, false));
    await tester.pump(const Duration(seconds: 5));
    page.send('chrome');
    await settle(tester);
    await tester.tap(find.byTooltip('Stop'));
    await settle(tester);
    expect(told()['on'], isFalse);
  });

  journey('it has paragraphs translated by the reader\'s translator, and '
      'keeps them', (tester) async {
    final asked = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    const lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(lookup, (call) async {
      if (call.method != 'translate') return null;
      final text = (call.arguments as Map)['text'] as String;
      asked.add(text);
      return {'text': 'ja: $text', 'source': 'en'};
    });
    messenger.setMockMethodCallHandler(paths, (_) async => dir.path);
    FlutterSecureStorage.setMockInitialValues({});
    addTearDown(() {
      messenger.setMockMethodCallHandler(lookup, null);
      messenger.setMockMethodCallHandler(paths, null);
    });
    final page = await openAndShow(
      tester,
      1,
      options: jsonEncode({'translator': 'apple', 'translateTo': 'ja'}),
    );
    Object? told() =>
        (page.calls.lastWhere((c) => c.$1 == 'setOptions').$2.single
            as Map)['translate'];
    Future<Object?> ask(List<String> lines, {bool cached = false}) async {
      // Apple's translator is there on iOS alone.
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      // It reads and writes a file.
      final reply = await tester.runAsync(
        () async => await page.send('translate', {
          'index': 0,
          'lines': lines,
          'cached': cached,
        }),
      );
      debugDefaultTargetPlatformOverride = null;
      return (reply as Map)['done'];
    }

    page.send('chrome');
    await settle(tester);
    await tester.tap(find.byTooltip('Translation under paragraphs'));
    await settle(tester);
    expect(told(), {'lang': 'ja', 'by': 'apple', 'ahead': 2});
    expect(await ask(['One.'], cached: true), isEmpty);
    expect(await ask(['One.', '二。']), [
      ['One.', 'ja: One.'],
      ['二。', 'ja: 二。'],
    ]);
    expect(await ask(['One.'], cached: true), [
      ['One.', 'ja: One.'],
    ]);
    expect(await ask(['One.']), [
      ['One.', 'ja: One.'],
    ]);
    expect(asked, ['One.', '二。'], reason: 'once each');
    await tester.tap(find.byTooltip('Translation under paragraphs'));
    await settle(tester);
    expect(told(), isNull);
  });

  journey("a lookup from Ask AI opens the card, not Apple's dictionary", (
    tester,
  ) async {
    const lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');
    final shown = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(lookup, (call) async {
      if (call.method == 'showDefinition') shown.add(call.arguments);
      return call.method == 'hasDefinition' ? true : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(lookup, null));
    final page = await openAndShow(
      tester,
      1,
      options: jsonEncode({
        'lookupSide': 'dictionary',
        'dictionaryOrder': {
          'en': ['apple'],
        },
      }),
    );
    Future<void> look(String word, {bool ask = false}) async {
      // Apple's dictionary is there on iOS alone.
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await page.send('lookup', {
        'text': word,
        'lang': 'en',
        'index': 0,
        'ask': ask,
      });
      debugDefaultTargetPlatformOverride = null;
      await tester.pump(const Duration(milliseconds: 500));
    }

    await look('coaches');
    expect(shown, ['coaches']);
    expect(find.byType(BookLookupCard), findsNothing);
    await look('travellers', ask: true);
    expect(shown, ['coaches'], reason: "not Apple's");
    expect(find.byType(BookLookupCard), findsOne);
    page.send('lookupClose');
    await settle(tester);
  });

  journey('the card looks for its word in the book', (tester) async {
    final page = await openAndShow(tester, 1);
    await page.send('lookup', {'text': 'Coaches,', 'lang': 'en', 'index': 0});
    await settle(tester);
    await tester.tap(find.byTooltip('Show menu'));
    await settle(tester);
    await tester.tap(find.text('Find in this book'));
    await settle(tester);
    expect(find.byType(BookLookupCard), findsNothing);
    expect(page.calls.lastWhere((c) => c.$1 == 'search').$2, [
      'Coaches',
      false,
    ]);
    expect(find.widgetWithText(TextField, 'Coaches'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
  });

  journey('a picture in the contents opens, and leads to its place', (
    tester,
  ) async {
    const png =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAA'
        'AAYAAjCB0C8AAAAASUVORK5CYII=';
    final semantics = tester.ensureSemantics();
    final page = await openAndShow(tester, 1);
    page.whole = png;
    Future<void> openPictures() async {
      page.send('chrome');
      await settle(tester);
      await tester.tap(find.byTooltip('Contents'));
      await settle(tester);
      await tester.tap(find.text('Pictures'));
      await settle(tester);
    }

    List<List<dynamic>> looks() => [
      for (final (name, args) in page.calls)
        if (name == 'pictures') args,
    ];

    await openPictures();
    expect(looks(), [
      [false],
    ]);
    page
      ..send('picture', {'cfi': 'epubcfi(/6/4!/4/8)', 'thumb': png})
      ..send('picturesDone', {'all': true});
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Picture 1'));
    await settle(tester);
    await tester.tap(find.text('Show in book'));
    await settle(tester);
    expect(page.calls.last.$1, 'goTo');
    expect(page.calls.last.$2, ['epubcfi(/6/4!/4/8)']);
    expect(find.text('Pictures'), findsNothing, reason: 'back in the book');
    await openPictures();
    expect(looks(), hasLength(1));
    expect(find.bySemanticsLabel('Picture 1'), findsOne);
    Navigator.of(tester.element(find.text('Pictures'))).pop();
    await settle(tester);
    semantics.dispose();
  });

  journey('a screen reader turns pages and opens the bars by name', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final semantics = tester.ensureSemantics();
    final page = await openAndShow(tester, 1);
    Future<void> press(String label) async {
      tester.semantics.tap(find.semantics.byLabel(label));
      await settle(tester);
    }

    await press('Next page');
    await press('Previous page');
    expect(
      [
        for (final (name, _) in page.calls)
          if (name != 'setOptions') name,
      ],
      ['open', 'next', 'prev'],
    );
    final lock = find.byTooltip('Lock').hitTestable();
    expect(lock, findsNothing);
    await press('Show or hide the bars');
    expect(lock, findsOne);
    // A swipe on the scrubber moves a hundredth of the book.
    tester.semantics.increase(find.semantics.byValue('0%'));
    await settle(tester);
    double went() =>
        page.calls.lastWhere((c) => c.$1 == 'goToFraction').$2.single as double;
    expect(went(), 0.01);
    // Back from a tenth of the book on screen goes past its start.
    page.send('relocate', {
      'index': 1,
      'fraction': 0.5,
      'share': 0.3,
      'reason': 'navigation',
    });
    await settle(tester);
    tester.semantics.decrease(find.semantics.byValue('50%'));
    await settle(tester);
    expect(went(), closeTo(0.35, 1e-9));
    semantics.dispose();
  });

  journey('search results open at the page, and a web novel counts '
      'chapters', (tester) async {
    final page = await openAndShow(tester, 2);
    const full = 'epubcfi(/6/4!/4/2/1:0)';
    page.send('relocate', {
      'index': 1,
      'fraction': 0.4,
      'sectionFraction': 0.0,
      'cfi': full,
      'sectionId': '1',
      'reason': 'navigation',
    });
    reader(tester).search('the');
    page.send('search');
    await settle(tester);
    final hits = (
      {
        'query': 'the',
        'label': 'Chapter 1',
        'items': [
          for (var i = 0; i < 30; i++)
            {
              'cfi': 'epubcfi(/6/2!/4/${2 * i + 2}/1:0)',
              'excerpt': {'match': 'before $i'},
            },
        ],
      },
      {
        'query': 'the',
        'label': 'Chapter 3',
        'items': [
          {
            'cfi': 'epubcfi(/6/6!/4/2/1:0)',
            'excerpt': {'match': 'after the page'},
          },
        ],
      },
    );
    page.send('searchResults', hits.$1);
    page.send('searchResults', hits.$2);
    page.send('searchDone', {
      'all': true,
      'failed': [1, 2, 5],
    });
    await settle(tester);
    // The chapters that did not come are named, and asked for again.
    expect(find.text("3 chapters didn't load"), findsOneWidget);
    expect(find.text('2–3, 6'), findsOneWidget);
    await tester.tap(find.byTooltip('Retry'));
    await settle(tester);
    expect(page.calls.last.$1, 'search');
    expect(page.calls.last.$2.take(2), ['the', true]);
    expect(find.text("3 chapters didn't load"), findsNothing);
    page.send('searchResults', hits.$1);
    page.send('searchResults', hits.$2);
    page.send('searchDone', {'all': true, 'failed': <int>[]});
    await settle(tester);
    // The last one before the page, the line, then what follows.
    double top(String text) =>
        tester.getTopLeft(find.textContaining(text, findRichText: true)).dy;
    expect(find.textContaining('before 0', findRichText: true), findsNothing);
    final line = tester.getTopLeft(find.byType(Divider).last).dy;
    expect(top('before 29') < line && line < top('after the page'), isTrue);

    await tester.enterText(find.byType(TextField), '4');
    await settle(tester);
    expect(find.textContaining('Go to chapter'), findsNothing);
    await tester.enterText(find.byType(TextField), '3');
    await settle(tester);
    await tester.tap(find.text('Go to chapter 3'));
    await settle(tester);
    expect(page.calls.last.$1, 'goTo');
    expect(page.calls.last.$2, ['2']);
  });

  journey('a long contents list has chips to jump by', (tester) async {
    final page = await openAndShow(tester, 1);
    page.send('opened', {
      ...opened,
      'toc': [
        for (var i = 1; i <= 250; i++) {'label': 'Part $i', 'href': '$i'},
      ],
    });
    page.send('search');
    await settle(tester);
    await tester.tap(find.widgetWithText(Tab, 'Contents'));
    await settle(tester);
    expect(find.text('Part 201'), findsNothing);
    await tester.tap(find.widgetWithText(ActionChip, '201–250'));
    await settle(tester);
    expect(find.text('Part 201'), findsOne);
  });

  journey('the bars hold the buttons chosen and ⋮ the rest, by the slider the '
      'place', (tester) async {
    final page = await openAndShow(tester, 2);
    page.send('relocate', {
      'index': 1,
      'fraction': 0.4,
      'sectionFraction': 0.2,
      'pagesLeft': 8,
      'toc': {'label': 'The Marsh', 'href': '1'},
      'reason': 'navigation',
    });
    page.send('chrome');
    await settle(tester);
    expect(
      [
        for (final name in ['Novel', 'The Marsh', 'Ch. 2', '8 pages left'])
          find.text(name).evaluate().length,
      ],
      [1, 1, 1, 1],
    );
    List<String> inBar() => [
      for (final text in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(ShioriActionBar),
          matching: find.byType(Text),
        ),
      ))
        text.data!,
    ];
    expect(inBar(), [
      'Contents',
      'Text',
      'Search',
      'Listen',
      'Bilingual',
      'Lock',
    ]);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    for (final name in ['Highlights', 'Auto scroll', 'Pictures', 'Web view']) {
      expect(find.text(name), findsOne);
    }
    await tester.tap(find.text('Buttons in the bar'));
    await settle(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Highlights'));
    await settle(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Search'));
    await settle(tester);
    await tester.tapAt(const Offset(20, 20));
    await settle(tester);
    expect(inBar(), [
      'Contents',
      'Text',
      'Listen',
      'Bilingual',
      'Lock',
      'Highlights',
    ]);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Search'));
    await settle(tester);
    expect(find.byType(TextField), findsOne);
  });

  journey(
    'the chapter number takes another, and a search leaves only its bar',
    (tester) async {
      final page = await openAndShow(tester, 2);
      page.send('relocate', {
        'index': 0,
        'fraction': 0.2,
        'cfi': 'epubcfi(/6/2)',
        'reason': 'navigation',
      });
      page.send('chrome');
      await settle(tester);
      await tester.tap(find.text('Ch. 1'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), '9');
      await tester.pump();
      final go = find.widgetWithText(ShioriButton, 'Go');
      expect(tester.widget<ShioriButton>(go).onPressed, isNull);
      await tester.enterText(find.byType(TextField), '62%');
      await tester.pump();
      await tester.tap(go);
      await settle(tester);
      expect(
        (page.calls.last.$1, page.calls.last.$2.single),
        ('goToFraction', 0.62),
      );
      expect(find.text('Back'), findsOne);

      reader(tester).search('lamps');
      page.send('searchResults', {
        'query': 'lamps',
        'items': [
          {
            'cfi': 'epubcfi(/6/2!/4)',
            'excerpt': {'match': 'lamps'},
          },
        ],
      });
      await settle(tester);
      reader(tester).showHit(0);
      await settle(tester);
      page.send('chrome');
      await settle(tester);
      final lock = find.byTooltip('Lock').hitTestable();
      expect(lock, findsNothing);
      await tester.tap(find.byTooltip('Other buttons'));
      await settle(tester);
      expect(lock, findsOne);
    },
  );

  journey('its bars are glass only where a web view can be blurred', (
    tester,
  ) async {
    final page = await openAndShow(tester, 1);
    final blurs = find.byType(BackdropFilter);
    page.send('chrome');
    await settle(tester);
    expect(blurs, findsWidgets);
    debugPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugPlatformOverride = TargetPlatform.iOS);
    page.send('chrome');
    await settle(tester);
    page.send('chrome');
    await settle(tester);
    expect(find.byTooltip('Lock'), findsOne);
    expect(blurs, findsNothing);
  });

  journey('the bars slide in and out rather than jump', (tester) async {
    final page = await openAndShow(tester, 1);
    final back = find.byTooltip('Back');
    final lock = find.byTooltip('Lock');
    page.send('chrome');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final coming = (tester.getCenter(back).dy, tester.getCenter(lock).dy);
    await settle(tester);
    expect(coming.$1, lessThan(tester.getCenter(back).dy));
    expect(coming.$2, greaterThan(tester.getCenter(lock).dy));
    page.send('chrome');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect((back.evaluate().length, lock.evaluate().length), (1, 1));
  });

  journey(
    'where the slider is held is said above all that stands over the bar',
    (tester) async {
      final page = await openAndShow(tester, 1);
      page.send('jumped', {'cfi': 'a', 'page': '12'});
      page.send('chrome');
      await settle(tester);
      final percents = find.textContaining('%').evaluate().length;
      final slider = await tester.startGesture(
        tester.getCenter(find.byType(Slider)),
      );
      await slider.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(find.textContaining('%'), findsNWidgets(percents + 1));
      expect(
        tester.getBottomLeft(find.textContaining('%').last).dy,
        lessThan(tester.getTopLeft(find.text('Back to page 12')).dy),
      );
      await slider.up();
      await settle(tester);
      expect(find.textContaining('%'), findsNWidgets(percents));
    },
  );

  journey('at large text the menu keeps the full size the title may not', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final page = await openAndShow(tester, 1);
    page.send('chrome');
    await settle(tester);
    double scaled(String text) =>
        MediaQuery.textScalerOf(tester.element(find.text(text))).scale(10);
    expect(scaled('Novel'), 13);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    expect(scaled('Buttons in the bar'), 20);
    await tester.tapAt(const Offset(200, 300));
    await settle(tester);
  });

  journey('time and pages left share the status line', (tester) async {
    final page = await openAndShow(tester, 1);
    page.send('relocate', {
      'index': 0,
      'fraction': 0.1,
      'sectionFraction': 0.2,
      'time': {'section': 12, 'total': 90},
      'pagesLeft': 8,
      'reason': 'navigation',
    });
    await settle(tester);
    expect(find.text('12 min · 8 pages left in chapter'), findsOne);
    await tester.tap(find.text('12 min · 8 pages left in chapter'));
    await settle(tester);
    expect(find.text('1 h 30 min left in book'), findsOne);
  });
}
