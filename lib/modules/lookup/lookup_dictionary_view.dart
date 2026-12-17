// The lookup card's dictionary side: a word's entry from the dictionary
// chosen, in the bilingual look (each sense in Chinese over its English,
// the one the sentence uses checked) or the English look (guidewords,
// levels, examples), the phrasal verb the word starts, and what the card
// says when there is no entry or no dictionary could be reached.
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:shiori/shiori.dart';

/// Looks [word] up in the card: [fromBook] when it is the book's text (a
/// phrase or a part of the selection), which can be saved.
typedef LookUpWord = void Function(String word, {required bool fromBook});

/// The dictionary side of the card.
class LookupDictionaryView extends StatelessWidget {
  const LookupDictionaryView({
    super.key,
    required this.term,
    required this.parts,
    required this.view,
    required this.lateMatch,
    required this.phrase,
    required this.translation,
    required this.dictionary,
    required this.askedAll,
    required this.fallback,
    required this.dictionaryName,
    required this.translatorName,
    required this.expanded,
    required this.withSentence,
    required this.scroll,
    required this.footer,
    required this.onLookUp,
    required this.onRetry,
    required this.onTry,
  });

  final String term;

  /// Words in it to look up instead when it has no entry.
  final List<String> parts;
  final Future<WordEntry?> view;

  /// A sense the sentence's translation points at after the card is up:
  /// checked where it is, not moved.
  final int? lateMatch;
  final Future<PhraseEntry?> phrase;

  /// The term's translation, asked for when the dictionary has no entry.
  final Future<Translated> Function() translation;

  /// The dictionary chosen.
  final String dictionary;

  /// Whether the others were asked when this one had no entry.
  final bool askedAll;

  /// Another dictionary to offer when this one fails.
  final String? fallback;
  final String Function(String id) dictionaryName;
  final String translatorName;
  final bool expanded;

  /// Whether the word came with its sentence: two senses show until More,
  /// else three.
  final bool withSentence;
  final Widget Function(Widget child) scroll;

  /// The card's footer; [source] is the dictionary that answered.
  final Widget Function({bool more, String? source}) footer;
  final LookUpWord onLookUp;
  final VoidCallback onRetry;
  final void Function(String dictionary) onTry;

  @override
  Widget build(BuildContext context) => FutureBuilder<WordEntry?>(
    future: view,
    builder: (context, r) {
      if (r.connectionState != ConnectionState.done) {
        return _framed(LookupSkeleton(bilingual: true));
      }
      if (r.hasError) return _framed(_unreachable(context, r.error));
      final entry = r.data;
      if (entry == null || entry.isEmpty) return _framed(_noEntry(context));
      return _entry(context, entry);
    },
  );

