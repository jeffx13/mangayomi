import 'dart:ui';

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/modules/anime/widgets/settings/settings_drilldown.dart';
import 'package:mangayomi/modules/anime/widgets/settings/settings_rows.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool pickReturnsHome,
    int initialIndex = -1,
    required VoidCallback onClose,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: buildShioriTheme(
        brightness: Brightness.light,
        colors: FlexColor.schemesList[2].light,
        tintSurfaces: false,
        blendLevel: 10,
        density: ShioriDensity.phone,
      ),
      home: Scaffold(
        body: SettingsDrilldown(
          title: 'Settings',
          initialIndex: initialIndex,
          pickReturnsHome: pickReturnsHome,
          onClose: onClose,
          entries: [
            DrilldownSection(
              label: 'Speed',
              icon: Symbols.speed_rounded,
              contentBuilder: (context) => SettingsOptionRow(
                label: '2x',
                selected: false,
                onTap: SettingsDrilldownScope.of(context)!.done,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('a pick goes back to the list when asked to', (tester) async {
    var closed = false;
    await pump(tester, pickReturnsHome: true, onClose: () => closed = true);
    await tester.tap(find.text('Speed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2x'));
    await tester.pumpAndSettle();

    expect(closed, isFalse);
    expect(find.text('Speed'), findsOneWidget);
    expect(find.text('2x'), findsNothing);
  });

  testWidgets('a pick closes otherwise, and from a direct shortcut', (
    tester,
  ) async {
    var closed = 0;
    await pump(tester, pickReturnsHome: false, onClose: () => closed++);
    await tester.tap(find.text('Speed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2x'));
    expect(closed, 1);

    await pump(
      tester,
      pickReturnsHome: true,
      initialIndex: 0,
      onClose: () => closed++,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('2x'));
    expect(closed, 2);
  });

  testWidgets('option rows and steppers are named for a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildShioriTheme(
          brightness: Brightness.light,
          colors: FlexColor.schemesList[2].light,
          tintSurfaces: false,
          blendLevel: 10,
          density: ShioriDensity.phone,
        ),
        home: Scaffold(
          body: Column(
            children: [
              SettingsOptionRow(label: 'Auto', selected: true, onTap: () {}),
              SettingsOptionRow(label: '1080p', selected: false, onTap: () {}),
              SettingsStepperRow(
                label: 'Delay',
                value: '0',
                onDecrement: () {},
                onIncrement: () {},
              ),
            ],
          ),
        ),
      ),
    );

    final auto = tester.getSemantics(find.text('Auto')).getSemanticsData();
    final other = tester.getSemantics(find.text('1080p')).getSemanticsData();
    expect(auto.flagsCollection.isSelected, Tristate.isTrue);
    expect(other.flagsCollection.isSelected, Tristate.isFalse);
    expect(find.bySemanticsLabel('Decrease Delay'), findsOneWidget);
    expect(find.bySemanticsLabel('Increase Delay'), findsOneWidget);
    expect(
      tester.getSize(find.byType(InkWell).last).shortestSide,
      greaterThanOrEqualTo(44),
    );
    handle.dispose();
  });
}
