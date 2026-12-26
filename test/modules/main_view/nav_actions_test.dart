import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/router/router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the tab one is on goes back to the top of its list', (
    tester,
  ) async {
    final lists = {
      for (final name in ['browse', 'next page', 'more'])
        name: ScrollController(initialScrollOffset: 900),
    };
    Widget list(String name) => ListView.builder(
      controller: lists[name],
      itemCount: 60,
      itemBuilder: (_, i) => SizedBox(height: 60, child: Text('$name $i')),
    );
    final router = GoRouter(
      initialLocation: '/browse',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => Scaffold(
            body: Column(
              children: [
                const SizedBox(height: 80, child: Text('Incognito mode')),
                Expanded(child: shell),
              ],
            ),
            bottomNavigationBar: Consumer(
              builder: (context, ref, _) => Row(
                children: [
                  for (final tab in ['/browse', '/more'])
                    TextButton(
                      onPressed: () => openNavDestination(
                        Scaffold.of(context).context,
                        ref,
                        tab,
                        isDoubleTap: false,
                      ),
                      child: Text(tab),
                    ),
                ],
              ),
            ),
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/browse',
                  builder: (_, _) => PageView(
                    allowImplicitScrolling: true,
                    children: [list('browse'), list('next page')],
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              preload: true,
              routes: [GoRoute(path: '/more', builder: (_, _) => list('more'))],
            ),
          ],
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        routerProvider.overrideWithValue(router),
        visibleNavDestinationsProvider.overrideWithValue(['/browse', '/more']),
      ],
    );
    addTearDown(container.dispose);
    container.listen(routerCurrentLocationStateProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    Map<String, double> places() => {
      for (final MapEntry(:key, :value) in lists.entries)
        key: value.offset.roundToDouble(),
    };
    expect(places(), {'browse': 900, 'next page': 900, 'more': 900});

    await tester.tap(find.text('/browse'));
    await tester.pumpAndSettle();
    expect(places(), {'browse': 0, 'next page': 900, 'more': 900});

    await tester.tap(find.text('/more'));
    await tester.pumpAndSettle();
    expect(find.text('more 15').hitTestable(), findsOneWidget);
    expect(places()['more'], 900, reason: 'opening a tab keeps its place');
    await tester.tap(find.text('/more'));
    await tester.pumpAndSettle();
    expect(places()['more'], 0);
  });
}
