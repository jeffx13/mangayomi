import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/main_view/widgets/tablet_layout.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the page keeps its place beside the tabs while selecting', (
    tester,
  ) async {
    Widget app({required bool selecting}) => ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => MainTabletLayout(
              isLongPressed: selecting,
              location: '/MangaLibrary',
              dest: const ['/MangaLibrary', '/more'],
              currentIndex: 0,
              ref: ref,
              buildNavigationWidgetsDesktop: (_, _, _) => const [
                NavigationRailDestination(
                  icon: Icon(Icons.book),
                  label: Text('Library'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.more_horiz),
                  label: Text('More'),
                ),
              ],
              child: const Placeholder(),
            ),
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
}
