// The lookup card on every page color, and with words of every length at every
// text size on a small phone. With SHOTS=<dir> each sheet is saved as a PNG.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/lookup/lookup_title.dart';

import '../../support/platform.dart';
import '../../support/contrast.dart';
import '../../support/shots.dart';
import 'card_frames.dart';

void main() {
  useCards();

  setUp(() {
    forgetTurns();
    deviceModel = 'off';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.kodjodevf.mangayomi.lookup'),
          answerAsIphone,
        );
  });

  /// Draws [frames], [columns] to a row, and returns their keys.
  Future<List<Key>> show(
    WidgetTester tester,
    String name,
    List<Shot> frames,
    int columns,
  ) async {
    final size = frames.first.size;
    tester.view
      ..physicalSize = Size(
        columns * (size.width + shotGap) + shotGap,
        (frames.length / columns).ceil() * (size.height + shotLabel + shotGap) +
            shotGap,
      )
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final keys = [for (var i = 0; i < frames.length; i++) ValueKey('$name$i')];
    final sheet = ValueKey(name);
    await tester.pumpWidget(
      shotApp(
        shotGrid(sheet, [
          for (final (i, s) in frames.indexed) (s.name, cardFrame(s, keys[i])),
        ]),
      ),
    );
    await advance(tester, times: 8);
    if (shots case final dir?) await saveShot(tester, sheet, '$dir/$name.png');
    return keys;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 70));
  }

  testWidgets('every word can be read on every page color', (tester) async {
    // Words of their own for each page: what was asked about them is kept.
    const words = ['plane', 'took', 'off', 'an', 'hour', 'late'];
    final frames = [
      for (final (theme, page) in bookThemes.indexed) ...[
        Shot('${page.id} entry', 'coaches', coachesSentence, theme: theme),
        Shot('${page.id} phrase', 'took', plane, theme: theme),
        Shot(
          '${page.id} translation',
          'coaches',
          coachesSentence,
          theme: theme,
          side: 'translate',
        ),
        Shot(
          '${page.id} answer',
          words[theme],
          plane,
          theme: theme,
          side: 'ask',
          service: 'groq',
        ),
        Shot('${page.id} set-up', 'took off', plane, theme: theme, side: 'ask'),
        Shot(
          '${page.id} list',
          'perceived',
          perceivedSentence,
          theme: theme,
          dictionary: 'longman',
        ),
      ],
    ];
    final keys = await show(tester, 'page-colors', frames, 6);
    for (var i = 5; i < keys.length; i += 6) {
      await tester.tap(
        find.descendant(
          of: find.byKey(keys[i]),
          matching: find.byType(LookupPill),
        ),
      );
    }
    await advance(tester, times: 4);
    for (final (i, key) in keys.indexed) {
      Finder inFrame(Finder f) =>
          find.descendant(of: find.byKey(key), matching: f);
      expect(
        unreadable(inFrame(find.byType(BookLookupCard))),
        isEmpty,
        reason: frames[i].name,
      );
      if (i % 6 == 5) {
        final rows = find.byWidgetPredicate((w) => w is PopupMenuItem);
        expect(unreadable(inFrame(rows)), isEmpty, reason: frames[i].name);
      }
    }
    await close(tester);
  }, variant: onIPhone);

  testWidgets('no word is too long and no text too large for it', (
    tester,
  ) async {
    const small = Size(320, 693);
    final frames = [
      for (final scale in [1.0, 1.35, 2.0, 3.0])
        for (final word in [
          'yes',
          'coaches',
          'disappointment',
          'incomprehensibility',
          'counterrevolutionaries',
          longestWord,
          '不分青红皂白地',
        ])
          Shot(
            '${word.length} at $scale',
            word,
            'It was $word again.',
            line: 1,
            size: small,
            scale: scale,
          ),
    ];
    final keys = await show(tester, 'lengths', frames, 7);
    for (final (i, key) in keys.indexed) {
      final (shot, frame) = (frames[i], tester.getRect(find.byKey(key)));
      Finder inFrame(Finder f) =>
          find.descendant(of: find.byKey(key), matching: f);
      final title = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: inFrame(find.byType(LookupTitle)),
          matching: find.byType(RichText),
        ),
      );
      expect(title.text.style!.fontSize, 22, reason: shot.name);
      if (shot.text.length <= 22 && shot.scale <= 2) {
        expect(title.didExceedMaxLines, isFalse, reason: shot.name);
      }
      for (final name in ['Save to Vocabulary', 'Show menu', 'Close']) {
        final button = tester.getRect(inFrame(find.byTooltip(name)));
        expect(button.shortestSide, greaterThanOrEqualTo(40), reason: name);
        expect(frame.contains(button.topLeft), isTrue, reason: shot.name);
        expect(frame.contains(button.bottomRight), isTrue, reason: shot.name);
      }
    }
    await close(tester);
  }, variant: onIPhone);

  test('a word wider than its line breaks between syllables', () {
    bool twelve(String line) => line.length <= 12;
    expect(hyphenated('coaches', twelve), 'coaches');
    expect(hyphenated('disappointment', twelve), 'disappoint-ment');
    expect(
      hyphenated('incomprehensibility of it', twelve),
      'incomprehen-sibility of it',
    );
    // Its hyphen counts, and none stands where nothing has to break.
    for (final part in hyphenated(longestWord, twelve).split('-')) {
      expect(part.length, lessThan(12));
    }
    expect(hyphenated('不分青红皂白地不分青红皂白地', twelve), isNot(contains('-')));
  });
}
