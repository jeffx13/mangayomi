// Reviewing: the word and its sentence, the answer, the four answers by tap and
// key, Undo, the end of the day and ten more.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/review_screen.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

import '../../support/test_app.dart';

class _Words extends VocabularyRepository {
  _Words(this.words);
  final List<VocabularyWord> words;

  @override
  List<VocabularyWord> getAll() => words;
  @override
  VocabularyWord? byId(int id) => words.where((w) => w.id == id).firstOrNull;
  @override
  Future<void> save(VocabularyWord word) async {}
}

void main() {
  testWidgets('a day of review, from the first word to ten more', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    VocabularyWord word(int id, String text) => VocabularyWord(
      id: id,
      word: text,
      meaning: 'meaning of $text',
      note: 'note on $text',
      sentence: 'The $text was old.',
      bookTitle: 'Emma',
      createdAt: id,
    );
    final quay = word(1, 'quay'), mill = word(2, 'mill');
    final words = [
      quay,
      mill,
      word(3, 'weir'),
      // Started today, so two new ones are left of the ten.
      for (var i = 10; i < 18; i++)
        word(i, 'done $i')
          ..firstReviewedAt = now
          ..due = now + const Duration(days: 40).inMilliseconds,
    ];
    final before = vocabularyRepository;
    vocabularyRepository = _Words(words);
    addTearDown(() => vocabularyRepository = before);
    await tester.pumpWidget(
      ProviderScope(child: testApp(const VocabularyReviewScreen())),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder what) async {
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    // The word of the card on show, which its sentence names too.
    Finder shows(String text) => find.text(text);

    expect(find.text('2 left today'), findsOneWidget);
    expect(shows('quay'), findsOneWidget);
    expect(find.textContaining('The quay was old.'), findsOneWidget);
    expect(find.text('meaning of quay'), findsNothing);
    await press(LogicalKeyboardKey.digit3);
    expect(quay.reviews, isNull, reason: 'no answer before it is shown');

    await tap(find.text('Show the answer'));
    for (final text in ['meaning of quay', 'note on quay', 'Emma']) {
      expect(find.text(text), findsOneWidget);
    }
    for (final text in ['10 min', '1 day', '3 days', '16 days']) {
      expect(find.text(text), findsOneWidget);
    }

    // Again puts it at the end of the stack.
    await tap(find.text('Again'));
    expect(shows('mill'), findsOneWidget);
    expect(find.text('2 left today'), findsOneWidget);

    await press(LogicalKeyboardKey.space);
    expect(find.text('meaning of mill'), findsOneWidget);
    await press(LogicalKeyboardKey.digit3);
    expect(mill.reviews, 1);
    expect(find.text('1 left today'), findsOneWidget);
    expect(shows('quay'), findsOneWidget);

    await tap(find.byTooltip('Undo'));
    expect((mill.reviews, mill.due, mill.firstReviewedAt), (null, null, null));
    expect(mill.scheduledAt, isNotNull, reason: 'the Undo syncs');
    expect(shows('mill'), findsOneWidget);
    expect(find.text('meaning of mill'), findsNothing);
    expect(find.text('2 left today'), findsOneWidget);

    // A tap anywhere shows the answer too.
    await tester.tapAt(tester.getCenter(find.byType(Scaffold)));
    await tester.pumpAndSettle();
    await tap(find.text('Good'));
    await tap(find.text('Show the answer'));
    await press(LogicalKeyboardKey.numpad4);
    expect(find.text('Done for today'), findsOneWidget);
    expect(find.textContaining('2 words reviewed'), findsOneWidget);
    expect(find.textContaining('Next tomorrow'), findsOneWidget);
    expect((quay.reviews, mill.reviews), (2, 1));

    await tap(find.text('Ten more'));
    expect(shows('weir'), findsOneWidget);
    expect(find.text('1 left today'), findsOneWidget);
  });
}
