import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

import 'support/host.dart';

void main() {
  testWidgets('ShioriSwitchRow toggles from anywhere on the row', (
    tester,
  ) async {
    bool? value;
    await tester.pumpWidget(
      host(
        ShioriSwitchRow(
          title: 'Keep screen on',
          subtitle: 'While reading',
          value: false,
          onChanged: (v) => value = v,
        ),
      ),
    );

    await tester.tap(find.text('While reading'));

    expect(value, isTrue);
  });

  testWidgets('on TV the switch is larger and the row its one stop', (
    tester,
  ) async {
    bool? value;
    await tester.pumpWidget(
      host(
        Column(
          children: [
            ShioriSwitchRow(
              title: 'Keep screen on',
              value: false,
              onChanged: (v) => value = v,
            ),
            TextButton(onPressed: () {}, child: const Text('Next')),
          ],
        ),
        density: ShioriDensity.tv,
      ),
    );

    final scale = tester.widget<Transform>(
      find
          .ancestor(of: find.byType(Switch), matching: find.byType(Transform))
          .first,
    );
    expect(
      scale.transform.getMaxScaleOnAxis(),
      closeTo(ShioriDensity.tv.typeScale, 0.001),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(value, isTrue);

    // One focus stop: the next Tab goes past the switch to the button.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(focused.findAncestorWidgetOfExactType<TextButton>(), isNotNull);
  });

  group('showShioriPrompt', () {
    /// Opens the prompt; the returned function reads what it resolved to.
    Future<String? Function()> open(
      WidgetTester tester, {
      String initial = '',
      String? Function(String)? validator,
    }) async {
      String? result;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showShioriPrompt(
                context,
                title: 'Rename',
                confirmLabel: 'Save',
                initialValue: initial,
                validator: validator,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return () => result;
    }

    ShioriButton save(WidgetTester tester) =>
        tester.widget<ShioriButton>(find.widgetWithText(ShioriButton, 'Save'));

    testWidgets('cannot save an empty name', (tester) async {
      await open(tester);

      expect(save(tester).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'Shelf');
      await tester.pump();

      expect(save(tester).onPressed, isNotNull);
    });

    testWidgets('shows the validator error and keeps the dialog', (
      tester,
    ) async {
      await open(
        tester,
        validator: (t) => t == 'Default' ? 'Already exists' : null,
      );
      await tester.enterText(find.byType(TextField), 'Default');
      await tester.pump();

      expect(find.text('Already exists'), findsOneWidget);
      expect(save(tester).onPressed, isNull);
    });

    testWidgets('Enter confirms with the text', (tester) async {
      final result = await open(tester, initial: 'Old');
      await tester.enterText(find.byType(TextField), 'New');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(result(), 'New');
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets(
      'keeps its buttons in reach in landscape with the keyboard up',
      (tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1;
        tester.view.viewInsets = const FakeViewPadding(bottom: 150);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(host(const SizedBox()));
        final context = tester.element(find.byType(Scaffold));
        unawaited(
          showShioriPrompt(context, title: 'Rename', confirmLabel: 'Save'),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final save = tester.getRect(find.widgetWithText(ShioriButton, 'Save'));
        expect(save.bottom, lessThanOrEqualTo(390 - 150));
      },
    );

    testWidgets('Cancel resolves to null', (tester) async {
      final result = await open(tester, initial: 'Old');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result(), isNull);
      expect(find.byType(TextField), findsNothing);
    });
  });

  group('ShioriMenuButton', () {
    testWidgets('runs the item picked and closes', (tester) async {
      var refreshed = 0;
      await tester.pumpWidget(
        host(
          Align(
            alignment: Alignment.topRight,
            child: ShioriMenuButton(
              tooltip: 'More',
              items: [
                ShioriMenuItem(
                  label: 'Refresh',
                  icon: Symbols.refresh_rounded,
                  onSelected: () => refreshed++,
                ),
                null,
                ShioriMenuItem(
                  label: 'Delete',
                  destructive: true,
                  onSelected: () {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      expect(find.byType(Divider), findsOneWidget);
      // Off the screen's edge, though its button is at it.
      expect(
        tester.getRect(find.byType(MenuItemButton).first).right,
        800 - ShioriSpace.s8,
      );

      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();

      expect(refreshed, 1);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('drops dividers that separate nothing', (tester) async {
      await tester.pumpWidget(
        host(
          ShioriMenuButton(
            tooltip: 'More',
            items: [
              null,
              ShioriMenuItem(label: 'Share', onSelected: () {}),
              null,
              null,
              ShioriMenuItem(label: 'Migrate', onSelected: () {}),
              null,
            ],
          ),
        ),
      );

      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();

      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('lines labels up when only some entries have icons', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          ShioriMenuButton(
            tooltip: 'More',
            items: [
              ShioriMenuItem(
                label: 'Refresh',
                icon: Symbols.refresh_rounded,
                onSelected: () {},
              ),
              ShioriMenuItem(label: 'Downloaded only', onSelected: () {}),
            ],
          ),
        ),
      );

      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Downloaded only')).dx,
        tester.getTopLeft(find.text('Refresh')).dx,
      );
    });

    testWidgets('marks the checked item', (tester) async {
      await tester.pumpWidget(
        host(
          ShioriMenuButton(
            tooltip: 'Sort',
            items: [
              ShioriMenuItem(label: 'A–Z', checked: true, onSelected: () {}),
              ShioriMenuItem(
                label: 'Newest',
                checked: false,
                onSelected: () {},
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byTooltip('Sort'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Symbols.check_rounded), findsOneWidget);
    });

    testWidgets('opens and picks from the keyboard', (tester) async {
      var picked = 0;
      await tester.pumpWidget(
        host(
          ShioriMenuButton(
            tooltip: 'More',
            items: [
              ShioriMenuItem(label: 'Refresh', onSelected: () => picked++),
            ],
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Refresh'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(picked, 1);
    });
  });

  testWidgets('ShioriSettingsGroup labels its rows as a header', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const ShioriSettingsGroup(
          title: 'Downloads',
          footer: 'Only over Wi-Fi.',
          children: [ShioriSettingRow(title: 'Location')],
        ),
      ),
    );

    expect(find.text('DOWNLOADS'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('DOWNLOADS'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.header ?? false),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Only over Wi-Fi.'), findsOneWidget);
  });

  testWidgets('rows are taller on TV', (tester) async {
    await tester.pumpWidget(
      host(
        const ShioriSettingRow(title: 'Location'),
        density: ShioriDensity.tv,
      ),
    );

    expect(
      tester.getSize(find.byType(ListTile)).height,
      greaterThanOrEqualTo(ShioriDensity.tv.rowHeight),
    );
  });

  testWidgets('row icons grow with the text on TV', (tester) async {
    await tester.pumpWidget(
      host(
        const ShioriSettingRow(title: 'Location', icon: Symbols.folder_rounded),
        density: ShioriDensity.tv,
      ),
    );

    expect(
      tester.getSize(find.byIcon(Symbols.folder_rounded)).width,
      closeTo(24 * ShioriDensity.tv.typeScale, 0.01),
    );
  });

  testWidgets('ShioriLoading says what it waits for', (tester) async {
    await tester.pumpWidget(host(const ShioriLoading(label: 'Restoring…')));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Restoring…'), findsOneWidget);
  });
}
