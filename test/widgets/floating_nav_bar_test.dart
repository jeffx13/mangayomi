import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/floating_nav_bar.dart';

const _destinations = [
  NavigationDestination(
    icon: Icon(Icons.collections_bookmark_outlined),
    selectedIcon: Icon(Icons.collections_bookmark_rounded),
    label: 'Manga',
  ),
  NavigationDestination(
    icon: Icon(Icons.video_library_outlined),
    selectedIcon: Icon(Icons.video_library_rounded),
    label: 'Anime',
  ),
  NavigationDestination(
    icon: Icon(Icons.explore_outlined),
    selectedIcon: Icon(Icons.explore_rounded),
    label: 'Browse',
  ),
];

Widget _host({
  required int index,
  List<NavigationDestination> destinations = _destinations,
  ValueChanged<int>? onSelected,
  double shrink = 0,
  VoidCallback? onWake,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  builder: (context, child) =>
      Directionality(textDirection: direction, child: child!),
  home: Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      // Width only: a height would force the bar to fill it and hide what
      // several of these tests measure.
      child: SizedBox(
        width: 360,
        child: FloatingNavBar(
          destinations: destinations,
          currentIndex: index,
          onSelected: onSelected ?? (_) {},
          shrink: shrink,
          onWake: onWake,
        ),
      ),
    ),
  ),
);

/// The painted pill: the box around it spans the bar's full height, gap
/// included.
Rect _pillRect(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(AnimatedPositioned),
    matching: find.byType(AnimatedContainer),
  ),
);

Rect _barRect(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(FloatingNavBar),
    matching: find.byType(ClipRRect),
  ),
);

