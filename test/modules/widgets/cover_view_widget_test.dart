import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/modules/widgets/entry_badge_chip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';

final _pixel = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGMAAQAABQABDQot'
    'tAAAAABJRU5ErkJggg==',
  ),
);

void main() {
  Future<void> pump(WidgetTester tester, Widget cover) => tester.pumpWidget(
    testApp(
      Scaffold(
        body: Center(child: SizedBox(width: 120, height: 200, child: cover)),
      ),
    ),
  );

  testWidgets('the title under a cover opens and selects like the cover', (
    tester,
  ) async {
    final did = <String>[];
    await pump(
      tester,
      CoverViewWidget(
        image: _pixel,
        isComfortableGrid: true,
        bottomTextWidget: const Text('Series'),
        onTap: () => did.add('open'),
        onLongPress: () => did.add('select'),
        children: const [],
      ),
    );
    await tester.tap(find.byType(InkWell).first);
    await tester.tap(find.text('Series'));
    await tester.longPress(find.text('Series'));
    expect(did, ['open', 'open', 'select']);
  });

  testWidgets('a selected cover is dimmed under its name and checked over it, '
      'another is not', (tester) async {
    for (final selected in [true, false]) {
      await pump(
        tester,
        CoverViewWidget(
          image: _pixel,
          isLongPressed: selected,
          onTap: () {},
          children: const [Text('Frieren')],
        ),
      );
      final check = find.byIcon(Symbols.check_circle_rounded);
      expect(check, selected ? findsOneWidget : findsNothing);
      if (!selected) continue;
      final onCover = tester
          .widget<Stack>(
            find
                .ancestor(
                  of: find.text('Frieren'),
                  matching: find.byType(Stack),
                )
                .first,
          )
          .children;
      expect(onCover.map((w) => w.runtimeType), [Positioned, Text, Positioned]);
    }
  });

  testWidgets('progress is as wide as what was read', (tester) async {
    await pump(
      tester,
      CoverViewWidget(
        image: _pixel,
        progress: 0.25,
        onTap: () {},
        children: const [],
      ),
    );
    final bar = tester.widget<FractionallySizedBox>(
      find.byType(FractionallySizedBox),
    );
    expect(bar.widthFactor, 0.25);
  });

  testWidgets('a cover without a title inside is named for a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      CoverViewWidget(
        image: _pixel,
        label: 'Frieren',
        isComfortableGrid: true,
        bottomTextWidget: const BottomTextWidget(
          text: 'Frieren',
          isComfortableGrid: true,
        ),
        onTap: () {},
        children: const [
          EntryBadgeChip(label: '12', semanticLabel: '12 unread'),
        ],
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Frieren')), findsOneWidget);
    expect(find.bySemanticsLabel('Frieren\n12 unread'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a tile of a row is one button, its words open it, and it shows '
      'a glyph without a picture', (tester) async {
    final handle = tester.ensureSemantics();
    var opened = 0;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Row(
            children: [
              CoverTile(
                width: 120,
                image: null,
                title: 'Frieren',
                subtitle: '3 left',
                onTap: () => opened++,
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byIcon(Symbols.image_rounded)),
      isNot(Size.zero),
    );
    expect(tester.getSize(find.byType(AspectRatio)), const Size(120, 180));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Frieren')),
      isSemantics(label: 'Frieren', isButton: true, hasTapAction: true),
    );
    await tester.tap(find.byType(AspectRatio));
    await tester.tap(find.text('Frieren'));
    await tester.tap(find.text('3 left'));
    expect(opened, 3);
    handle.dispose();
  });

  // The end cards of the player and the reader measure what is in them.
  testWidgets('a long word of a tile\'s name is not broken at large text, in '
      'a card that measures itself', (tester) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  CoverTile(
                    width: 200,
                    image: null,
                    title: 'Reincarnated',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final word = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('Reincarnated'),
        matching: find.byType(RichText),
      ),
    );
    final lines = {
      for (final box in word.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 12),
      ))
        box.top,
    };
    expect(tester.takeException(), isNull);
    expect(lines, hasLength(1));
  });
}
