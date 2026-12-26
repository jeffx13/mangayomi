import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late GoRouter router;
  var locked = false;
  var searching = false;
  var found = 0;

  setUp(() {
    locked = false;
    searching = false;
    found = 0;
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => PageKeys(
            find: () => found++,
            child: const Scaffold(body: Text('home')),
          ),
          routes: [
            GoRoute(
              path: 'next',
              builder: (_, _) => PageKeys(
                close: () {
                  if (!searching) return false;
                  searching = false;
                  return true;
                },
                child: StatefulBuilder(
                  builder: (context, _) => PopScope(
                    canPop: !locked,
                    child: Scaffold(
                      body: Column(
                        children: [
                          const Text('next'),
                          TextButton(
                            autofocus: true,
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) =>
                                  const AlertDialog(title: Text('dialog')),
                            ),
                            child: const Text('open'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        builder: (_, child) => DesktopKeys(router: router, child: child!),
      ),
    );
    router.push('/next');
    await tester.pumpAndSettle();
  }

  Future<void> altLeft(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
  }

  Future<void> mouseBack(WidgetTester tester) async {
    final gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: kBackMouseButton,
    );
    await gesture.down(const Offset(100, 100));
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('Esc closes what the page has open, then leaves it', (
    tester,
  ) async {
    await pump(tester);
    searching = true;
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(searching, isFalse);
    expect(find.text('next'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a locked page stays for Alt+Left and the back button', (
    tester,
  ) async {
    locked = true;
    await pump(tester);
    await altLeft(tester);
    await mouseBack(tester);
    expect(find.text('next'), findsOneWidget);
  });

  testWidgets('Alt+Left and the back button go back', (tester) async {
    await pump(tester);
    await altLeft(tester);
    expect(find.text('home'), findsOneWidget);
    router.push('/next');
    await tester.pumpAndSettle();
    await mouseBack(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('Esc closes a dialog and nothing below it', (tester) async {
    await pump(tester);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('dialog'), findsNothing);
    expect(find.text('next'), findsOneWidget);
  });

  testWidgets('Ctrl+F finds on the page on screen only', (tester) async {
    await pump(tester);
    Future<void> ctrlF() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    }

    await ctrlF();
    expect(found, 0, reason: 'the page with a search is underneath');
    router.pop();
    await tester.pumpAndSettle();
    await ctrlF();
    expect(found, 1);
    // AltGr is Ctrl and Alt held, and types a sign on some layouts.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altRight);
    await ctrlF();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altRight);
    expect(found, 1);
  });
}
