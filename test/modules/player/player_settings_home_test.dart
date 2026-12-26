import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('settings home can run a portrait-only action', (tester) async {
    var actionCalled = false;

    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SettingsDrilldown(
            title: 'Settings',
            entries: [
              DrilldownSection(
                id: 'share',
                label: 'Share',
                icon: Icons.share_outlined,
                onTap: (_) => actionCalled = true,
              ),
            ],
            onClose: () {},
            opened: 'share',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Share'));
    await tester.pump();

    expect(actionCalled, isTrue);
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
    expect(find.byKey(const ValueKey('section-0')), findsNothing);
  });

  testWidgets('boxes, then rows, and the rest behind More settings', (
    tester,
  ) async {
    final autoplay = ValueNotifier(false);
    addTearDown(autoplay.dispose);
    DrilldownSection section(
      String label, {
      bool featured = false,
      bool more = false,
    }) => DrilldownSection(
      label: label,
      icon: Icons.tune,
      featured: featured,
      more: more,
      value: featured ? (_, show) => show('1080p') : null,
      contentBuilder: (_) => Text('$label list'),
    );
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SettingsDrilldown(
            title: 'Settings',
            entries: [
              section('Quality', featured: true),
              section('Fit'),
              DrilldownSection(
                label: 'Autoplay',
                icon: Icons.play_circle,
                toggle: autoplay,
                onToggle: (on) => autoplay.value = on,
              ),
              section('Shaders', more: true),
              section('Statistics', more: true),
            ],
            onClose: () {},
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('1080p')).dy,
      lessThan(tester.getTopLeft(find.text('Fit')).dy),
    );
    expect(find.text('Shaders, Statistics'), findsOneWidget);

    // A toggle row flips its switch in place.
    await tester.tap(find.text('Autoplay'));
    await tester.pump();
    expect(autoplay.value, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    // Back from a section of More settings goes there, then to the start.
    Future<void> tap(Finder what) async {
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    await tap(find.text('More settings'));
    await tap(find.text('Shaders'));
    expect(find.text('Shaders list'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    expect(find.text('Statistics'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    expect(find.text('Shaders, Statistics'), findsOneWidget);

    // A box opens its section.
    await tap(find.text('1080p'));
    expect(find.text('Quality list'), findsOneWidget);
  });

  testWidgets('settings home lays out in a popup that sizes to content', (
    tester,
  ) async {
    // The desktop menu (showMenu) wraps its content in an IntrinsicWidth.
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Center(
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 300, maxWidth: 360),
                child: SettingsDrilldown(
                  title: 'Settings',
                  entries: [
                    for (final label in ['Quality', 'Audio', 'Subtitles'])
                      DrilldownSection(
                        label: label,
                        icon: Icons.hd,
                        featured: true,
                        value: (_, show) => show('value'),
                        contentBuilder: (_) => const SizedBox(),
                      ),
                    DrilldownSection(
                      label: 'Fit',
                      icon: Icons.aspect_ratio,
                      contentBuilder: (_) => const SizedBox(),
                    ),
                  ],
                  onClose: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Subtitles'), findsOneWidget);
  });

  testWidgets("a computer's menu shows its rows neither grey nor flush", (
    tester,
  ) async {
    late BuildContext anchor;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Builder(
            builder: (context) {
              anchor = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    unawaited(
      showDesktopPlayerSettingsMenu(
        anchor,
        title: 'Settings',
        entries: [
          DrilldownSection(
            label: 'Fit',
            icon: Icons.aspect_ratio,
            contentBuilder: (_) => const SizedBox(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byIcon(Icons.aspect_ratio)).dx -
          tester.getTopLeft(find.byType(SettingsDrilldown)).dx,
      greaterThanOrEqualTo(16),
    );
    final words = tester.widget<RichText>(
      find.descendant(of: find.text('Fit'), matching: find.byType(RichText)),
    );
    expect(words.text.style!.color!.a, 1);
  });
}
