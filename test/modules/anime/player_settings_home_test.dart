import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/anime/widgets/unified_settings_sheet.dart';

void main() {
  testWidgets('settings home can run a portrait-only action', (tester) async {
    var actionCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsDrilldown(
            title: 'Settings',
            entries: [
              DrilldownSection(
                label: 'Share',
                icon: Icons.share_outlined,
                onTap: (_) => actionCalled = true,
              ),
            ],
            onClose: () {},
            initialIndex: 0,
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

  testWidgets('settings home leads with tiles, then grouped rows', (
    tester,
  ) async {
    final autoplay = ValueNotifier(false);
    addTearDown(autoplay.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsDrilldown(
            title: 'Settings',
            entries: [
              DrilldownSection(
                label: 'Quality',
                icon: Icons.hd,
                featured: true,
                valueBuilder: (_) => const Text('1080p'),
                contentBuilder: (_) => const Text('quality list'),
              ),
              DrilldownSection(
                label: 'Fit',
                icon: Icons.aspect_ratio,
                group: 'Playback',
                contentBuilder: (_) => const Text('fit list'),
              ),
              DrilldownSection(
                label: 'Autoplay',
                icon: Icons.play_circle,
                group: 'Playback',
                toggle: autoplay,
                onToggle: (on) => autoplay.value = on,
              ),
            ],
            onClose: () {},
          ),
        ),
      ),
    );

    // The featured entry is a tile above the group's label.
    expect(find.text('1080p'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Quality')).dy,
      lessThan(tester.getTopLeft(find.text('PLAYBACK')).dy),
    );

    // A toggle row flips its switch in place.
    await tester.tap(find.text('Autoplay'));
    await tester.pump();
    expect(autoplay.value, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    // A tile opens its section.
    await tester.tap(find.text('1080p'));
    await tester.pumpAndSettle();
    expect(find.text('quality list'), findsOneWidget);
  });

  testWidgets('settings home lays out in a popup that sizes to content', (
    tester,
  ) async {
    // The desktop menu (showMenu) wraps its content in an IntrinsicWidth.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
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
                        valueBuilder: (_) => const Text('value'),
                        contentBuilder: (_) => const SizedBox(),
                      ),
                    DrilldownSection(
                      label: 'Fit',
                      icon: Icons.aspect_ratio,
                      group: 'Playback',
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
}
