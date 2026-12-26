import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../support/test_app.dart';

Widget _host({
  required bool visible,
  double inset = 0,
  TabBarStyle style = TabBarStyle.plain,
}) => ProviderScope(
  key: ValueKey(style),
  overrides: [tabBarStyleProvider.overrideWithValue(style)],
  child: MaterialApp(
    theme: testTheme(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(padding: EdgeInsets.only(bottom: inset)),
        child: FloatingNavigationScope(
          enabled: style == TabBarStyle.glass,
          child: Scaffold(
            bottomNavigationBar: BottomSelectBar(
              isVisible: visible,
              actions: [
                ShioriBarAction(
                  id: 'delete',
                  icon: const Icon(Icons.delete),
                  label: 'Delete',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  tearDown(() => debugPlatformOverride = null);

  double height(WidgetTester tester) =>
      tester.getSize(find.byType(BottomSelectBar)).height;

  testWidgets('the strip is as high as the tab bar, down to the edge', (
    tester,
  ) async {
    for (final (platform, style, inset, expected) in [
      (TargetPlatform.iOS, TabBarStyle.plain, 34.0, 84.0),
      // No home indicator: the names still fit.
      (TargetPlatform.iOS, TabBarStyle.plain, 0.0, 57.0),
      (TargetPlatform.android, TabBarStyle.plain, 24.0, 88.0),
      (TargetPlatform.windows, TabBarStyle.plain, 0.0, 64.0),
      // Higher than a tab bar without names, by what they need.
      (TargetPlatform.iOS, TabBarStyle.small, 34.0, 73.0),
      (TargetPlatform.android, TabBarStyle.small, 48.0, 105.0),
    ]) {
      debugPlatformOverride = platform;
      await tester.pumpWidget(_host(visible: true, inset: inset, style: style));
      await tester.pumpAndSettle();
      expect(height(tester), expected, reason: '$platform $style $inset');
      expect(find.byType(ShioriGlass), findsNothing);
      // The name stands clear of the screen's edge.
      expect(
        tester.getRect(find.text('Delete')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(Scaffold)).bottom),
      );
    }
  });

  testWidgets('over glass it is a capsule clear of the edges', (tester) async {
    debugPlatformOverride = TargetPlatform.iOS;
    const glass = TabBarStyle.glass;
    await tester.pumpWidget(_host(visible: true, inset: 34, style: glass));
    await tester.pumpAndSettle();
    final screen = tester.getRect(find.byType(Scaffold));
    final capsule = tester.getRect(find.byType(ShioriGlass));
    expect(screen.bottom - capsule.bottom, 22);
    expect(capsule.left, 20);
    expect(screen.right - capsule.right, 20);
    expect(capsule.height, 64);

    await tester.pumpWidget(_host(visible: false, inset: 34, style: glass));
    await tester.pumpAndSettle();
    expect(find.byType(ShioriGlass), findsNothing);
    expect(height(tester), 0);
  });

  testWidgets('a hidden bar keeps its actions out of the semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(visible: true));
    await tester.pumpAndSettle();
    expect(find.semantics.byAction(SemanticsAction.tap), findsWidgets);
    await tester.pumpWidget(_host(visible: false));
    await tester.pump();
    expect(find.semantics.byAction(SemanticsAction.tap), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    handle.dispose();
  });
}
