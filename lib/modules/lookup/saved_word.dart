import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/utils/toast.dart';

import 'dart:async';

import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/lookup_session.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_send.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The card's word on the list; a save or a removal goes on after the card.
class CardWord extends ChangeNotifier {
  CardWord(this._session, {required this.accent}) {
    ankiTaken.addListener(_reread);
  }

  final LookupSession _session;

  /// The accent chosen, whose sound a saved word keeps.
  final String Function() accent;

  /// The word as saved from this sentence.
  VocabularyWord? saved;

  /// The word or its base as saved from another sentence, and whether it shows.
  VocabularyWord? _known;
  bool _open = false;

  /// Taken off by its bookmark; Undo or another tap brings it back.
  VocabularyWord? _removed;

  bool _gone = false;

  /// The bookmark's last save, with its meaning still to come.
  Future<void>? _saving;

  @override
  void dispose() {
    ankiTaken.removeListener(_reread);
    _gone = true;
    super.dispose();
  }

  void _changed() {
    if (!_gone) notifyListeners();
  }

  void _reread() {
    final word = saved;
    if (word == null) return;
    saved = vocabularyRepository.find(word.word, word.sentence) ?? word;
    _changed();
  }

  /// The word as saved with its meaning, saving it first if need be; null when
  /// it could not be.
  Future<VocabularyWord?> keep(AppLocalizations l10n) async {
    if (saved == null) unawaited(toggle(l10n, quiet: true));
    await _saving;
    final word = saved;
    return word == null
        ? null
        : vocabularyRepository.find(word.word, word.sentence);
  }

  void look() {
    final s = _session.subject, sentence = _session.lookup.sentence;
    saved = s.fromBook ? vocabularyRepository.find(s.term, sentence) : null;
    _known = null;
    _open = false;
    if (s.fromBook && saved == null) unawaited(_findKnown());
    if (saved case final word? when word.meaning.isEmpty) {
      unawaited(_fillMeaning(word, _meaningOf(word)));
    }
  }

  Future<void> _findKnown() async {
    final (s, d, gen) = (_session.subject, _session.entries, _session.gen);
    if (!s.short || (_known = vocabularyRepository.newest(s.term)) != null) {
      return;
    }
    final entry = await d.best;
    final base = entry?.base;
    if (base == null || _gone || gen != _session.gen) return;
    if (vocabularyRepository.newest(base) case final word?) {
      _known = word;
      notifyListeners();
    }
  }

  /// Saved from another sentence, or from this one with a note.
  VocabularyWord? get earlier => switch (saved) {
    null => _known,
    final word when (word.note ?? '').isNotEmpty => word,
    _ => null,
  };

  /// The dictionary's senses, else the translation; also sets base and reading.
  Future<String?> _meaningOf(VocabularyWord draft) async {
    final session = _session;
    final (s, t) = (session.subject, session.translations);
    t.kept = true;
    final (view, sound) = (session.entryShown, session.sound);
    final (d, picked) = (session.entries, session.picked);
    final us = accent() == 'us';
    Future<String?> meaning() async {
      if (!s.short) return t.word.then((t) => t.text);
      // A dictionary that is down or slow leaves the translation.
      final entry = await view
          .timeout(const Duration(seconds: 10))
          .then<WordEntry?>((e) => e, onError: (Object _) => null);
      // No entry: the word's translation, as for a name.
      if (entry == null) return t.word.then((t) => t.text);
      draft.dictionary = entry.source;
      if (entry.senses.isNotEmpty) {
        draft
          ..base = entry.base
          ..reading = entry.phonetic(us: us) ?? await sound;
        return vocabularyMeaning(
          entry,
          identical(d, session.entries) && picked == session.picked
              ? session.match
              : null,
        );
      }
      if (entry.sections.isNotEmpty) return appleMeaning(entry);
      return entry.blurb;
    }

    final text = await meaning()
        .timeout(const Duration(seconds: 20))
        .then<String?>((m) => m, onError: (Object _) => null);
    return text == null || text.trim().isEmpty ? null : text.trim();
  }

  /// False when the word was removed meanwhile.
  Future<bool> _fillMeaning(VocabularyWord word, Future<String?> answer) async {
    final text = await answer;
    // Not a word removed meanwhile, saved again since or not.
    final kept = vocabularyRepository.find(word.word, word.sentence);
    if (kept == null || kept.id != word.id) return false;
    if (text == null || kept.meaning.isNotEmpty) return true;
    kept
      ..base = word.base
      ..reading = word.reading
      ..dictionary = word.dictionary
      ..meaning = text;
    try {
      await vocabularyRepository.save(kept);
      word.meaning = text;
    } catch (_) {
      kept.meaning = '';
    }
    return true;
  }

  Future<void> toggle(AppLocalizations l10n, {bool quiet = false}) =>
      _saving = _toggle(l10n, quiet: quiet);

