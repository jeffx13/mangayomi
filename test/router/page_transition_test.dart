import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/router/router.dart';

import '../support/test_app.dart';

/// Pushes '/next' and returns the opacities of the fades around its page a
/// little into the transition.
Future<List<double>> _fadesMidway(WidgetTester tester, GoRoute next) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (_, state) => transitionPage(
          key: state.pageKey,
          child: const Scaffold(body: Text('home')),
        ),
      ),
      next,
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(
      theme: testTheme(brightness: Brightness.dark),
      routerConfig: router,
    ),
  );
  router.push('/next');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 150));
  return tester
      .widgetList<FadeTransition>(
        find.ancestor(
          of: find.text('next'),
          matching: find.byType(FadeTransition),
        ),
      )
      .map((fade) => fade.opacity.value)
      .toList();
}

void main() {
  testWidgets('a page starts beside the cutout of a phone held sideways', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(852, 393)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(left: 59, right: 59, bottom: 21);
    addTearDown(tester.view.reset);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, home: const Text('home')),
    );

    Future<Rect> opened({required bool fullWidth}) async {
      final key = UniqueKey();
      navigator.currentState!.push(
        createRoute<void>(
          page: SizedBox.expand(key: key),
          fullWidth: fullWidth,
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.byKey(key));
    }

    expect(
      await opened(fullWidth: false),
      const Rect.fromLTRB(59, 0, 793, 393),
    );
    expect(await opened(fullWidth: true), const Rect.fromLTRB(0, 0, 852, 393));
  });

  testWidgets('a page under another is built for a turned screen only as it '
      'is seen again', (tester) async {
    useScreen(tester, const Size(393, 852));
    final built = <Size>[];
    final router = GoRouter(
      routes: [
        for (final name in ['home', 'next'])
          GoRoute(
            path: name == 'home' ? '/' : '/$name',
            pageBuilder: (_, state) => transitionPage(
              key: state.pageKey,
              child: Builder(
                builder: (context) {
                  final size = MediaQuery.sizeOf(context);
                  if (name == 'home') built.add(size);
                  return Text('$name ${size.width.round()}');
                },
              ),
            ),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/next');
    await tester.pumpAndSettle();
    built.clear();

    tester.view.physicalSize = const Size(852, 393);
    await tester.pumpAndSettle();
    expect(find.text('next 852'), findsOneWidget);
    expect(built, isEmpty);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('home 852'), findsOneWidget);
  });

  testWidgets('a page built by transitionPage moves on the theme\'s axis', (
    tester,
  ) async {
    final fades = await _fadesMidway(
      tester,
      GoRoute(
        path: '/next',
        pageBuilder: (_, state) => transitionPage(
          key: state.pageKey,
          child: const Scaffold(body: Text('next')),
        ),
      ),
    );

    // Halfway through, the incoming page is fading in.
    expect(fades.any((o) => o > 0 && o < 1), isTrue);
  });
}
