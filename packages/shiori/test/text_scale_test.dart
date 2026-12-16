import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

/// The text-bearing components at twice the text size on the narrowest phone
/// in use, at phone and TV density. An overflow here is text a low-vision
/// reader cannot see.
void main() {
  ThemeData themeFor(ShioriDensity density) => buildShioriTheme(
    brightness: Brightness.dark,
    colors: FlexColor.schemesList[2].dark,
    tintSurfaces: false,
    blendLevel: 10,
    density: density,
  );

  const longTitle =
      'The Apothecary Diaries: Maomao and the Mysteries of the Inner Court';

  final cases = <String, Widget>{
    'ShioriListRow': ShioriListRow(
      leading: const ShioriThumbnail(child: SizedBox.expand()),
      title: longTitle,
      subtitle: 'Chapter 127 · Yesterday 18:40',
      trailing: IconButton(
        tooltip: 'Download',
        onPressed: () {},
        icon: const Icon(Symbols.download_rounded),
      ),
      onTap: () {},
    ),
    'ShioriButton': ShioriButton(
      label: 'Resume chapter 127',
      icon: Symbols.play_arrow_rounded,
      expand: true,
      onPressed: () {},
    ),
    'ShioriSectionHeader': ShioriSectionHeader(
      title: 'Continue reading',
      count: 128,
      actionLabel: 'See all',
      onAction: () {},
    ),
    'ShioriEmptyState': ShioriEmptyState(
      icon: Symbols.collections_bookmark_rounded,
      title: 'Your library is empty',
      message: 'Add a series from Browse and it will appear here.',
      actionLabel: 'Browse',
      onAction: () {},
    ),
    'ShioriToastCard': ShioriToastCard(
      message: 'Backup created: 1,284 entries and 52,113 chapters.',
      tone: ShioriToastTone.success,
      actions: [ShioriToastAction('Share', () {})],
    ),
    'ShioriProgressToast': ShioriProgressToast(
      message: 'Updating 1,284 / 52,113 · 12 failed',
      value: 0.4,
      stop: ShioriToastAction('Cancel', () {}),
    ),
    'ShioriStatusChip': const Wrap(
      children: [
        ShioriStatusChip(
          kind: ShioriStatusKind.completed,
          label: 'Completed',
          icon: Symbols.done_all_rounded,
        ),
      ],
    ),
    'ShioriStatusChip, long label': const ShioriStatusChip(
      kind: ShioriStatusKind.completed,
      label: 'Abgeschlossen und vollstaendig heruntergeladen',
      icon: Symbols.done_all_rounded,
    ),
    'ShioriSettingRow': ShioriSettingRow(
      title: longTitle,
      subtitle: 'Applies to every series in the library',
      icon: Symbols.tune_rounded,
      onTap: () {},
    ),
    'ShioriSwitchRow': ShioriSwitchRow(
      title: longTitle,
      subtitle: 'Applies to every series in the library',
      icon: Symbols.tune_rounded,
      value: true,
      onChanged: (_) {},
    ),
    'ShioriValueRow': ShioriValueRow<int>(
      title: longTitle,
      value: 1,
      options: const [
        ShioriChoice(1, 'Continuous vertical with gaps'),
        ShioriChoice(2, 'Paged'),
      ],
      onChanged: (_) {},
    ),
    'ShioriSliderRow': ShioriSliderRow(
      title: longTitle,
      value: 3,
      min: 0,
      max: 10,
      divisions: 10,
      valueLabel: (v) => '${v.round()} px',
      defaultValue: 5,
      onChanged: (_) {},
      onReset: () {},
    ),
    'ShioriOverlayLabel': const ShioriOverlayLabel('127 / 240'),
    'ShioriSegmentedControl': ShioriSegmentedControl<int>(
      segments: const [
        ShioriSegment(value: 0, label: 'Manga'),
        ShioriSegment(value: 1, label: 'Anime'),
        ShioriSegment(value: 2, label: 'Novel'),
      ],
      selected: 0,
      onSelected: (_) {},
    ),
  };

  for (final density in [ShioriDensity.phone, ShioriDensity.tv]) {
    for (final MapEntry(key: name, value: widget) in cases.entries) {
      testWidgets('$name fits at 200% text, 320 px wide, ${density.name}', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: themeFor(density),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(2),
              ),
              child: Scaffold(body: SingleChildScrollView(child: widget)),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(tester.takeException(), isNull);
      });
    }
  }
}
