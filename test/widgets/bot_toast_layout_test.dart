import 'package:bot_toast/bot_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/router/router.dart';
import 'package:shiori/shiori.dart';

void main() {
  testWidgets('real Cloudflare toast keeps its message and action readable', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );

    final cancel = botToast(
      'Cloudflare verification required (HTTP 403)',
      second: 100,
      hasCloudFlare: true,
      url: 'https://example.com',
      maxLines: 2,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final message = find.text('Cloudflare verification required (HTTP 403)');
    final action = find.text('Resolve challenge');
    final accessibleAction = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == 'Resolve the Cloudflare challenge',
    );
    expect(message, findsOneWidget);
    expect(action, findsOneWidget);
    expect(accessibleAction, findsOneWidget);
    expect(
      tester.widget<Semantics>(accessibleAction).properties.onTap,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(message).width, greaterThan(150));
    expect(
      tester.getTopLeft(action).dy,
      greaterThan(tester.getBottomLeft(message).dy),
    );

    cancel();
    await tester.pump(const Duration(milliseconds: 250));
  });

  testWidgets("a message leaves a phone's tabs free", (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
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
      '',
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

    progress.value = ('2 of 3', 2 / 3);
    await tester.pump();
    expect(find.text('2 of 3'), findsOneWidget);

    // Under the message that came after it.
    last();
    await settle();
    await tester.tap(find.bySemanticsLabel('Stop'));
    await settle();
    expect(stopped, 1);
    expect(find.text('2 of 3'), findsNothing);
  });

  testWidgets('real Cloudflare toast handles large RTL text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    final botToastBuilder = BotToastInit();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: botToastBuilder(context, child),
            ),
          );
        },
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );

    final cancel = botToast(
      'Cloudflare verification required (HTTP 403)',
      second: 100,
      hasCloudFlare: true,
      url: 'https://example.com',
      maxLines: 2,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final action = find.text('Resolve challenge');
    expect(action, findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(action).right, lessThanOrEqualTo(320));
    expect(
      tester
          .getSize(find.widgetWithText(TextButton, 'Resolve challenge'))
          .height,
      greaterThanOrEqualTo(44),
    );

    cancel();
    await tester.pump(const Duration(milliseconds: 250));
  });
}
