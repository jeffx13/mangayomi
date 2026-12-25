import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/main_view/widgets/shell_tabs.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

const _routes = ['/MangaLibrary', '/AnimeLibrary', '/NovelLibrary', '/history'];

void main() {
  setUp(openTestDb);
  tearDown(() => debugIsTvOverride = null);

  Future<GoRouter> pump(WidgetTester tester) async {
    useScreen(tester, const Size(393, 600));
    final router = GoRouter(
      initialLocation: _routes.first,
      routes: [
        StatefulShellRoute(
          builder: (_, _, shell) => shell,
          navigatorContainerBuilder: (_, shell, children) =>
              ShellTabs(index: shell.currentIndex, children: children),
          branches: [
            for (final route in _routes)
              StatefulShellBranch(
                routes: [GoRoute(path: route, builder: (_, _) => Text(route))],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: testRouterApp(router)));
    await tester.pumpAndSettle();
    return router;
  }

  for (final (tv, kept) in [(false, 'kept as it was left'), (true, 'let go')]) {
    testWidgets('${tv ? 'on a television' : 'elsewhere'} a tab is $kept', (
      tester,
    ) async {
      debugIsTvOverride = tv;
      final router = await pump(tester);
      expect(find.text('/MangaLibrary'), findsOneWidget);

      router.go('/history');
      await tester.pumpAndSettle();
      expect(find.text('/history'), findsOneWidget);
      expect(find.text('/MangaLibrary'), findsNothing);
      expect(
        find.text('/MangaLibrary', skipOffstage: false),
        tv ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('a link away from a search ends the typing for good', (
    tester,
  ) async {
    useScreen(tester, const Size(393, 600));
    const library = ['/MangaLibrary', '/AnimeLibrary'];
    final router = GoRouter(
      initialLocation: library.first,
      routes: [
        StatefulShellRoute(
          builder: (_, _, shell) => shell,
          navigatorContainerBuilder: (_, shell, children) =>
              ShellTabs(index: shell.currentIndex, children: children),
          branches: [
            for (final (key, routes) in [
              ('library', library),
              ('activity', ['/history']),
            ])
              StatefulShellBranch(
                routes: [
                  for (final route in routes)
                    GoRoute(
                      path: route,
                      // As the app's, one page whichever kind it shows.
                      pageBuilder: (_, _) => MaterialPage(
                        key: ValueKey(key),
                        name: route,
                        child: Material(child: TextField(key: ValueKey(key))),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: testRouterApp(router)));

    final field = find.byKey(const ValueKey('library'));
    final scope = FocusScope.of(
      tester.element(
        find.descendant(of: field, matching: find.byType(EditableText)),
      ),
    );
    // A tab opened for the first time takes the focus, one seen before not.
    for (final time in ['first', 'second']) {
      await tester.tap(field);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);

      router.go('/history');
      await tester.pumpAndSettle();
      expect(scope.hasFocus, isFalse, reason: 'the $time time');
      // Whatever it remembers has the focus as soon as the page gets it.
      expect(scope.focusedChild, isNull, reason: 'the $time time');

      for (final route in library) {
        router.go(route);
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isFalse, reason: route);
      }
    }
  });
}
