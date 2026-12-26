// Sending to AnkiMobile: one link per word, the next on each return.
import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_send.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

const _target = (
  deck: 'Default',
  noteType: 'Basic',
  front: 'Front',
  back: 'Back',
  profile: '',
);

class _Words extends VocabularyRepository {
  _Words(this.words);
  final List<VocabularyWord> words;

  @override
  VocabularyWord? byId(int id) => words.where((w) => w.id == id).firstOrNull;
  @override
  Future<void> save(VocabularyWord word) async {}
}

void main() {
  testWidgets('each return notes the card and opens the next', (tester) async {
    final opened = <Uri>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        opened.add(Uri.parse('${(call.arguments as Map)['url']}'));
        return true;
      },
    );
    final words = [
      for (final (i, text) in ['quay', 'mill', 'weir'].indexed)
        VocabularyWord(id: i + 1, word: text),
    ];
    final before = vocabularyRepository;
    vocabularyRepository = _Words(words);
    addTearDown(() => vocabularyRepository = before);
    await tester.pumpWidget(
      MaterialApp(builder: BotToastInit(), home: const SizedBox()),
    );
    final l10n = lookupAppLocalizations(const Locale('en'));
    String front(Uri link) => link.queryParameters['fldFront']!;
    Future<void> comeBack() => ankiMobileReturned(
      Uri.parse(opened.last.queryParameters['x-success']!),
      (_) => _target,
      l10n,
    );

    await sendToAnkiMobile(words, (_) => _target, l10n);
    expect(opened.map(front), ['quay']);
    await comeBack();
    expect(words[0].ankiSent, ankiCard(words[0]));
    expect(opened.map(front), ['quay', 'mill']);

    // AnkiMobile refused mill and stayed: the next send leaves it to the end.
    opened.clear();
    await sendToAnkiMobile(
      ankiUnsent(words, update: false),
      (_) => _target,
      l10n,
    );
    await comeBack();
    await comeBack();
    expect(opened.map(front), ['weir', 'mill']);
    expect(ankiUnsent(words, update: false), isEmpty);
    // Asked for again while the first card's sound is fetched: one send.
    for (final word in words) {
      word.ankiSent = null;
    }
    opened.clear();
    final sound = Completer<AnkiMedia>();
    final sending = [
      for (var i = 0; i < 2; i++)
        sendToAnkiMobile(
          words,
          (_) => _target,
          l10n,
          media: (_) => sound.future,
        ),
    ];
    sound.complete(noAnkiMedia);
    await Future.wait(sending);
    expect(opened.map(front), ['quay']);
    await comeBack();
    await comeBack();
    await comeBack();
    expect(opened.map(front), ['quay', 'mill', 'weir']);
    // Sync brought another note while AnkiMobile was in front: that card is
    // still to be sent, and the others follow.
    for (final word in words) {
      word.ankiSent = null;
    }
    opened.clear();
    await sendToAnkiMobile(words, (_) => _target, l10n);
    words[0].note = 'from the tablet';
    await comeBack();
    expect(opened.map(front), ['quay', 'mill']);
    expect(words[0].ankiSent, isNull);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    BotToast.cleanAll();
    await tester.pumpAndSettle();
  });
}