  Future<void> _toggle(AppLocalizations l10n, {required bool quiet}) async {
    final was = saved;
    if (was != null) {
      saved = null;
      _changed();
      _removed = was;
      await vocabularyRepository.delete([was]);
      if (!_gone && saved == null) {
        unawaited(_findKnown());
        notifyListeners();
      }
      // Back already, by a second tap on the bookmark.
      if (!_gone && identical(saved, was)) return;
      botToast(
        l10n.book_lookup_removed,
        tone: ShioriToastTone.success,
        actions: [
          ShioriToastAction(l10n.undo, () => unawaited(_putBack(was, l10n))),
        ],
      );
      return;
    }
    final (s, l) = (_session.subject, _session.lookup);
    // With its note and all, not as a new entry.
    if (_removed case final word?
        when word.word == s.term && word.sentence == l.sentence) {
      return _putBack(word, l10n);
    }
    final draft = VocabularyWord(
      word: s.term,
      lang: s.language,
      meaning: '',
      sentence: l.sentence,
      bookTitle: l.book.title,
      source: l.book.source,
      link: l.book.link,
      chapterUrl: l.book.chapterUrl,
      archivePath: l.book.archivePath,
      cfi: l.book.cfi,
    );
    saved = draft;
    _changed();
    // Asked before the write, while the card is surely still up.
    final meaning = _meaningOf(draft);
    try {
      // Kept at once, so closing the card or the app can't lose it.
      await vocabularyRepository.save(draft);
    } catch (_) {
      if (identical(saved, draft)) {
        saved = null;
        _changed();
      }
      botToast(l10n.book_lookup_not_saved, second: 3);
      return;
    }
    if (!await _fillMeaning(draft, meaning) || quiet) return;
    botToast(
      draft.meaning.isEmpty
          ? l10n.book_lookup_saved_empty
          : l10n.book_lookup_saved,
      second: 2,
    );
  }

  /// Unless it is saved anew by now.
  Future<void> _putBack(VocabularyWord word, AppLocalizations l10n) async {
    // Its own row may still be waiting to go: the writes keep their order.
    final other = vocabularyRepository.find(word.word, word.sentence);
    if (other != null && other.id != word.id) return;
    // A card that is gone has nothing to say of it.
    final failed = _gone ? null : l10n.book_lookup_not_saved;
    if (!_gone &&
        _session.subject.fromBook &&
        _session.subject.term == word.word &&
        _session.lookup.sentence == word.sentence) {
      saved = word;
      notifyListeners();
    }
    try {
      await vocabularyRepository.restore(word);
    } catch (_) {
      if (identical(saved, word)) {
        saved = null;
        _changed();
      }
      if (failed != null) botToast(failed, second: 3);
      return;
    }
    // Removed before its meaning came.
    if (!_gone && identical(saved, word) && word.meaning.isEmpty) {
      await _fillMeaning(word, _meaningOf(word));
    }
  }

  /// Saves the word first if need be.
  Future<void> keepNote(String answer, AppLocalizations l10n) async {
    if (saved == null) unawaited(toggle(l10n));
    final draft = saved;
    if (draft == null) return;
    final word = vocabularyRepository.find(draft.word, draft.sentence) ?? draft;
    final note = word.note ?? '';
    if (!note.contains(answer)) {
      word.note = note.isEmpty ? answer : '$note\n\n$answer';
      try {
        await vocabularyRepository.save(word);
      } catch (_) {
        word.note = note.isEmpty ? null : note;
        botToast(l10n.book_lookup_not_saved, second: 3);
        return;
      }
    }
    // The card shows the note as it is now.
    if (!_gone && identical(saved, draft)) {
      saved = word;
      notifyListeners();
    }
    botToast(l10n.ask_note_saved, second: 2);
  }

  void _unfold() {
    _open = !_open;
    notifyListeners();
  }
}

/// Says the word is saved already; a tap shows the sentence, book and note.
class EarlierEntry extends StatelessWidget {
  const EarlierEntry(this.card, {super.key});

  final CardWord card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final word = card.earlier!;
    final sentence = word.sentence == word.word || identical(word, card.saved)
        ? ''
        : word.sentence;
    final note = word.note ?? '';
    if ('$sentence${word.bookTitle}$note'.isEmpty) {
      return Text(l10n.book_lookup_known, style: context.shiori.caption);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LookupMore(
          l10n.book_lookup_known,
          open: card._open,
          onTap: card._unfold,
        ),
        if (card._open) ...[
          if (sentence.isNotEmpty) SavedSentence(sentence, word.word),
          if (word.bookTitle.isNotEmpty)
            Text(word.bookTitle, style: context.shiori.caption),
          if (note.isNotEmpty) ...[const SizedBox(height: 8), Text(note)],
          const Divider(),
        ],
      ],
    );
  }
}

/// The sense the sentence used, else the first three, the base word's first;
/// the first line is what the list shows.
String vocabularyMeaning(WordEntry entry, int? match) {
  final own = entry.senses.where((s) => s.of == null);
  final base = entry.senses.where((s) => s.of != null).firstOrNull;
  final picked = match != null && match < entry.senses.length
      ? [entry.senses[match]]
      // "barreled" is kept with its verb too, not the adjective alone.
      : own.isNotEmpty && base != null
      ? [...own.take(2), base]
      : entry.senses.take(3).toList();
  return [
    for (final s in picked)
      '${s.part} ${s.meaning.isNotEmpty ? s.meaning : s.definition}'.trim(),
    if (picked.length == 1 &&
        picked.first.meaning.isNotEmpty &&
        picked.first.definition.isNotEmpty)
      picked.first.definition,
  ].join('\n');
}

/// The start of the first iOS dictionary's text.
String appleMeaning(WordEntry entry) {
  final text = squeeze(entry.sections.first.runs.map((r) => r.text).join());
  return text.length > 300 ? '${text.substring(0, 300)}…' : text;
}
