import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/book_extras.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:photo_view/photo_view.dart';

import '../../support/shots.dart';
import '../../support/pump_until.dart';

/// A one pixel PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAX+XDSwAAAABJRU5ErkJggg==',
);

final _theme = bookThemes[5];

/// An app with a button that opens the viewer on [data].
Future<void> _openViewer(
  WidgetTester tester,
  Uint8List data, {
  BookImagePlace? from,
}) async {
  await tester.pumpWidget(
    shotApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showBookImage(context, data, _theme, from: from),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => precacheImage(MemoryImage(data), tester.element(find.text('open'))),
  );
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  group('picture viewer', () {
    testWidgets('is on the page color; a tap closes it, a double tap zooms', (
      tester,
    ) async {
      await _openViewer(tester, _png);
      expect(
        tester.widget<PhotoView>(find.byType(PhotoView)).backgroundDecoration,
        BoxDecoration(color: _theme.bg),
      );
      await tester.tapAt(const Offset(400, 300));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(const Offset(400, 300));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PhotoView), findsOneWidget);
      await tester.tapAt(const Offset(400, 300));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PhotoView), findsNothing);
    });

    testWidgets('a pinch zooms it, from where the page left it', (
      tester,
    ) async {
      // One pixel drawn 300 wide, its center 50 to the right of the middle.
      await _openViewer(
        tester,
        _png,
        from: (center: const Offset(450, 300), scale: 300),
      );
      Rect picture() => tester.getRect(
        find.descendant(
          of: find.byType(PhotoView),
          matching: find.byType(RawImage),
        ),
      );
      // Never smaller than the whole screen shows it.
      expect(picture().height, closeTo(600, 1));
      final fingers = [
        await tester.startGesture(const Offset(350, 300), pointer: 7),
        await tester.startGesture(const Offset(450, 300), pointer: 8),
      ];
      for (var i = 0; i < 10; i++) {
        await fingers[0].moveBy(const Offset(-10, 0));
        await fingers[1].moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (final finger in fingers) {
        await finger.up();
      }
      await tester.pump(const Duration(seconds: 1));
      expect(picture().height, greaterThan(1200));
      expect(find.byType(PhotoView), findsOneWidget);
    });

    testWidgets('says so when the picture cannot be decoded', (tester) async {
      await tester.pumpWidget(
        shotApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showBookImage(
                context,
                Uint8List.fromList(utf8.encode('<svg></svg>')),
                _theme,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final failed = find.text("This image couldn't be loaded");
      await pumpUntil(
        tester,
        () => failed.evaluate().isNotEmpty,
        what: 'the picture to fail',
      );
      expect(failed, findsOneWidget);
      tester.takeException();
    });
  });

  testWidgets('the note sheet scrolls to Save with the keyboard up', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(852, 393);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      shotApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => editBookNote(
              context,
              text: 'A long quoted line. ' * 20,
              note: 'a note ' * 30,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(
      find.text('Save'),
      50,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.getRect(find.text('Save')).bottom, lessThan(393 - 200));
  });
}