void main() {
  group("shrink", _shrinkTests);
  group("wake", _wakeTests);

  testWidgets('the highlight sits under the selected destination', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 1));
    await tester.pumpAndSettle();

    final pill = _pillRect(tester);
    final icon = tester.getRect(find.byIcon(Icons.video_library_rounded).first);
    expect(
      pill.center.dx,
      moreOrLessEquals(icon.center.dx, epsilon: 1),
      reason: 'the pill should be centred on the icon it highlights',
    );
  });

  testWidgets('the highlight sits under the selected destination in RTL', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0, direction: TextDirection.rtl));
    await tester.pumpAndSettle();
    final icon = tester.getRect(
      find.byIcon(Icons.collections_bookmark_rounded).first,
    );
    expect(
      _pillRect(tester).center.dx,
      moreOrLessEquals(icon.center.dx, epsilon: 1),
    );
  });

  testWidgets('a drag in RTL drops on the tab under the finger', (
    tester,
  ) async {
    int? picked;
    await tester.pumpWidget(
      _host(
        index: 0,
        direction: TextDirection.rtl,
        onSelected: (i) => picked = i,
      ),
    );
    await tester.pumpAndSettle();
    final target = tester.getCenter(find.byIcon(Icons.explore_outlined).first);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.collections_bookmark_rounded).first),
    );
    await gesture.moveTo(target);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(picked, 2);
  });

  testWidgets('the highlight travels when the selection changes', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final before = _pillRect(tester);

    await tester.pumpWidget(_host(index: 2));
    // Halfway through the transition it must be neither where it started nor
    // where it is going, which is what distinguishes a slide from a jump.
    await tester.pump(const Duration(milliseconds: 130));
    final midway = _pillRect(tester);
    expect(midway.left, greaterThan(before.left));

    await tester.pumpAndSettle();
    final after = _pillRect(tester);
    expect(after.left, greaterThan(midway.left));

    final bar = _barRect(tester);
    expect(
      bar.right - after.right,
      moreOrLessEquals(after.top - bar.top, epsilon: 0.5),
      reason: 'the last slot keeps the same inset as every other side',
    );
  });

  testWidgets('tapping a destination reports its index', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(_host(index: 0, onSelected: taps.add));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.explore_outlined));
    expect(taps, [2]);
  });

  testWidgets('a keyboard reaches a destination by Tab and takes it by Enter', (
    tester,
  ) async {
    final taps = <int>[];
    await tester.pumpWidget(_host(index: 0, onSelected: taps.add));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, [1]);
  });

  testWidgets('each tab has its name under the icon, for eyes and readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(index: 1));
    await tester.pumpAndSettle();

    expect(
      tester.getCenter(find.text('Anime')).dy,
      greaterThan(
        tester.getCenter(find.byIcon(Icons.video_library_rounded)).dy,
      ),
    );
    for (final (name, chosen) in [('Anime', true), ('Browse', false)]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(
          label: name,
          isSelected: chosen,
          isButton: true,
          hasTapAction: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('the pill follows the pointer during a drag', (tester) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final start = _pillRect(tester);

    final gesture = await tester.startGesture(start.center);
    await gesture.moveBy(const Offset(80, 0));
    // The bar grows as a drag starts, which moves the pill by itself for a few
    // frames.
    await tester.pumpAndSettle();
    final mid = _pillRect(tester);
    expect(mid.left, greaterThan(start.left));

    // No easing on the pill itself, so a further pump must not move it.
    await tester.pump(const Duration(milliseconds: 200));
    expect(_pillRect(tester).left, moreOrLessEquals(mid.left, epsilon: 0.5));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the tab only changes once the pill is let go', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(_host(index: 0, onSelected: taps.add));
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(_pillRect(tester).center);
    await gesture.moveBy(const Offset(240, 0));
    await tester.pump();
    expect(taps, isEmpty, reason: 'dragging alone must not navigate');

    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, [2]);
  });

  testWidgets('a drag returned to its own slot changes nothing', (
    tester,
  ) async {
    final taps = <int>[];
    await tester.pumpWidget(_host(index: 1, onSelected: taps.add));
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(_pillRect(tester).center);
    await gesture.moveBy(const Offset(90, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-90, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(taps, isEmpty);
  });

  testWidgets('dragging over a tab does not fill it', (tester) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.collections_bookmark_rounded), findsOneWidget);

    final gesture = await tester.startGesture(_pillRect(tester).center);
    await gesture.moveBy(const Offset(240, 0));
    await tester.pumpAndSettle();

    // Fill and weight stay with the selected tab until the drag is over.
    expect(find.byIcon(Icons.explore_rounded), findsNothing);
    expect(find.byIcon(Icons.collections_bookmark_rounded), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the pill widens as it is pulled along', (tester) async {
    await tester.pumpWidget(_host(index: 1));
    await tester.pumpAndSettle();
    final resting = _pillRect(tester).width;

    final gesture = await tester.startGesture(_pillRect(tester).center);
    // The move starts the drag; the pill is measured once it is at the finger.
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.moveBy(const Offset(20, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(
      _pillRect(tester).width,
      greaterThan(resting),
      reason: 'a fast drag should stretch it',
    );

    await gesture.moveBy(const Offset(-80, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_pillRect(tester).width, moreOrLessEquals(resting, epsilon: 1));
  });

  testWidgets('past the end the pill pins without growing backwards', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 1));
    await tester.pumpAndSettle();
    final resting = _pillRect(tester).width;

    final gesture = await tester.startGesture(_pillRect(tester).center);
    await gesture.moveBy(const Offset(400, 0));
    // The pill sets out for the finger only now.
    await tester.pump(const Duration(milliseconds: 300));
    // Let the speed stretch decay before measuring, so what is left is only
    // the edge behaviour.
    for (var i = 0; i < 12; i++) {
      await gesture.moveBy(const Offset(1, 0));
      await tester.pump();
    }

    final pill = _pillRect(tester);
    final bar = _barRect(tester);
    expect(
      bar.right - pill.right,
      moreOrLessEquals(pill.top - bar.top, epsilon: 1),
      reason: 'it pins at the cap but keeps its inset, like at rest',
    );
    expect(
      pill.width,
      lessThan(resting + 8),
      reason:
          'pushing right must not widen the pill leftwards, away from the '
          'push; the bar takes the give instead',
    );

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the whole bar zooms while the pill is dragged', (tester) async {
    await tester.pumpWidget(_host(index: 1));
    await tester.pumpAndSettle();
    final resting = _barRect(tester);

    final gesture = await tester.startGesture(_pillRect(tester).center);
    await gesture.moveBy(const Offset(30, 0));
    await tester.pumpAndSettle();

    final lifted = _barRect(tester);
    // A zoom, not a stretch: both axes grow by the same factor, so the bar
    // keeps its proportions instead of deforming.
    final sx = lifted.width / resting.width;
    final sy = lifted.height / resting.height;
    expect(sy, greaterThan(1.0));
    expect(
      sx,
      greaterThan(1.0),
      reason: 'width has to scale too, or it is a stretch',
    );
    expect(
      sx,
      moreOrLessEquals(sy, epsilon: 0.02),
      reason: 'uniform scale keeps the proportions',
    );

    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      _barRect(tester).height,
      moreOrLessEquals(resting.height, epsilon: 0.5),
    );
  });

  testWidgets('grabbing another tab pulls the pill over, not teleports it', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final start = _pillRect(tester).center.dx;

    // Press on the far tab and drag from there.
    final target = tester.getCenter(find.byIcon(Icons.explore_outlined));
    final gesture = await tester.startGesture(target);
    // Enough to clear the touch slop in one go, so the drag is definitely
    // running by the time the first frame is measured.
    await gesture.moveBy(const Offset(40, 0));
    // The animation starts from the old value: only the second frame moves.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final partway = _pillRect(tester).center.dx;
    expect(
      partway,
      greaterThan(start),
      reason: 'it should have set off towards the finger',
    );
    expect(
      partway,
      lessThan(target.dx),
      reason: 'and should still be on its way, not already there',
    );

    await tester.pump(const Duration(milliseconds: 400));
    expect(
      _pillRect(tester).center.dx,
      greaterThan(partway),
      reason: 'it keeps going and arrives',
    );

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the bar reports its own height, not the screen height', (
    tester,
  ) async {
    // A bar that fills the height Scaffold offers it looks right, but
    // extendBody hands that height to every page as bottom padding.
    late double bodyBottomInset;
    late Size barSize;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          extendBody: true,
          bottomNavigationBar: FloatingNavBar(
            destinations: _destinations,
            currentIndex: 0,
            onSelected: (_) {},
          ),
          body: Builder(
            builder: (context) {
              bodyBottomInset = MediaQuery.paddingOf(context).bottom;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    barSize = tester.getSize(find.byType(FloatingNavBar));

    final screen = tester.getSize(find.byType(Scaffold)).height;
    expect(
      barSize.height,
      lessThan(screen / 3),
      reason: 'the bar box swallowed the screen',
    );
    expect(
      bodyBottomInset,
      moreOrLessEquals(barSize.height, epsilon: 1),
      reason: 'the inset handed to the body has to be the bar, nothing more',
    );
  });

  testWidgets('grabbing the pill itself tracks at once, without easing', (
    tester,
  ) async {
    // Eased towards a target that moves with the finger, the pill would
    // stutter.
    await tester.pumpWidget(_host(index: 1));
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(_pillRect(tester).center);
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    final first = _pillRect(tester).center.dx;

    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    final second = _pillRect(tester).center.dx;

    expect(second - first, moreOrLessEquals(30, epsilon: 2));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a tap lifts the bar the same way a drag does', (tester) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final resting = _barRect(tester);

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(
      _barRect(tester).height,
      greaterThan(resting.height),
      reason: 'a press should react, not only a drag',
    );

    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(
      _barRect(tester).height,
      moreOrLessEquals(resting.height, epsilon: 0.5),
      reason: 'and settle back on its own',
    );
  });
}

