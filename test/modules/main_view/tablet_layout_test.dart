import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/main_view/widgets/tablet_layout.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the page keeps its place beside the tabs while selecting', (
    tester,
  ) async {
    Widget app({required bool selecting}) => ProviderScope(
      overrides: [tabBarStyleProvider.overrideWithValue(TabBarStyle.plain)],
      child: MaterialApp(
        home: Scaffold(
          body: MainTabletLayout(
            isLongPressed: selecting,
            location: '/MangaLibrary',
            dest: const ['/MangaLibrary', '/more'],
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.book),
                label: Text('Library'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.more_horiz),
                label: Text('More'),
              ),
            ],
            currentIndex: 0,
            child: const Placeholder(),
          ),
        ),
      ),
    );

    await tester.pumpWidget(app(selecting: false));
    final page = tester.getRect(find.byType(Placeholder));
    expect(find.text('More').hitTestable(), findsOneWidget);

    await tester.pumpWidget(app(selecting: true));
    expect(tester.getRect(find.byType(Placeholder)), page);
    expect(find.text('More').hitTestable(), findsNothing);
  });

  testWidgets('on a turned phone the tabs stand beside the page, not over it', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(852, 393)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(left: 59, right: 59, bottom: 21)
      ..viewPadding = const FakeViewPadding(left: 59, right: 59, bottom: 21);
    addTearDown(tester.view.reset);

    for (final rtl in [false, true]) {
      late EdgeInsets padding;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [tabBarStyleProvider.overrideWithValue(TabBarStyle.glass)],
          child: MaterialApp(
            builder: (context, child) => Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: Scaffold(
              body: MainTabletLayout(
                isLongPressed: false,
                location: '/more',
                dest: const ['/MangaLibrary', '/more'],
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.book),
                    label: Text('Library'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.more_horiz),
                    label: Text('More'),
                  ),
                ],
                currentIndex: 1,
                child: Builder(
                  builder: (context) {
                    padding = MediaQuery.paddingOf(context);
                    return const Placeholder();
                  },
                ),
              ),
            ),
          ),
        ),
      );

      final rail = tester.getRect(find.byType(NavigationRail));
      final page = tester.getRect(find.byType(Placeholder));
      final icon = tester.getRect(find.byIcon(Icons.book));
      // The ground runs to the screen's edges, the items clear of the cutout.
      // As wide as its names and the cutout, not the tablet's fixed rail.
      expect(rail.width, greaterThan(100));
      expect(rail.height, 393);
      if (rtl) {
        expect(rail.right, 852);
        expect(page.right, rail.left);
        expect(icon.right, lessThanOrEqualTo(852 - 59));
        expect(padding, const EdgeInsets.only(left: 59, bottom: 21));
      } else {
        expect(rail.left, 0);
        expect(page.left, rail.right);
        expect(icon.left, greaterThanOrEqualTo(59));
        expect(padding, const EdgeInsets.only(right: 59, bottom: 21));
      }
    }
  });
}
