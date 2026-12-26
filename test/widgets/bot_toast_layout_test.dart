import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/after_undo.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/tv_keys.dart';
import 'package:shiori/shiori.dart';

void main() {
  Future<void> tabsStayFree(WidgetTester tester, Size phone) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = phone;
    tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
    addTearDown(tester.view.reset);
    var tapped = -1;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: Scaffold(
          bottomNavigationBar: NavigationBar(
            onDestinationSelected: (i) => tapped = i,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.book), label: 'Library'),
              NavigationDestination(icon: Icon(Icons.more), label: 'More'),
            ],
          ),
        ),
      ),
    );

    final cancel = botToast('Added to the library', second: 100);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final message = tester.getRect(find.byType(ShioriToastCard));
    final tabs = tester.getRect(find.byType(NavigationBar));
    expect(message.bottom, lessThanOrEqualTo(tabs.top));
    expect(message.bottom, greaterThan(tabs.top - 16));
    await tester.tap(find.text('More'));
    expect(tapped, 1);

    cancel();
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets("a message leaves a phone's tabs free", (tester) async {
    await tabsStayFree(tester, const Size(393, 852));
    // As high as the shell says its bar is.
    addTearDown(() => tabBarFoot.value = null);
    for (final foot in [86.0, 140.0]) {
      await tester.pumpAndSettle();
      tabBarFoot.value = foot;
      final cancel = botToast('Added to the library', second: 100);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      final message = tester.getRect(find.byType(ShioriToastCard));
      expect(852 - message.bottom, inInclusiveRange(foot + 8, foot + 16));
      cancel();
      await tester.pump(const Duration(milliseconds: 250));
    }
  });

  testWidgets('a message stands above the small bar of the page in sight', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    tabBarFoot.value = 86;
    addTearDown(() => tabBarFoot.value = null);
    Widget small({required bool lowest, required double height}) => Align(
      alignment: Alignment.bottomCenter,
      child: MessagesAbove(
        lowest: lowest,
        child: SizedBox(height: height),
      ),
    );
    Future<void> show(List<Widget> pages) => tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: Stack(children: pages),
      ),
    );
    Future<double> foot() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      return 852 - tester.getRect(find.byType(ShioriToastCard)).bottom;
    }

    // Over the tab bar, in the place of it, on a page behind, and gone.
    await show([small(lowest: false, height: 60)]);
    final cancel = botToast('Added to the library', second: 100);
    await tester.pump();
    expect(await foot(), inInclusiveRange(86 + 60 + 8, 86 + 60 + 16));
    await show([small(lowest: true, height: 110)]);
    expect(await foot(), inInclusiveRange(110 + 8, 110 + 16));
    await show([
      TickerMode(enabled: false, child: small(lowest: true, height: 110)),
    ]);
    expect(await foot(), inInclusiveRange(86 + 8, 86 + 16));
    await show([small(lowest: false, height: 60)]);
    expect(await foot(), inInclusiveRange(86 + 60 + 8, 86 + 60 + 16));
    await show(const [SizedBox()]);
    expect(await foot(), inInclusiveRange(86 + 8, 86 + 16));
    cancel();
    await tester.pump(const Duration(milliseconds: 250));
  });

  for (final (name, window, free) in const [
    ('a phone on its side', Size(852, 393), 21.0),
    ("a computer's window", Size(1200, 800), 0.0),
  ]) {
    testWidgets('$name has a message just above its edge', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = window;
      tester.view.padding = FakeViewPadding(bottom: free);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          builder: BotToastInit(),
          navigatorObservers: [BotToastNavigatorObserver()],
          home: const Scaffold(),
        ),
      );

      final cancel = botToast('Added to the library', second: 100);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      final message = tester.getRect(find.byType(ShioriToastCard));
      expect(
        window.height - message.bottom,
        inInclusiveRange(ShioriSpace.s16, free + ShioriSpace.s24),
      );

      cancel();
      await tester.pump(const Duration(milliseconds: 250));
    });
  }

  testWidgets("a television's remote gets to the message its OK brought", (
    tester,
  ) async {
    debugIsTvOverride = true;
    addTearDown(() => debugIsTvOverride = null);
    watchTvOk();
    final did = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: Scaffold(
          body: Column(
            children: [
              TextButton(
                autofocus: true,
                onPressed: () => botToast(
                  'Removed from library',
                  actions: [ShioriToastAction('Undo', () => did.add('undo'))],
                ),
                child: const Text('Remove'),
              ),
              TextButton(
                onPressed: () => did.add('next'),
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.select);
    await press(LogicalKeyboardKey.select);
    expect(did, ['undo']);
    expect(find.text('Undo'), findsNothing);

    // An arrow goes on in the page at once.
    await press(LogicalKeyboardKey.select);
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.select);
    expect(did, ['undo', 'next']);
    await tester.pumpAndSettle(const Duration(seconds: 11));
  });

  testWidgets('a message about something under way outlasts the others', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    var stopped = 0;
    final progress = ValueNotifier<(String, double?)>(('1 of 3', 1 / 3));
    botToast(
      'Updating the library',
      progress: progress,
      second: 100,
      actions: [ShioriToastAction('Stop', () => stopped++)],
    );
    await settle();
    botToast('Removed from library', second: 100);
    await settle();
    final last = botToast('Added to the library', second: 100);
    await settle();
    expect(find.text('Removed from library'), findsNothing);
    expect(find.text('1 of 3'), findsOneWidget);

    // Above it, and it can be stopped meanwhile.
    expect(
      tester.getRect(find.byType(ShioriToastCard)).bottom,
      lessThan(tester.getRect(find.byType(ShioriProgressToast)).top),
    );

    progress.value = ('2 of 3', 2 / 3);
    await tester.pump();
    expect(find.text('2 of 3'), findsOneWidget);

    last();
    await settle();
    await tester.tap(find.text('Stop'));
    await settle();
    expect(stopped, 1);
    expect(find.text('2 of 3'), findsNothing);
  });

  testWidgets('a message takes the place of what was under way', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    void Function() begin() => botToast(
      'Updating the library',
      progress: ValueNotifier(('1 of 3', 1 / 3)),
      second: 100,
      actions: [
        ShioriToastAction('Stop', () => botToast('Stopped', second: 100)),
      ],
    );
    double foot(Type card) => tester.getRect(find.byType(card)).bottom;

    // Told as it ends.
    final end = begin();
    await settle();
    final place = foot(ShioriProgressToast);
    end();
    final told = botToast('12 new chapters', second: 100);
    await settle();
    expect(foot(ShioriToastCard), closeTo(place, 1));
    told();
    await settle();

    // Told by its own button.
    begin();
    await settle();
    await tester.tap(find.text('Stop'));
    await settle();
    expect(foot(ShioriToastCard), closeTo(place, 1));

    // One that stood above it comes down.
    final endAgain = begin();
    botToast('Removed from library', second: 100);
    await settle();
    botToast('Added to the library', second: 100);
    await settle();
    expect(foot(ShioriToastCard), lessThan(place - ShioriSpace.s8));
    endAgain();
    await settle();
    expect(foot(ShioriToastCard), closeTo(place, 1));
  });

  testWidgets('for a screen reader a message with Undo stays, and so does '
      'what waits for it', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );

    var done = false;
    afterUndo(() => done = true);
    botToast(
      'Removed from library',
      actions: [ShioriToastAction('Undo', () {})],
    );
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Removed from library'), findsOneWidget);
    expect(done, isFalse);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Removed from library'), findsNothing);
    expect(done, isTrue);
  });
}