void _shrinkTests() {
  // The capsule is what gets scaled; FloatingNavBar itself is the slot around
  // it and deliberately keeps its size.
  final barRect = _barRect;

  testWidgets('rests at full size', (tester) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final rest = barRect(tester);

    await tester.pumpWidget(_host(index: 0, shrink: 0));
    await tester.pumpAndSettle();
    expect(barRect(tester), rest);
  });

  testWidgets('draws in towards its own centre, not off to one side', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final rest = barRect(tester);

    await tester.pumpWidget(_host(index: 0, shrink: 1));
    await tester.pumpAndSettle();
    final shrunk = barRect(tester);

    expect(shrunk.width, lessThan(rest.width));
    expect(
      shrunk.center.dx,
      moreOrLessEquals(rest.center.dx, epsilon: 0.5),
      reason: 'both sides should come in by the same amount',
    );
    expect(shrunk.left - rest.left, greaterThan(0));
    expect(
      shrunk.left - rest.left,
      moreOrLessEquals(rest.right - shrunk.right, epsilon: 0.5),
    );
  });

  testWidgets('settles on the same bottom line instead of dropping', (
    tester,
  ) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final rest = barRect(tester);

    await tester.pumpWidget(_host(index: 0, shrink: 1));
    await tester.pumpAndSettle();
    final shrunk = barRect(tester);

    expect(
      shrunk.bottom,
      moreOrLessEquals(rest.bottom, epsilon: 0.5),
      reason: 'anchored on the bottom axis, so only the top edge moves',
    );
    expect(shrunk.height, lessThan(rest.height));
    expect(shrunk.top, greaterThan(rest.top));
  });

  testWidgets('the slot it sits in keeps its size, so pages do not reflow', (
    tester,
  ) async {
    Size slot(WidgetTester tester) =>
        tester.getSize(find.byType(FloatingNavBar));

    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final rest = slot(tester);

    await tester.pumpWidget(_host(index: 0, shrink: 1));
    await tester.pumpAndSettle();
    expect(slot(tester), rest);
  });

  testWidgets('animates rather than snapping', (tester) async {
    await tester.pumpWidget(_host(index: 0));
    await tester.pumpAndSettle();
    final rest = barRect(tester).width;

    await tester.pumpWidget(_host(index: 0, shrink: 1));
    await tester.pump(const Duration(milliseconds: 60));
    final mid = barRect(tester).width;

    await tester.pumpAndSettle();
    final settled = barRect(tester).width;

    expect(mid, lessThan(rest));
    expect(mid, greaterThan(settled));
  });

  testWidgets('still tappable while shrunk', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(_host(index: 0, onSelected: taps.add, shrink: 1));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pumpAndSettle();
    expect(taps, isNotEmpty);
  });
}

