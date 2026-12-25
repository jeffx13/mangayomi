// The Vocabulary screen: its filters by book and language, and a word's sheet.
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

import '../../support/test_app.dart';

VocabularyWord _word(int id, String word, String book, String lang) =>
    VocabularyWord(id: id, word: word, bookTitle: book, lang: lang);

Widget _screen(List<VocabularyWord> words) => ProviderScope(
  overrides: [
    vocabularyProvider.overrideWith((ref) => Stream.value(words)),
    tabBarStyleProvider.overrideWithValue(TabBarStyle.plain),
  ],
  child: testApp(const VocabularyScreen()),
);

class _Words extends VocabularyRepository {
  _Words(this.word);
  final VocabularyWord word;
  final deleted = <VocabularyWord>[];

  @override
  VocabularyWord? find(String _, String _) => word;
  @override
  Future<void> save(VocabularyWord word) async {}
  @override
  Future<void> delete(List<VocabularyWord> words) async =>
      deleted.addAll(words);
}

/// Has [words] stand in for the database until the test ends.
void _keepIn(_Words words) {
  final before = vocabularyRepository;
  vocabularyRepository = words;
  addTearDown(() => vocabularyRepository = before);
}

void main() {
  testWidgets("All brings every book back, and a book's tag is its language", (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen([
        _word(1, 'quay', 'Emma', 'en'),
        _word(2, '码头', '活着', 'zho'),
        _word(3, '港口', '活着', 'zh'),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 words today'), findsOneWidget);
    Future<void> pick(String chip, String choice) async {
      await tester.tap(find.widgetWithText(Chip, chip));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PopupMenuItem<String>, choice));
      await tester.pumpAndSettle();
    }

    await pick('All books', 'Emma');
    expect(find.text('码头'), findsNothing);
    await pick('Emma', 'All books');
    expect(find.text('码头'), findsOneWidget);
    await tester.tap(find.widgetWithText(Chip, 'All languages'));
    await tester.pumpAndSettle();
    // All, Chinese and English: "zho" is no language of its own.
    expect(find.byType(PopupMenuItem<String>), findsNWidgets(3));
  });

  testWidgets('searching on a phone turned on its side leaves room', (
    tester,
  ) async {
    useScreen(tester, const Size(844, 390));
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpWidget(
      _screen([_word(1, 'quay', 'Emma', 'en'), _word(2, '码头', '活着', 'zh')]),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Nor when nothing is found.
    await tester.enterText(find.byType(TextField), 'harbor');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Clear filters'));
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('No saved words match.'), findsNothing);
  });

  testWidgets('the Review line says when the next words are up', (
    tester,
  ) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      _screen([
        _word(1, 'quay', 'Emma', 'en')
          ..due = DateTime(
            now.year,
            now.month,
            now.day + 1,
          ).millisecondsSinceEpoch,
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing due · next tomorrow'), findsOneWidget);
  });

  testWidgets("a tap on a word's note rewrites it, even to nothing", (
    tester,
  ) async {
    final word = _word(1, 'quay', 'Emma', 'en')
      ..meaning = 'n. wharf'
      ..note = 'A long answer.';
    _keepIn(_Words(word));
    await tester.pumpWidget(_screen([word]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('quay'));
    await tester.pumpAndSettle();
    Future<void> rewrite(Finder what, String text) async {
      await tester.tap(what);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, text);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    await rewrite(find.text('n. wharf'), 'n. quayside');
    expect(word.meaning, 'n. quayside');
    expect(find.text('n. quayside'), findsOneWidget);
    await rewrite(find.text('A long answer.'), '');
    expect(word.note, '');
    expect(find.text('A long answer.'), findsNothing);
    // What is not there can be written too.
    await rewrite(find.text('Add a note'), 'Seen in Bath.');
    expect(word.note, 'Seen in Bath.');
    expect(find.text('Add a note'), findsNothing);
    await rewrite(find.text('n. quayside'), '');
    await rewrite(find.text('Saved without a meaning'), 'n. wharf');
    expect(word.meaning, 'n. wharf');
  });

  testWidgets('deleted words go with their message, unless undone', (
    tester,
  ) async {
    final quay = _word(1, 'quay', 'Emma', 'en');
    final words = _Words(quay);
    _keepIn(words);
    await tester.pumpWidget(
      _screen([
        quay,
        _word(2, 'phaeton', 'Emma', 'en'),
        _word(3, 'pianoforte', 'Emma', 'en'),
      ]),
    );
    await tester.pumpAndSettle();
    final list = tester.getTopLeft(find.text('quay'));
    Future<void> deleteTwo() async {
      await tester.longPress(find.text('quay'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('quay')), list);
      await tester.tap(find.text('phaeton'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOne);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('2 words deleted'), findsOne);
      expect(find.text('quay'), findsNothing);
      expect(find.text('pianoforte'), findsOne);
    }

    await deleteTwo();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('quay'), findsOne);
    await tester.pump(const Duration(seconds: 12));
    expect(words.deleted, isEmpty);

    await deleteTwo();
    await tester.pump(const Duration(seconds: 12));
    expect(words.deleted.map((w) => w.word), ['quay', 'phaeton']);
    BotToast.cleanAll();
    await tester.pumpAndSettle();
  });
}
