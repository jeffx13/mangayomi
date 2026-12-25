import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

import 'support/host.dart';

const _modes = [
  ShioriChoice('ltr', 'Left to right'),
  ShioriChoice('rtl', 'Right to left'),
  ShioriChoice('webtoon', 'Webtoon', subtitle: 'One long strip'),
];

void main() {
  group('ShioriValueRow', () {
    testWidgets('shows the current value without being opened', (tester) async {
      await tester.pumpWidget(
        host(
          ShioriValueRow<String>(
            title: 'Reading mode',
            value: 'rtl',
            options: _modes,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Reading mode'), findsOneWidget);
      expect(find.text('Right to left'), findsOneWidget);
    });

    for (final direction in TextDirection.values) {
      testWidgets('its value stands at the end, ${direction.name}', (
        tester,
      ) async {
        Future<(Rect, Rect)> places(String value) async {
          await tester.pumpWidget(
            host(
              Directionality(
                textDirection: direction,
                child: ShioriValueRow<String>(
                  title: 'Mode',
                  description: 'What a title opens in',
                  value: value,
                  options: [ShioriChoice(value, value)],
                  onChanged: (_) {},
                ),
              ),
            ),
          );
          return (
            tester.getRect(find.text('Mode')),
            tester.getRect(find.text(value)),
          );
        }

        final (name, short) = await places('RTL');
        final row = tester.getRect(find.byType(ListTile));
        expect(short.center.dy, moreOrLessEquals(row.center.dy, epsilon: 1));
        direction == TextDirection.ltr
            ? expect(short.left, greaterThan(name.right))
            : expect(short.right, lessThan(name.left));

        // Too long to stand beside the name: under it, whole.
        final (title, long) = await places('From the right to the left, ' * 3);
        expect(long.top, greaterThanOrEqualTo(title.bottom));
        expect(
          long.bottom,
          lessThan(tester.getRect(find.text('What a title opens in')).top),
        );
      });
    }

    testWidgets('at large text its value goes under a title that wraps', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(3)),
            child: Column(
              children: [
                for (final title in ['Mode', 'The mode all titles open in'])
                  ShioriValueRow<String>(
                    title: title,
                    value: 'RTL',
                    options: const [ShioriChoice('RTL', 'RTL')],
                    onChanged: (_) {},
                  ),
              ],
            ),
          ),
        ),
      );

      final beside = tester.getRect(find.text('RTL').first);
      expect(beside.center.dy, tester.getCenter(find.text('Mode')).dy);
      expect(
        tester.getTopLeft(find.text('RTL').last),
        tester.getBottomLeft(find.text('The mode all titles open in')) +
            const Offset(0, 2),
      );
    });

    testWidgets('picking an option sets it and closes the sheet', (
      tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        host(
          ShioriValueRow<String>(
            title: 'Reading mode',
            value: 'rtl',
            options: _modes,
            onChanged: (v) => picked = v,
          ),
        ),
      );

      await tester.tap(find.text('Reading mode'));
      await tester.pumpAndSettle();
      // The current option is checked; the others are not.
      expect(find.byIcon(Symbols.check_rounded), findsOneWidget);
      expect(find.text('One long strip'), findsOneWidget);

      await tester.tap(find.text('Webtoon'));
      await tester.pumpAndSettle();

      expect(picked, 'webtoon');
      expect(find.text('One long strip'), findsNothing);
    });

    testWidgets('dismissing the sheet changes nothing', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        host(
          ShioriValueRow<String>(
            title: 'Reading mode',
            value: 'rtl',
            options: _modes,
            onChanged: (_) => calls++,
          ),
        ),
      );

      await tester.tap(find.text('Reading mode'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(calls, 0);
    });

    testWidgets('picking the current option again is not a change', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        host(
          ShioriValueRow<String>(
            title: 'Reading mode',
            value: 'rtl',
            options: _modes,
            onChanged: (_) => calls++,
          ),
        ),
      );

      await tester.tap(find.text('Reading mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Right to left').last);
      await tester.pumpAndSettle();

      expect(calls, 0);
    });

    testWidgets('without onChanged it is disabled', (tester) async {
      await tester.pumpWidget(
        host(
          const ShioriValueRow<String>(
            title: 'Reading mode',
            value: 'rtl',
            options: _modes,
            onChanged: null,
          ),
        ),
      );

      await tester.tap(find.text('Reading mode'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  testWidgets('showShioriChoice narrows a long list by its search field', (
    tester,
  ) async {
    String? picked;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await showShioriChoice<String>(
              context,
              title: 'Font',
              searchHint: 'Search',
              noMatchesLabel: 'No matches',
              options: [
                for (final name in ['Inter', 'Lora', 'Noto Sans', 'Noto Serif'])
                  ShioriChoice(name, name),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'noto');
    await tester.pump();

    expect(find.text('Inter'), findsNothing);
    expect(find.text('Noto Serif'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No matches'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'noto');
    await tester.pump();
    await tester.tap(find.text('Noto Serif'));
    await tester.pumpAndSettle();

    expect(picked, 'Noto Serif');
  });

  testWidgets('a sheet ends clear of the home indicator', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(bottom: 100)
      ..viewPadding = const FakeViewPadding(bottom: 100);
    addTearDown(tester.view.reset);
    final edge =
        (tester.view.physicalSize.height - 100) / tester.view.devicePixelRatio;
    final options = [
      for (var i = 0; i < 40; i++) ShioriChoice('$i', 'option $i'),
    ];
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () =>
                    showShioriChoice(context, title: 'One', options: options),
                child: const Text('one'),
              ),
              TextButton(
                onPressed: () => showShioriMultiChoice(
                  context,
                  title: 'Many',
                  options: options,
                  confirmLabel: 'Done',
                ),
                child: const Text('many'),
              ),
              TextButton(
                onPressed: () => showShioriSheet<void>(
                  context,
                  builder: (_) => const SafeArea(
                    child: Column(
                      children: [SizedBox(height: 2000), Text('last')],
                    ),
                  ),
                ),
                child: const Text('any'),
              ),
            ],
          ),
        ),
      ),
    );

    Future<double> endOf(String button, Finder last) async {
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      await tester.drag(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -5000),
      );
      await tester.pumpAndSettle();
      final end = tester.getBottomLeft(last).dy;
      Navigator.of(tester.element(last)).pop();
      await tester.pumpAndSettle();
      return end;
    }

    expect(await endOf('one', find.text('option 39')), lessThanOrEqualTo(edge));
    expect(
      await endOf('many', find.byType(ShioriButton)),
      lessThanOrEqualTo(edge),
    );
    // Once: content with room of its own is not given it twice.
    expect(await endOf('any', find.text('last')), closeTo(edge, 0.01));
  });

  testWidgets('showShioriMultiChoice returns what is checked on confirm', (
    tester,
  ) async {
    Set<String>? result;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showShioriMultiChoice(
              context,
              title: 'Languages',
              options: const [
                ShioriChoice('en', 'English'),
                ShioriChoice('fr', 'French'),
                ShioriChoice('ja', 'Japanese'),
              ],
              selected: {'en'},
              confirmLabel: 'Done',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.tap(find.text('Japanese'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(result, {'ja'});
  });
}