void _wakeTests() {
  testWidgets('a touch anywhere on the bar asks for full size back', (
    tester,
  ) async {
    var wakes = 0;
    await tester.pumpWidget(_host(index: 0, shrink: 1, onWake: () => wakes++));
    await tester.pumpAndSettle();

    // The middle of the bar, which is a gap between items rather than an item.
    await tester.tapAt(_barRect(tester).center);
    await tester.pumpAndSettle();
    expect(wakes, greaterThan(0));
  });

  testWidgets('tapping a tab wakes it as well as selecting', (tester) async {
    var wakes = 0;
    await tester.pumpWidget(_host(index: 0, shrink: 1, onWake: () => wakes++));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pumpAndSettle();
    expect(wakes, greaterThan(0));
  });

  testWidgets('dragging the pill wakes it', (tester) async {
    var wakes = 0;
    await tester.pumpWidget(_host(index: 0, shrink: 1, onWake: () => wakes++));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(FloatingNavBar), const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(wakes, greaterThan(0));
  });

  testWidgets('landing on another tab wakes it however it was reached', (
    tester,
  ) async {
    var wakes = 0;
    // No touch at all: the index changes underneath it, as a page swipe does.
    await tester.pumpWidget(_host(index: 0, shrink: 1, onWake: () => wakes++));
    await tester.pumpAndSettle();
    expect(wakes, 0, reason: 'nothing has happened yet');

    await tester.pumpWidget(_host(index: 2, shrink: 1, onWake: () => wakes++));
    await tester.pumpAndSettle();
    expect(wakes, 1);
  });

  testWidgets('a rebuild on the same tab does not wake it', (tester) async {
    var wakes = 0;
    await tester.pumpWidget(_host(index: 1, shrink: 1, onWake: () => wakes++));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host(index: 1, shrink: 1, onWake: () => wakes++));
    await tester.pumpAndSettle();
    expect(wakes, 0);
  });

  testWidgets('shrinking never puts the bar in its own layer', (tester) async {
    // Given a filterQuality, Transform paints into a layer of its own, which
    // the glass would blur instead of the page behind the bar.
    for (final shrink in const [0.0, 0.5, 1.0]) {
      await tester.pumpWidget(_host(index: 0, shrink: shrink));
      await tester.pumpAndSettle();

      final quality = tester
          .widgetList<Transform>(find.byType(Transform))
          .map((t) => t.filterQuality)
          .where((q) => q != null)
          .toList();
      expect(
        quality,
        isEmpty,
        reason: 'a filterQuality at shrink $shrink would break the backdrop',
      );
    }
  });
}
