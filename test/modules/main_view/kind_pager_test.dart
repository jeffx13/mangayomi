import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_pager.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_titles.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/shots.dart';
import '../../support/test_app.dart';

const _kinds = ItemType.values;

/// Two tabs of manga, two of anime and one of novels, as a library may have
/// them, under the titles of the kinds.
const _tabs = <ItemType, List<Object>>{
  ItemType.manga: [1, 2],
  ItemType.anime: [3, 4],
  ItemType.novel: [5],
};

class _Host extends StatefulWidget {
  const _Host({super.key, this.turning = KindTurning.round});

  final KindTurning turning;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  KindTab shown = (kind: ItemType.manga, tab: 1);
  late final position = KindPagerPosition(shown);
  final built = <Object>[];

  /// How wide the screen was as each page was last built.
  final widths = <Object, double>{};

  /// Each kind's tab last seen.
  final last = <ItemType, Object>{ItemType.anime: 4};

  void open(ItemType kind, [Object? tab]) => setState(() {
    shown = (kind: kind, tab: tab ?? last[kind] ?? _tabs[kind]!.first);
    last[kind] = shown.tab;
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      KindTitles(
        kinds: _kinds,
        selected: shown.kind,
        position: position,
        onSelected: open,
      ),
      Expanded(
        child: KindPager(
          position: position,
          tabs: _tabs,
          shown: shown,
          tabOf: (kind) => last[kind] ?? _tabs[kind]!.first,
          onTurned: (page) => open(page.kind, page.tab),
          turning: widget.turning,
          ahead: (_) => true,
          words: (kind) => _tabs[kind]!.length < 2
              ? null
              : [for (final tab in _tabs[kind]!) Tab(text: 'tab $tab')],
          page: (page) {
            built.add(page.tab);
            return ListView(
              primary: true,
              children: [
                Builder(
                  builder: (context) {
                    widths[page.tab] = MediaQuery.sizeOf(context).width;
                    return SizedBox(
                      height: 200,
                      child: Text('page ${page.tab}'),
                    );
                  },
                ),
                // A shelf of its own, which one finger moves.
                SizedBox(
                  height: 100,
                  child: SingleChildScrollView(
                    key: ValueKey('shelf ${page.tab}'),
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < 6; i++)
                          SizedBox(width: 200, child: Text('item $i')),
                      ],
                    ),
                  ),
                ),
                // Turned like a calendar's months.
                SizedBox(
                  height: 100,
                  child: PageView.builder(
                    key: ValueKey('months ${page.tab}'),
                    itemBuilder: (_, i) => Text('month $i'),
                  ),
                ),
                const SizedBox(height: 900),
              ],
            );
          },
        ),
      ),
    ],
  );
}