  Widget _framed(Widget child, {bool more = false, String? source}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(child: scroll(child)),
      footer(more: more, source: source),
    ],
  );

  Widget _entry(BuildContext context, WordEntry entry) {
    final mark = lateMatch;
    final rows = _rowsOf(entry.senses);
    final limit = withSentence ? 2 : 3;
    final shown = [
      for (final (n, row) in rows.indexed)
        if (expanded || n < limit || row.contains(mark)) (n, row),
    ];
    final blurb = entry.blurb?.split('\n\n') ?? const <String>[];
    final more =
        shown.length < rows.length ||
        entry.senses.any((s) => s.example != null) ||
        entry.english.join().length > 80 ||
        blurb.length > 1 ||
        entry.synonyms.isNotEmpty ||
        entry.sections.isNotEmpty;
    // The footer stays in view, so More is always at hand.
    return _framed(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ?_insteadNote(context, entry),
          ?_formNote(context, entry),
          _PhraseChip(phrase: phrase, onLookUp: onLookUp),
          if (blurb.isNotEmpty) _paragraph(context, blurb.first),
          if (entry.sections.isNotEmpty)
            for (final s in entry.sections) _appleSection(context, s)
          else
            ..._senses(context, entry, shown, rows.length, mark),
          if (entry.english.isNotEmpty) _english(context, entry.english),
          if (expanded)
            for (final p in blurb.skip(1)) _paragraph(context, p, faint: true),
          if (expanded && entry.synonyms.isNotEmpty)
            _paragraph(
              context,
              context.l10n.book_lookup_similar(entry.synonyms.join(', ')),
              faint: true,
            ),
        ],
      ),
      more: more,
      source: entry.source,
    );
  }

  /// "Youdao couldn't be reached: from the offline dictionary."
  Widget? _insteadNote(BuildContext context, WordEntry entry) {
    final other = entry.instead;
    if (other == null) return null;
    return _Note(
      context.l10n.book_lookup_instead(
        dictionaryName(other),
        dictionaryName(entry.source),
      ),
      action: context.l10n.retry,
      onAction: onRetry,
    );
  }

  /// "plural of coach": what the word is a form of.
  Widget? _formNote(BuildContext context, WordEntry entry) {
    final base = entry.base;
    if (base == null || base.toLowerCase() == term.toLowerCase()) return null;
    final l10n = context.l10n;
    final kinds = [
      for (final c in entry.form.split('').toSet())
        switch (c) {
          'o' => l10n.book_form_possessive,
          's' => l10n.book_form_plural,
          'p' => l10n.book_form_past,
          'd' => l10n.book_form_past_participle,
          'i' => l10n.book_form_ing,
          '3' => l10n.book_form_third,
          'r' => l10n.book_form_comparative,
          't' => l10n.book_form_superlative,
          _ => null,
        },
    ].nonNulls.toList();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        kinds.isEmpty
            ? l10n.book_form_of_unknown(base)
            : l10n.book_form_of(kinds.join(' · '), base),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  /// The senses as rows of their indexes: each with an English definition
  /// on its own row, Chinese-only ones of a part of speech together. The
  /// row with [first] comes first.
  static List<List<int>> _rowsOf(List<DictSense> senses) {
    final rows = <List<int>>[];
    for (final (i, s) in senses.indexed) {
      final last = rows.lastOrNull;
      if (last != null &&
          s.definition.isEmpty &&
          senses[last.last].definition.isEmpty &&
          senses[last.last].part == s.part) {
        last.add(i);
      } else {
        rows.add([i]);
      }
    }
    return rows;
  }

  /// The [rows] of the entry's senses, each with its number among [total]
  /// rows; the row with [mark] gets a check instead.
  List<Widget> _senses(
    BuildContext context,
    WordEntry entry,
    List<(int, List<int>)> rows,
    int total,
    int? mark,
  ) {
    final senses = entry.senses;
    final bilingual = entry.bilingual;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final faint = scheme.onSurfaceVariant;
    final partStyle = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.primary,
      fontWeight: FontWeight.w600,
    );
    // One column wide enough for the biggest number, so senses line up.
    final numbers = total > 9 ? 26.0 : 20.0;
    return [
      for (final (n, row) in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (total > 1 || row.contains(mark))
                SizedBox(
                  width: numbers,
                  child: row.contains(mark)
                      ? Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Icon(
                            Symbols.check_rounded,
                            size: 16,
                            color: scheme.primary,
                            semanticLabel: context.l10n.book_lookup_in_sentence,
                          ),
                        )
                      : Text(
                          '${n + 1}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: faint,
                          ),
                        ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (bilingual)
                      Text.rich(
                        TextSpan(
                          children: [
                            if (senses[row.first].part.isNotEmpty)
                              TextSpan(
                                text: '${senses[row.first].part} ',
                                style: partStyle,
                              ),
                            for (final (k, i) in row.indexed) ...[
                              if (k > 0) const TextSpan(text: '；'),
                              TextSpan(
                                text: senses[i].meaning,
                                style: i == mark && row.length > 1
                                    ? TextStyle(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w600,
                                      )
                                    : null,
                              ),
                            ],
                          ],
                        ),
                        style: theme.textTheme.bodyLarge,
                      )
                    else if (!_partInline(senses[row.first]))
                      _englishHead(context, senses[row.first], partStyle),
                    if (senses[row.first].definition case final d
                        when d.isNotEmpty)
                      TappableText(
                        d,
                        lead: !bilingual && _partInline(senses[row.first])
                            ? TextSpan(
                                text: '${senses[row.first].part} ',
                                style: partStyle,
                              )
                            : null,
                        style: bilingual
                            ? theme.textTheme.bodyMedium?.copyWith(color: faint)
                            : theme.textTheme.bodyLarge,
                        onWord: (w) => onLookUp(w, fromBook: false),
                      ),
                    if (expanded)
                      if (senses[row.first].example case final ex?)
                        for (final line in [
                          ex,
                          ?senses[row.first].exampleMeaning,
                        ])
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: TappableText(
                              line,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: faint,
                                // Chinese has no italics.
                                fontStyle: hasCjk(line)
                                    ? null
                                    : FontStyle.italic,
                              ),
                              onWord: (w) => onLookUp(w, fromBook: false),
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ];
  }

  /// Whether an English sense's part of speech leads its definition: when
  /// it has no guideword or level to go with on a line of their own.
  static bool _partInline(DictSense s) =>
      s.guide.isEmpty && s.level.isEmpty && s.definition.isNotEmpty;

  /// An English sense's part of speech, guideword and level, on one line
  /// over its definition.
  Widget _englishHead(BuildContext context, DictSense s, TextStyle? partStyle) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      letterSpacing: 0.6,
    );
    if (s.part.isEmpty && s.guide.isEmpty && s.level.isEmpty) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (s.part.isNotEmpty) Text(s.part, style: partStyle),
        if (s.guide.isNotEmpty) Text(s.guide.toUpperCase(), style: small),
        if (s.level.isNotEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(ShioriShape.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(s.level, style: small),
            ),
          ),
      ],
    );
  }

  Widget _english(BuildContext context, List<String> english) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TappableText(
        english.join('  ·  '),
        maxLines: expanded ? null : 2,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        onWord: (w) => onLookUp(w, fromBook: false),
      ),
    );
  }

  Widget _paragraph(BuildContext context, String text, {bool faint = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TappableText(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: faint ? theme.colorScheme.onSurfaceVariant : null,
        ),
        onWord: (w) => onLookUp(w, fromBook: false),
      ),
    );
  }

  /// One iOS dictionary's entry, in its own styles.
  Widget _appleSection(BuildContext context, AppleSection s) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (s.name.isNotEmpty)
            Text(
              s.name,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          Text.rich(
            TextSpan(
              children: [
                for (final r in s.runs)
                  TextSpan(
                    text: r.text,
                    style: TextStyle(
                      fontWeight: r.bold ? FontWeight.w600 : null,
                      fontStyle: r.italic ? FontStyle.italic : null,
                      fontSize: body.fontSize! * r.scale.clamp(0.75, 1.4),
                    ),
                  ),
              ],
            ),
            style: body,
            maxLines: expanded ? null : 6,
            overflow: expanded ? null : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// No entry: the translator's translation instead (a name has none in
  /// a dictionary), and the selection's parts to look up.
  Widget _noEntry(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          askedAll
              ? l10n.book_lookup_no_entry(term)
              : l10n.book_lookup_no_entry_in(term, dictionaryName(dictionary)),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        FutureBuilder<Translated>(
          future: translation(),
          builder: (context, t) {
            final text = t.data?.text ?? '';
            if (text.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translatorName,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SelectableText(text, style: theme.textTheme.bodyLarge),
                ],
              ),
            );
          },
        ),
        if (parts.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(l10n.book_lookup_try_part),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final p in parts)
                ActionChip(
                  label: Text(p),
                  onPressed: () => onLookUp(p, fromBook: true),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// No dictionary answered: why, and what to do.
  Widget _unreachable(BuildContext context, Object? error) {
    final l10n = context.l10n;
    if (error case OfflineMissing(:final files)) {
      return _OfflineDownload(files: files, onDone: onRetry);
    }
    final name = dictionaryName(dictionary);
    final other = fallback;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Note(
          switch (dictionaryFailureKind(error)) {
            'blocked' => l10n.book_lookup_blocked(name),
            'timeout' => l10n.book_lookup_timeout(name),
            'unreadable' => l10n.book_lookup_unreadable(name),
            _ => l10n.book_lookup_unreachable(name),
          },
          action: l10n.retry,
          onAction: onRetry,
        ),
        if (other != null)
          TextButton(
            onPressed: () => onTry(other),
            child: Text(l10n.book_lookup_try(dictionaryName(other))),
          ),
      ],
    );
  }
}

