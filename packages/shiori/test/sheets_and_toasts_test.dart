import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

import 'support/host.dart';

void main() {
  group('ShioriToastCard', () {
    testWidgets('is as tall as its content when given the whole screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        pageHost(
          Align(
            alignment: Alignment.topCenter,
            child: ShioriToastCard(
              message: 'Source is not installed',
              tone: ShioriToastTone.warning,
              actions: [ShioriToastAction('Migrate', () {})],
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(ShioriToastCard)).height,
        lessThan(200),
      );
    });

    testWidgets('shows the message and runs its actions', (tester) async {
      var undone = false;
      await tester.pumpWidget(
        pageHost(
          ShioriToastCard(
            message: 'Chapter marked as read',
            tone: ShioriToastTone.success,
            actions: [ShioriToastAction('Undo', () => undone = true)],
          ),
        ),
      );

      expect(find.text('Chapter marked as read'), findsOneWidget);
      expect(find.byIcon(Symbols.check_circle_rounded), findsOneWidget);
      await tester.tap(find.text('Undo'));
      expect(undone, isTrue);
    });

    testWidgets('actions are full targets, and a semantic label stays '
        'actionable', (tester) async {
      final handle = tester.ensureSemantics();
      var resolved = false;
      await tester.pumpWidget(
        pageHost(
          ShioriToastCard(
            message: 'Verification required',
            tone: ShioriToastTone.warning,
            actions: [
              ShioriToastAction(
                'Resolve',
                () => resolved = true,
                semanticLabel: 'Resolve the verification',
              ),
            ],
          ),
        ),
      );

      final button = find.widgetWithText(TextButton, 'Resolve');
      // An action is a word, so not in the tone's color.
      expect(
        tester.widget<TextButton>(button).style!.foregroundColor!.resolve({}),
        testTheme().extension<ShioriTokens>()!.color.fg,
      );
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(ShioriDensity.phone.minTarget),
      );
      final node = find.semantics.byLabel('Resolve the verification');
      expect(node, findsOne);
      tester.semantics.tap(node);
      expect(resolved, isTrue);
      handle.dispose();
    });

    // Beside a long message, an action would squeeze it down to a couple of
    // characters per line on a phone.
    for (final width in <double>[320, 390, 430]) {
      testWidgets('keeps the message readable at ${width.toInt()} px', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 568);
        addTearDown(tester.view.reset);
        const message = 'Cloudflare verification required (HTTP 403)';
        await tester.pumpWidget(
          pageHost(
            Align(
              alignment: Alignment.bottomCenter,
              child: ShioriToastCard(
                message: message,
                maxLines: 2,
                tone: ShioriToastTone.warning,
                actions: [ShioriToastAction('Resolve challenge', () {})],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.text(message)).width, greaterThan(150));
        expect(
          tester.getTopLeft(find.text('Resolve challenge')).dy,
          greaterThan(tester.getBottomLeft(find.text(message)).dy),
        );
      });
    }

    testWidgets('fits six lines of guidance on a narrow screen', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      const guidance = 'Cloudflare check. Add bypass URL: Settings > General.';
      await tester.pumpWidget(
        pageHost(
          const Align(
            alignment: Alignment.bottomCenter,
            child: ShioriToastCard(message: guidance),
          ),
        ),
      );

      expect(
        tester
            .renderObject<RenderParagraph>(find.text(guidance))
            .didExceedMaxLines,
        isFalse,
      );
    });

    testWidgets('can go without an icon', (tester) async {
      await tester.pumpWidget(
        pageHost(const ShioriToastCard(message: 'Saved', showIcon: false)),
      );

      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('lines an action up with a message it stands under', (
      tester,
    ) async {
      final message = 'Deleted ' * 12;
      for (final showIcon in [true, false]) {
        await tester.pumpWidget(
          pageHost(
            ShioriToastCard(
              message: message,
              showIcon: showIcon,
              actions: [ShioriToastAction('Undo', () {})],
            ),
          ),
        );

        expect(
          tester.getTopLeft(find.text('Undo')).dx,
          tester.getTopLeft(find.text(message)).dx,
        );
      }
    });

    testWidgets('has an action beside a short message, on one line', (
      tester,
    ) async {
      await tester.pumpWidget(
        pageHost(
          SizedBox(
            width: 361,
            child: ShioriToastCard(
              message: 'Removed',
              actions: [ShioriToastAction('Undo', () {})],
            ),
          ),
        ),
      );

      final card = tester.getRect(find.byType(ShioriToastCard));
      final message = tester.getRect(find.text('Removed'));
      final undo = tester.getRect(find.text('Undo'));
      expect(undo.center.dy, moreOrLessEquals(message.center.dy, epsilon: 1));
      expect(card.right - undo.right, ShioriSpace.s16);
      expect(card.height, ShioriDensity.phone.minTarget);
    });

    testWidgets('is announced when it appears', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pageHost(const ShioriToastCard(message: 'Download finished')),
      );

      expect(
        tester.getSemantics(find.text('Download finished')),
        matchesSemantics(isLiveRegion: true, label: 'Download finished'),
      );
      handle.dispose();
    });
  });

  testWidgets('ShioriProgressToast follows what runs, and stops it', (
    tester,
  ) async {
    var stopped = false;
    Future<void> at(int done) => tester.pumpWidget(
      pageHost(
        Align(
          child: ShioriProgressToast(
            title: 'Updating the library',
            message: '$done of 230',
            value: done / 230,
            stop: ShioriToastAction('Stop', () => stopped = true),
          ),
        ),
      ),
    );
    await at(12);
    final card = tester.getSize(find.byType(ShioriProgressToast));
    await at(230);
    expect(find.text('230 of 230'), findsOneWidget);
    expect(tester.getSize(find.byType(ShioriProgressToast)), card);
    await tester.tap(find.text('Stop'));
    expect(stopped, isTrue);
  });

  // It came up empty in a debug build.
  testWidgets('a dialog can hold a list', (tester) async {
    await tester.pumpWidget(
      pageHost(
        ShioriDialog(
          title: 'Missing sources',
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Choose one for each'),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [for (var i = 0; i < 60; i++) Text('Source $i')],
                  ),
                ),
              ],
            ),
          ),
          actions: [ShioriButton(label: 'OK', onPressed: () {})],
        ),
      ),
    );
    expect(find.text('Choose one for each').hitTestable(), findsOneWidget);
    expect(find.text('Source 0').hitTestable(), findsOneWidget);
    expect(find.text('OK').hitTestable(), findsOneWidget);
  });

  group('showShioriConfirm', () {
    Future<bool?> open(WidgetTester tester, {String tap = 'Delete'}) async {
      bool? result;
      await tester.pumpWidget(
        pageHost(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showShioriConfirm(
                context,
                title: 'Delete downloads?',
                message: '12 chapters will be removed from this device.',
                confirmLabel: 'Delete',
                destructive: true,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete downloads?'), findsOneWidget);
      await tester.tap(find.text(tap));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('confirming resolves to true', (tester) async {
      expect(await open(tester), isTrue);
    });

    testWidgets("cancel is the platform's own label and resolves to false", (
      tester,
    ) async {
      expect(await open(tester, tap: 'Cancel'), isFalse);
    });

    testWidgets('dialogs take the sheet radius', (tester) async {
      await tester.pumpWidget(
        pageHost(const ShioriDialog(title: 'Rename category')),
      );
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));

      expect(
        (dialog.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(ShioriShape.sheet),
      );
    });
  });

  testWidgets('showShioriSheet opens with its title', (tester) async {
    await tester.pumpWidget(
      pageHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showShioriSheet<void>(
              context,
              title: 'Filter',
              builder: (_) => const Text('Unread only'),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('Unread only'), findsOneWidget);
  });

  group('showShioriSheet', () {
    Future<void> open(WidgetTester tester, Widget content) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 600);
      addTearDown(tester.view.reset);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpWidget(
        MaterialApp(
          theme: testTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showShioriSheet<void>(context, builder: (_) => content),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('lifts its content above the keyboard', (tester) async {
      await open(
        tester,
        const Column(
          children: [
            SizedBox(height: 100),
            TextField(key: Key('field')),
          ],
        ),
      );

      expect(
        tester.getBottomLeft(find.byKey(const Key('field'))).dy,
        lessThanOrEqualTo(300),
      );
    });

    testWidgets('scrolls content taller than the sheet', (tester) async {
      await open(tester, const SizedBox(height: 2000, child: Text('tall')));

      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}
