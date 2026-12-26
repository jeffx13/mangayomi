import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/main_view/widgets/mobile_bottom_navigation.dart';
import 'package:mangayomi/modules/widgets/docked_nav_bar.dart';
import 'package:mangayomi/modules/widgets/floating_nav_bar.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../support/test_app.dart';

const _screen = Size(393, 852);

Widget _app(TabBarStyle style, {double inset = 34, double textScale = 1}) =>
    ProviderScope(
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: EdgeInsets.only(bottom: inset),
            viewPadding: EdgeInsets.only(bottom: inset),
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: Scaffold(
          extendBody: style == TabBarStyle.glass,
          body: const SizedBox.expand(),
          bottomNavigationBar: MainMobileBottomNavigation(
            isLongPressed: false,
            location: '/browse',
            currentIndex: 0,
            style: style,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                label: 'Browse',
              ),
              NavigationDestination(
                icon: Icon(Icons.more_horiz),
                label: 'More',
              ),
            ],
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    );

/// The bar as it is seen, and whether its names are.
Future<(Rect, bool)> _bar(WidgetTester tester, Widget app) async {
  useScreen(tester, _screen);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  final glass = find.byType(ShioriGlass);
  return (
    tester.getRect(
      glass.evaluate().isEmpty ? find.byType(DockedNavBar) : glass,
    ),
    find.text('Browse').evaluate().isNotEmpty,
  );
}

void main() {
  tearDown(() => debugPlatformOverride = null);

  testWidgets('each bar has its own height on an iPhone', (tester) async {
    debugPlatformOverride = TargetPlatform.iOS;

    final (glass, glassNamed) = await _bar(tester, _app(TabBarStyle.glass));
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(glass, const Rect.fromLTRB(20, 852 - 22 - 64, 373, 852 - 22));
    expect(glassNamed, isTrue);

    final (plain, plainNamed) = await _bar(tester, _app(TabBarStyle.plain));
    expect(plain, const Rect.fromLTRB(0, 852 - 84, 393, 852));
    expect(plainNamed, isTrue);

    final (small, smallNamed) = await _bar(tester, _app(TabBarStyle.small));
    expect(small, const Rect.fromLTRB(0, 852 - 66, 393, 852));
    expect(smallNamed, isFalse);
    expect(
      find.byWidgetPredicate((w) => w is Tooltip && w.message == 'Browse'),
      findsOneWidget,
    );
  });

  testWidgets('elsewhere they stand clear of the system\'s bar', (
    tester,
  ) async {
    debugPlatformOverride = TargetPlatform.android;

    final (glass, _) = await _bar(tester, _app(TabBarStyle.glass, inset: 24));
    expect(glass.bottom, 852 - 24 - 8);
    final (plain, _) = await _bar(tester, _app(TabBarStyle.plain, inset: 24));
    expect(plain.height, 64 + 24);
    final (small, _) = await _bar(tester, _app(TabBarStyle.small, inset: 24));
    expect(small.height, 40 + 16);
  });

  testWidgets('a bar grows with its names, up to one and a half times', (
    tester,
  ) async {
    debugPlatformOverride = TargetPlatform.iOS;
    for (final style in [TabBarStyle.glass, TabBarStyle.plain]) {
      final (usual, _) = await _bar(tester, _app(style));
      final (large, _) = await _bar(tester, _app(style, textScale: 1.5));
      final (huge, _) = await _bar(tester, _app(style, textScale: 3));
      expect(large.height, greaterThan(usual.height));
      expect(huge.height, large.height);
      final name = tester.getRect(find.text('Browse'));
      expect(name.bottom, lessThanOrEqualTo(huge.bottom));
      expect(tester.takeException(), isNull);
    }
  });
}