/// A line of what happened, with an action at its end.
class _Note extends StatelessWidget {
  const _Note(this.text, {this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (action case final a?)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: Size.square(context.shiori.density.minTarget),
              ),
              onPressed: onAction,
              child: Text(a),
            ),
        ],
      ),
    );
  }
}

/// The chosen offline dictionary isn't downloaded: download it here.
class _OfflineDownload extends StatelessWidget {
  const _OfflineDownload({required this.files, required this.onDone});
  final OfflineDictionaryFiles files;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<double?>(
      valueListenable: files.progress,
      builder: (context, progress, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.book_offline_missing),
          const SizedBox(height: 8),
          if (progress != null)
            LinearProgressIndicator(value: progress == 0 ? null : progress)
          else
            FilledButton.tonalIcon(
              icon: const Icon(Symbols.download_rounded, size: 18),
              label: Text(
                l10n.book_offline_download(
                  files.downloadBytes.formattedFileSize(),
                ),
              ),
              onPressed: () async {
                try {
                  await files.download();
                  onDone();
                } catch (e) {
                  debugPrint('offline dictionary download: $e');
                  botToast(l10n.book_offline_failed);
                }
              },
            ),
        ],
      ),
    );
  }
}

/// "take off ›": the phrasal verb the word starts in its sentence, with its
/// first meaning; a tap looks it up.
class _PhraseChip extends StatelessWidget {
  const _PhraseChip({required this.phrase, required this.onLookUp});
  final Future<PhraseEntry?> phrase;
  final LookUpWord onLookUp;