void main() {
  final host = GlobalKey<_HostState>();

  Future<void> pump(
    WidgetTester tester, {
    KindTurning turning = KindTurning.round,
    Locale locale = const Locale('en'),
    bool reduceMotion = false,
  }) async {
    useScreen(tester, const Size(393, 600));
    await tester.pumpWidget(
      shotApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(reduceMotion: reduceMotion),
            child: Scaffold(
              body: _Host(key: host, turning: turning),
            ),
          ),
        ),
        locale: locale,
      ),
    );
    await tester.pump();
  }

  Object shown() => host.currentState!.shown.tab;

  Finder page(Object tab) => find.text('page $tab').hitTestable();

  /// A flick as quick as a thumb's: a few events, each past the slop.
  Future<void> flick(WidgetTester tester, Offset from, double dx) async {
    final finger = await tester.startGesture(from);
    for (var i = 1; i <= 8; i++) {
      await finger.moveBy(
        Offset(dx / 8, 0),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up(timeStamp: const Duration(milliseconds: 144));
    await tester.pumpAndSettle();
  }

  Future<void> swipe(WidgetTester tester, double dx, {double y = 500}) =>
      flick(tester, Offset(dx < 0 ? 340 : 50, y), dx);

  Future<void> swipeWithTwo(
    WidgetTester tester,
    double dx, {
    double y = 500,
  }) async {
    final first = await tester.startGesture(Offset(200, y), pointer: 11);
    final second = await tester.startGesture(Offset(260, y + 40), pointer: 12);
    for (var i = 0; i < 8; i++) {
      await first.moveBy(Offset(dx / 8, 0));
      await second.moveBy(Offset(dx / 8, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
  }

  /// Where the word Anime is seen, and how strong it is.
  (double, Color) anime(WidgetTester tester) {
    final box = tester.renderObject<RenderParagraph>(find.text('Anime'));
    return (box.localToGlobal(Offset.zero).dx, box.text.style!.color!);
  }

  testWidgets('a dot tells of a kind that something waits in, not of the one '
      'shown', (tester) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: KindTitles(
            kinds: _kinds,
            selected: ItemType.manga,
            onSelected: (_) {},
            waiting: const {ItemType.manga: 1, ItemType.novel: 2},
          ),
        ),
      ),
    );
    expect(find.byType(Badge), findsOneWidget);
    expect(
      tester.getCenter(find.byType(Badge)).dx,
      greaterThan(tester.getCenter(find.text('Novel')).dx),
    );
  });

  testWidgets('one finger goes through the tabs, on into the next kind and '
      'round to the start', (tester) async {
    await pump(tester);
    for (final next in [2, 3, 4, 5, 1]) {
      await swipe(tester, -250);
      expect(shown(), next);
      expect(page(next), findsOneWidget);
    }
    for (final before in [5, 4, 3, 2, 1]) {
      await swipe(tester, 250);
      expect(shown(), before);
    }
  });

  testWidgets('two fingers turn a whole kind, to the tab it was left on, also '
      'over a list that one finger moves', (tester) async {
    await pump(tester);
    await swipeWithTwo(tester, -300);
    expect(host.currentState!.shown, (kind: ItemType.anime, tab: 4));
    final shelf = tester.getCenter(find.byKey(const ValueKey('shelf 4')));
    await swipeWithTwo(tester, -300, y: shelf.dy);
    expect(shown(), 5);
    await swipeWithTwo(tester, -300);
    expect(shown(), 1);

    // One finger moves the list instead.
    await swipe(tester, -250, y: shelf.dy);
    expect(shown(), 1);
    expect(tester.getTopLeft(find.text('item 0')).dx, isNegative);
  });

  testWidgets('a list at its end leaves the finger to the pages, as it does '
      'at the edge of the screen, but not one that goes up or down', (
    tester,
  ) async {
    await pump(tester);
    final shelf = find.byKey(const ValueKey('shelf 1'));
    var y = tester.getCenter(shelf).dy;
    await swipe(tester, 250, y: y);
    expect(shown(), 5);
    await swipe(tester, -250, y: y);
    expect(shown(), 5);
    for (var i = 0; i < 4 && shown() == 5; i++) {
      await swipe(tester, -250, y: y);
    }
    expect(shown(), 1);

    final finger = await tester.startGesture(Offset(50, y));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(4, -5));
      await tester.pump(const Duration(milliseconds: 8));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(shown(), 1);

    y = tester.getCenter(shelf).dy;
    await swipe(tester, -100, y: y);
    expect(shown(), 1);
    final months = tester.getCenter(find.byKey(const ValueKey('months 1'))).dy;
    await flick(tester, Offset(390, months), -250);
    expect(shown(), 1);
    expect(find.text('month 1'), findsOneWidget);
    await flick(tester, Offset(390, y), -250);
    expect(shown(), 2);
  });

  testWidgets('the titles stand still and tell how far the pages are', (
    tester,
  ) async {
    await pump(tester);
    host.currentState!.open(ItemType.manga, 2);
    await tester.pumpAndSettle();
    final (x, faint) = anime(tester);

    final finger = await tester.startGesture(const Offset(350, 500));
    await finger.moveTo(const Offset(320, 500));
    var last = faint.computeLuminance();
    for (final to in [250.0, 150.0, 40.0]) {
      await finger.moveTo(Offset(to, 500));
      await tester.pump();
      final (at, color) = anime(tester);
      expect(at, moreOrLessEquals(x, epsilon: 0.5));
      expect(color.computeLuminance(), lessThan(last));
      last = color.computeLuminance();
    }
    expect(shown(), 2, reason: 'still in the hand');
    expect(find.text('page 2'), findsOneWidget);
    expect(find.text('page 3'), findsOneWidget);
    await finger.up();
    // The turn is taken as the finger lets go, not once the pages rest.
    await tester.pump();
    expect(shown(), 3);
    await tester.pumpAndSettle();
    expect(find.text('page 2'), findsNothing);
  });

  testWidgets('a page let go of short of half way returns', (tester) async {
    await pump(tester);
    final finger = await tester.startGesture(const Offset(300, 500));
    for (final to in [270.0, 230.0, 200.0]) {
      await finger.moveTo(Offset(to, 500));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(shown(), 1);
    expect(page(1), findsOneWidget);
    expect(find.text('page 2'), findsNothing);
  });

  testWidgets('a page caught on its way goes back with the finger', (
    tester,
  ) async {
    await pump(tester);
    await tester.flingFrom(const Offset(340, 500), const Offset(-150, 0), 900);
    await tester.pump(const Duration(milliseconds: 60));
    expect(shown(), 2);
    await tester.flingFrom(const Offset(100, 500), const Offset(200, 0), 900);
    await tester.pumpAndSettle();
    expect(shown(), 1);
    expect(page(1), findsOneWidget);
  });

  testWidgets(
    'a tab or a title tapped slides there without the pages between',
    (tester) async {
      await pump(tester);
      await tester.tap(find.text('Novel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('page 1'), findsOneWidget);
      expect(find.text('page 5'), findsOneWidget);
      expect(find.text('page 4'), findsNothing);
      await tester.pumpAndSettle();
      expect(page(5), findsOneWidget);

      host.currentState!.open(ItemType.anime, 3);
      await tester.pumpAndSettle();
      await tester.tap(find.text('tab 4').hitTestable());
      await tester.pumpAndSettle();
      expect(shown(), 4);
      expect(page(4), findsOneWidget);
    },
  );

  testWidgets('the pages beside are built once nothing moves, and a page left '
      'keeps its place', (tester) async {
    await pump(tester);
    expect(host.currentState!.built.toSet(), {1});
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    // The next tab, the one before and the two other kinds'.
    expect(host.currentState!.built.toSet(), {1, 2, 5, 4});

    await tester.drag(page(1), const Offset(0, -150));
    await tester.pumpAndSettle();
    final y = tester.getTopLeft(find.text('page 1')).dy;
    await swipe(tester, -250);
    await swipe(tester, 250);
    expect(tester.getTopLeft(find.text('page 1')).dy, y);
  });

  testWidgets('a turned screen builds the pages in reach, another as it comes '
      'into reach', (tester) async {
    await pump(tester);
    for (final dx in [-250.0, -250.0, 250.0, 250.0]) {
      await swipe(tester, dx);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
    }
    final widths = host.currentState!.widths;
    expect(widths, {for (var tab = 1; tab <= 5; tab++) tab: 393});

    tester.view.physicalSize = const Size(700, 600);
    await tester.pumpAndSettle();
    // Anime was left on its first tab.
    expect(widths, {1: 700, 2: 700, 3: 700, 4: 393, 5: 700});

    await swipe(tester, -400);
    await swipe(tester, -400);
    expect(shown(), 3);
    expect(widths[4], 700);
  });

  testWidgets('from right to left the next page comes from the left', (
    tester,
  ) async {
    await pump(tester, locale: const Locale('ar'));
    await swipe(tester, 250);
    expect(shown(), 2);
  });

  testWidgets('with less motion a tap changes the page at once', (
    tester,
  ) async {
    await pump(tester, reduceMotion: true);
    await tester.tap(find.text('Novel'));
    await tester.pump();
    expect(find.text('page 1'), findsNothing);
    expect(page(5), findsOneWidget);
  });

  testWidgets('where the titles are too wide the one shown stays in sight', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester);
    expect(tester.getRect(find.text('Manga')).left, 0);
    host.currentState!.open(ItemType.novel);
    await tester.pumpAndSettle();
    final shown = tester.getRect(find.text('Novel').hitTestable());
    expect(shown.right, lessThanOrEqualTo(393));
    expect(shown.left, greaterThan(0));
  });

  testWidgets('while titles are marked a finger stays within their kind', (
    tester,
  ) async {
    await pump(tester, turning: KindTurning.withinKind);
    await swipe(tester, 250);
    expect(shown(), 1);
    await swipe(tester, -250);
    expect(shown(), 2);
    await swipe(tester, -250);
    expect(shown(), 2);
    await swipeWithTwo(tester, -300);
    expect(shown(), 2);

    await pump(tester, turning: KindTurning.off);
    await swipe(tester, 250);
    expect(shown(), 2);
  });

  testWidgets('the words shrink into a narrow place, and are scrolled only '
      'where they would get too small', (tester) async {
    await tester.runAsync(loadShotFonts);
    Future<double> wordsIn(double width) async {
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: KindTitles(
                  kinds: _kinds,
                  selected: ItemType.manga,
                  count: '12',
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      return tester.getRect(find.text('Novel')).right;
    }

    final natural = await wordsIn(400);
    for (var width = natural - 0.2; width > natural * .86; width -= 0.7) {
      expect(await wordsIn(width), inInclusiveRange(width - 8, width));
      expect(find.byType(SingleChildScrollView), findsNothing);
    }
    await wordsIn(natural * .7);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
