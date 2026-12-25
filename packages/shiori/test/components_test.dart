import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

import 'support/host.dart';

void main() {
  group('ShioriBadge', () {
    testWidgets('draws nothing for zero', (tester) async {
      await tester.pumpWidget(pageHost(const ShioriBadge(0)));

      expect(find.byType(Text), findsNothing);
    });

    testWidgets('caps large counts', (tester) async {
      await tester.pumpWidget(pageHost(const ShioriBadge(1200)));

      expect(find.text('999+'), findsOneWidget);
    });

    testWidgets('sits on the accent', (tester) async {
      await tester.pumpWidget(pageHost(const ShioriBadge(3)));
      final box = tester.widget<DecoratedBox>(
        find.ancestor(of: find.text('3'), matching: find.byType(DecoratedBox)),
      );

      expect(
        (box.decoration as BoxDecoration).color,
        testTheme().colorScheme.primary,
      );
    });
  });

  testWidgets('a long search ends in an ellipsis until it is typed in', (
    tester,
  ) async {
    final text = TextEditingController(text: 'A long search ' * 8);
    addTearDown(text.dispose);
    await tester.pumpWidget(
      pageHost(ShioriSearchField(hint: 'Search', controller: text)),
    );
    final field = tester.getRect(find.byType(EditableText));
    final resting = find.byWidgetPredicate(
      (w) =>
          w is RichText &&
          w.overflow == TextOverflow.ellipsis &&
          w.text.toPlainText() == text.text,
    );
    // Where the field has its own text, which takes its place once tapped.
    expect(tester.getRect(resting), rectMoreOrLessEquals(field, epsilon: 1));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(resting, findsNothing);
  });

  testWidgets('only glass that blurs something now is counted', (tester) async {
    Future<int> blurring({double opacity = 1, bool clear = true}) async {
      await tester.pumpWidget(
        pageHost(
          ShioriGlassScope(
            clear: clear,
            child: ShioriGlass(opacity: opacity, child: const Text('Bar')),
          ),
        ),
      );
      return ShioriGlass.blurring;
    }

    expect(await blurring(), 1);
    expect(await blurring(opacity: 0), 0);
    expect(await blurring(clear: false), 0);
    expect(await blurring(), 1);

    final page = MaterialPageRoute<void>(builder: (_) => const Scaffold());
    Navigator.of(tester.element(find.text('Bar'))).push(page).ignore();
    await tester.pumpAndSettle();
    expect(ShioriGlass.blurring, 0);
    page.navigator!.pop();
    await tester.pumpAndSettle();
    expect(ShioriGlass.blurring, 1);
    await tester.pumpWidget(const SizedBox());
    expect(ShioriGlass.blurring, 0);
  });

  testWidgets('ShioriStatusChip shows its label', (tester) async {
    await tester.pumpWidget(
      pageHost(
        const ShioriStatusChip(
          kind: ShioriStatusKind.offline,
          label: 'Offline',
          icon: Symbols.cloud_off_rounded,
        ),
      ),
    );

    expect(find.text('Offline'), findsOneWidget);
    expect(find.byIcon(Symbols.cloud_off_rounded), findsOneWidget);
  });

  group('ShioriButton', () {
    testWidgets('a primary button is filled with the accent', (tester) async {
      await tester.pumpWidget(
        pageHost(ShioriButton(label: 'Resume', onPressed: () {})),
      );
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );

      expect(material.color, testTheme().colorScheme.primary);
    });

    testWidgets('is never smaller than the density allows', (tester) async {
      await tester.pumpWidget(
        pageHost(
          ShioriButton.quiet(label: 'Cancel', onPressed: () {}),
          density: ShioriDensity.tv,
        ),
      );

      expect(
        tester.getSize(find.byType(TextButton)).height,
        greaterThanOrEqualTo(ShioriDensity.tv.minTarget),
      );
    });

    testWidgets('without a callback it is disabled', (tester) async {
      await tester.pumpWidget(
        pageHost(const ShioriButton(label: 'Resume', onPressed: null)),
      );

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse,
      );
    });

    testWidgets('a destructive primary uses the error colour', (tester) async {
      await tester.pumpWidget(
        pageHost(
          ShioriButton(label: 'Delete', destructive: true, onPressed: () {}),
        ),
      );
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );

      expect(material.color, testTheme().colorScheme.error);
    });
  });

  group('ShioriSectionHeader', () {
    testWidgets('is announced as a heading, with its count', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pageHost(const ShioriSectionHeader(title: 'Chapters', count: 127)),
      );

      expect(find.textContaining('Chapters · 127'), findsOneWidget);
      expect(
        tester.getSemantics(find.textContaining('Chapters · 127')),
        isSemantics(isHeader: true, label: 'Chapters · 127'),
      );
      handle.dispose();
    });

    testWidgets('an overline is written in capitals', (tester) async {
      await tester.pumpWidget(
        pageHost(
          const ShioriSectionHeader(title: 'Continue reading', overline: true),
        ),
      );

      expect(find.text('CONTINUE READING'), findsOneWidget);
    });

    testWidgets('letters stand apart, but not where they join', (tester) async {
      double? spacing(String text) =>
          tester.widget<Text>(find.text(text)).style?.letterSpacing;
      await tester.pumpWidget(
        pageHost(
          const Column(
            children: [ShioriGroupLabel('Modes'), ShioriGroupLabel('मोड')],
          ),
        ),
      );

      expect(spacing('MODES'), greaterThan(0));
      expect(spacing('मोड'), 0);
    });

    testWidgets('runs its action', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        pageHost(
          ShioriSectionHeader(
            title: 'Updates',
            actionLabel: 'Show all',
            onAction: () => tapped = true,
          ),
        ),
      );
      await tester.tap(find.text('Show all'));

      expect(tapped, isTrue);
    });
  });

  testWidgets('ShioriEmptyState offers the next step', (tester) async {
    var browsed = false;
    await tester.pumpWidget(
      pageHost(
        ShioriEmptyState(
          mood: ShioriMood.smiling,
          title: 'Your library is empty',
          message: 'Add series from a source to see them here.',
          actionLabel: 'Browse sources',
          onAction: () => browsed = true,
        ),
      ),
    );

    expect(find.text('Your library is empty'), findsOneWidget);
    expect(
      find.text('Add series from a source to see them here.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Browse sources'));
    expect(browsed, isTrue);
  });

  group('ShioriSkeleton', () {
    testWidgets('breathes while animations are allowed', (tester) async {
      await tester.pumpWidget(pageHost(const ShioriSkeleton.line(width: 80)));

      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('holds still for reduced motion', (tester) async {
      await tester.pumpWidget(
        pageHost(const ShioriSkeleton.line(width: 80), disableAnimations: true),
      );

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('holds still under "Reduce Motion"', (tester) async {
      await tester.pumpWidget(
        pageHost(const ShioriSkeleton.line(width: 80), reduceMotion: true),
      );

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a cover placeholder is 2:3', (tester) async {
      await tester.pumpWidget(
        pageHost(const SizedBox(width: 120, child: ShioriSkeleton.cover())),
      );
      final size = tester.getSize(find.byType(ShioriSkeleton));

      expect(size.width / size.height, closeTo(coverAspect, 0.001));
    });
  });

  group('ShioriListRow', () {
    testWidgets('shows title and subtitle, and is at least a row tall', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        pageHost(
          ShioriListRow(
            title: 'Vagabond',
            subtitle: 'Chapter 327',
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.text('Vagabond'), findsOneWidget);
      expect(find.text('Chapter 327'), findsOneWidget);
      expect(
        tester.getSize(find.byType(ShioriListRow)).height,
        greaterThanOrEqualTo(ShioriDensity.phone.rowHeight),
      );
      await tester.tap(find.text('Vagabond'));
      expect(taps, 1);
    });

    testWidgets('a dimmed row mutes its title, not its subtitle further', (
      tester,
    ) async {
      await tester.pumpWidget(
        pageHost(
          const ShioriListRow(
            title: 'Read',
            subtitle: 'Chapter 3',
            dimmed: true,
          ),
        ),
      );
      final colors = testTheme().extension<ShioriTokens>()!.color;
      expect(
        tester.widget<Text>(find.text('Read')).style!.color,
        colors.fgMuted,
      );
      expect(
        tester.widget<Text>(find.text('Chapter 3')).style!.color,
        colors.fgMuted,
      );
    });

    testWidgets('a thumbnail holds 2:3 and has its own target', (tester) async {
      var opened = false;
      await tester.pumpWidget(
        pageHost(
          Center(
            child: ShioriThumbnail(
              height: 60,
              onTap: () => opened = true,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ShioriThumbnail)), const Size(40, 60));
      await tester.tap(find.byType(ShioriThumbnail));
      expect(opened, isTrue);
    });
  });

  group('ShioriProgressBar', () {
    testWidgets('is the accent on ink3, its value clamped', (tester) async {
      await tester.pumpWidget(
        pageHost(const ShioriProgressBar(value: 1.4, height: 4)),
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      final tokens = testTheme().extension<ShioriTokens>()!;
      expect(bar.value, 1.0);
      expect(bar.minHeight, 4);
      expect(bar.color, tokens.color.accent);
      expect(bar.backgroundColor, tokens.color.ink3);
    });

    testWidgets('runs on its own without a value', (tester) async {
      await tester.pumpWidget(pageHost(const ShioriProgressBar()));
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, isNull);
    });
  });

  testWidgets('ShioriListRow reacts to a secondary tap alone', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      pageHost(ShioriListRow(title: 'Row', onSecondaryTap: () => taps++)),
    );
    await tester.tap(find.text('Row'), buttons: kSecondaryButton);
    expect(taps, 1);
  });

  group('a busy section header action', () {
    Widget header({required bool busy}) => MaterialApp(
      theme: testTheme(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: ShioriSectionHeader(
            overline: true,
            title: 'Pending',
            actionLabel: 'Update all',
            actionBusy: busy,
            onAction: () {},
          ),
        ),
      ),
    );

    testWidgets('the spinner ends where the label ended, at the same height', (
      tester,
    ) async {
      await tester.pumpWidget(header(busy: false));
      final labelEnd = tester.getTopRight(find.text('Update all')).dx;
      final height = tester.getSize(find.byType(ShioriSectionHeader)).height;

      await tester.pumpWidget(header(busy: true));
      expect(find.text('Update all'), findsNothing);
      final spinner = find.byType(CircularProgressIndicator);
      expect(tester.getTopRight(spinner).dx, labelEnd);
      expect(tester.getSize(find.byType(ShioriSectionHeader)).height, height);
    });

    testWidgets('it cannot be started twice', (tester) async {
      await tester.pumpWidget(header(busy: true));
      expect(
        tester.widget<TextButton>(find.byType(TextButton)).onPressed,
        isNull,
      );
    });

    testWidgets('the busy button still has its name', (tester) async {
      await tester.pumpWidget(header(busy: true));
      expect(find.bySemanticsLabel('Update all'), findsOneWidget);
    });
  });
}