  @override
  Widget build(BuildContext context) => FutureBuilder<PhraseEntry?>(
    future: phrase,
    builder: (context, r) {
      final p = r.data;
      if (p == null) return const SizedBox.shrink();
      final first = p.entry.senses.first;
      final gloss = first.meaning.isNotEmpty ? first.meaning : first.definition;
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          label: context.l10n.book_lookup_phrase(p.entry.base ?? p.phrase),
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(ShioriShape.card),
            onTap: () => onLookUp(p.phrase, fromBook: true),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(ShioriShape.card),
              ),
              child: Row(
                children: [
                  Text(
                    p.entry.base ?? p.phrase,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      gloss,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    Symbols.chevron_right_rounded,
                    size: 18,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Grey bars shaped like the answer to come, so the card doesn't jump.
class LookupSkeleton extends StatelessWidget {
  const LookupSkeleton({super.key, this.bilingual = false});
  final bool bilingual;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant
        .withValues(alpha: 0.12);
    Widget bar(double width, double height) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: width,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(ShioriShape.pill),
          ),
        ),
      ),
    );
    Widget row() => Padding(
      padding: const EdgeInsetsDirectional.only(start: 20, bottom: 6),
      child: Column(children: [bar(0.5, 16), if (bilingual) bar(0.85, 12)]),
    );
    return Column(children: [row(), row()]);
  }
}

/// Text in which a tap on an English or Chinese word looks it up.
class TappableText extends StatefulWidget {
  const TappableText(
    this.text, {
    super.key,
    this.lead,
    this.style,
    this.maxLines,
    required this.onWord,
  });

  final String text;

  /// Drawn before [text], and not tappable: a part of speech.
  final InlineSpan? lead;
  final TextStyle? style;
  final int? maxLines;
  final ValueChanged<String> onWord;

  @override
  State<TappableText> createState() => _TappableTextState();
}

class _TappableTextState extends State<TappableText> {
  final _key = GlobalKey();

  Future<void> _onTap(TapUpDetails d) async {
    final box = _key.currentContext?.findRenderObject();
    if (box is! RenderParagraph) return;
    final finger = box.globalToLocal(d.globalPosition);
    final range = box.getWordBoundary(box.getPositionForOffset(finger));
    final skip = widget.lead?.toPlainText().length ?? 0;
    final text = widget.text;
    final (start, end) = (range.start - skip, range.end - skip);
    if (start < 0 || end > text.length) return;
    // Beside the text the nearest word is none the finger meant.
    final place = TextSelection(
      baseOffset: range.start,
      extentOffset: range.end,
    );
    if (!box
        .getBoxesForSelection(place)
        .any((b) => b.toRect().inflate(6).contains(finger))) {
      return;
    }
    var word = text.substring(start, end);
    if (isChinese('', word)) {
      // Flutter finds only the character; iOS, the word around it.
      word =
          await lookupChannel<String>('wordAt', {
            'text': text,
            'at': start,
          }).then<String?>((w) => w, onError: (Object _) => null) ??
          word;
      if (!mounted || widget.text != text) return;
    } else if (!RegExp(r"^[A-Za-z][A-Za-z'’\-]*$").hasMatch(word)) {
      return;
    }
    widget.onWord(word);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapUp: _onTap,
    child: Text.rich(
      TextSpan(
        children: [
          ?widget.lead,
          TextSpan(text: widget.text),
        ],
      ),
      key: _key,
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    ),
  );
}

/// A translator's or dictionary's failure, said in a line.
String failureText(
  BuildContext context,
  TranslateFailure f, {
  required String name,
  required String pair,
  required String target,
}) {
  final l10n = context.l10n;
  final detail = f.detail.isEmpty ? '' : ' (${f.detail})';
  return switch (f.kind) {
    'key' => l10n.book_lookup_needs_key(name),
    'auth' => l10n.book_lookup_key_refused(name, detail),
    'quota' => l10n.book_lookup_quota(name, detail),
    'network' => l10n.book_lookup_cannot_reach(name),
    'timeout' => l10n.book_lookup_timeout(name),
    'download' => l10n.book_lookup_needs_download(pair),
    'unsupported' => l10n.book_lookup_cannot_translate(name, pair),
    'same' => l10n.book_lookup_same(target),
    _ => l10n.book_lookup_translate_error(name, detail),
  };
}
