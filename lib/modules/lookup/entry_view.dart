import 'package:collection/collection.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/tappable_text.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// [n] is the row's number among its word's [total].
typedef _Row = ({FormOf? of, int n, int total, List<int> senses});

/// [fromBook] when it is the book's text, which can be saved.
typedef LookUpWord = void Function(String word, {required bool fromBook});

/// As far as it shows before More, or all of it.
class EntryView extends StatelessWidget {
  const EntryView(
    this.entry, {
    super.key,
    required this.term,
    required this.lookup,
    required this.match,
    required this.phrase,
    required this.dictionaryName,
    required this.expanded,
    required this.withSentence,
    required this.onMore,
    required this.onLookUp,
    required this.onRetry,
  });

  final WordEntry entry;
  final String term;
  final WordLookup lookup;

  /// The sense the sentence uses; it arrives late, and is marked in place.
  final int? match;
  final Future<PhraseEntry?> phrase;
  final String Function(String id) dictionaryName;
  final bool expanded;

  /// Two senses show at first with a sentence, else three.
  final bool withSentence;

  /// Null where all of the entry always shows.
  final VoidCallback? onMore;
  final LookUpWord onLookUp;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mark = match;
    final rows = _rowsOf(entry.senses);
    final limit = withSentence ? 2 : 3;
    final hasOwn = entry.senses.any((s) => s.of == null);
    // Each word's rows are cut on their own, so a base word shows without More.
    final shown = <_Row>[];
    for (final group in groupBy(
      rows,
      (row) => entry.senses[row.first].of,
    ).entries) {
      final most = group.key != null && hasOwn ? 2 : limit;
      // The one its sentence uses is among them, in place of the last.
      final further = group.value.skip(most).any((row) => row.contains(mark));
      shown.addAll([
        for (final (n, row) in group.value.indexed)
          if (expanded || n < most - (further ? 1 : 0) || row.contains(mark))
            (of: group.key, n: n, total: group.value.length, senses: row),
      ]);
    }
    // Named over everything: the first sense's word, or the whole entry's.
    final base = entry.base;
    final top =
        entry.senses.firstOrNull?.of ??
        (base != null && entry.senses.every((s) => s.of == null)
            ? (base: base, form: entry.form)
            : null);
    final blurb = entry.blurb?.split('\n\n') ?? const <String>[];
    // What there is besides, named by the most of it.
    final more = shown.length < rows.length
        ? l10n.book_lookup_all_senses(rows.length)
        : entry.senses.any((s) => s.example != null)
        ? l10n.book_lookup_examples
        : entry.english.join().length > 80 ||
              blurb.length > 1 ||
              entry.synonyms.isNotEmpty ||
              entry.sections.isNotEmpty
        ? l10n.book_lookup_more
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?_standInNote(context, entry),
        if (top != null) ?_formNote(context, top),
        _PhraseChip(phrase: phrase, onLookUp: onLookUp),
        if (blurb.isNotEmpty) _paragraph(context, blurb.first),
        if (entry.sections.isNotEmpty)
          for (final s in entry.sections) _appleSection(context, s)
        else
          ..._senses(context, entry, shown, mark),
        if (entry.english.isNotEmpty) _english(context, entry.english),
        if (expanded)
          for (final p in blurb.skip(1)) _paragraph(context, p, faint: true),
        if (expanded && entry.synonyms.isNotEmpty)
          _paragraph(
            context,
            l10n.book_lookup_similar(entry.synonyms.join(', ')),
            faint: true,
          ),
        if (onMore case final onTap?)
          if (expanded)
            LookupMore(l10n.book_lookup_less, open: true, onTap: onTap)
          else if (more != null)
            LookupMore(more, open: false, onTap: onTap),
      ],
    );
  }

  Widget? _standInNote(BuildContext context, WordEntry entry) {
    final first = lookup.answers[entry.instead];
    if (first == null) return null;
    final l10n = context.l10n;
    final from = dictionaryName(entry.source);
    final error = first.error;
    if (error == null) {
      return LookupNote(
        l10n.book_lookup_not_in(dictionaryName(first.id), from),
      );
    }
    return LookupNote(
      l10n.book_lookup_from(
        dictionaryFailureText(context, first.error, dictionaryName(first.id)),
        from,
      ),
      action: l10n.retry,
      onAction: onRetry,
    );
  }

  Widget? _formNote(BuildContext context, FormOf of) {
    final base = of.base;
    if (base.toLowerCase() == term.toLowerCase()) return null;
    final l10n = context.l10n;
    final kinds = [
      for (final c in of.form.split('').toSet())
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

  /// Each sense with English on a row of its own, Chinese-only ones of a part
  /// of speech together; the row with [first] comes first.
  static List<List<int>> _rowsOf(List<DictSense> senses) {
    final rows = <List<int>>[];
    for (final (i, s) in senses.indexed) {
      final last = rows.lastOrNull;
      if (last != null &&
          senses[last.last].of == s.of &&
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

  List<Widget> _senses(
    BuildContext context,
    WordEntry entry,
    List<_Row> rows,
    int? mark,
  ) {
    final senses = entry.senses;
    final bilingual = entry.bilingual;
    final theme = Theme.of(context);
    final faint = context.shiori.color.fgMuted;
    final partStyle = theme.textTheme.bodyMedium?.copyWith(
      color: faint,
      fontWeight: FontWeight.w600,
    );
    // One column wide enough for the biggest number, so senses line up.
    final numbered = rows.any((r) => r.total > 1);
    final numbers = MediaQuery.textScalerOf(context)
        .scale(rows.any((r) => r.total > 9) ? 24 : 18);
    return [
      for (final (at, (:of, :n, :total, senses: row)) in rows.indexed) ...[
        if (of != null && at > 0 && rows[at - 1].of != of)
          ?_formNote(context, of),
        _marked(
          context,
          row.contains(mark),
          InOwnDirection(
            '${senses[row.first].meaning} ${senses[row.first].definition}',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (numbered)
                  SizedBox(
                    width: numbers,
                    child: total < 2
                        ? null
                        : Text(
                            '${n + 1}',
                            style: theme.textTheme.bodyLarge?.copyWith(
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
                                      ? const TextStyle(
                                          fontWeight: FontWeight.w700,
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
                              ? theme.textTheme.bodyMedium?.copyWith(
                                  color: faint,
                                )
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
        ),
      ],
    ];
  }

  /// The ground reaches past the text, so the words stay in line with the
  /// others.
  Widget _marked(BuildContext context, bool here, Widget sense) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -8,
          right: -8,
          top: -3,
          bottom: -3,
          child: AnimatedContainer(
            duration: ShioriMotion.of(context, ShioriMotion.standard),
            decoration: BoxDecoration(
              color: context.shiori.color.ink2.withValues(alpha: here ? 1 : 0),
              borderRadius: BorderRadius.circular(ShioriShape.card),
            ),
          ),
        ),
        Semantics(
          label: here ? context.l10n.book_lookup_in_sentence : null,
          child: sense,
        ),
      ],
    ),
  );

  /// Longer ones, as an own dictionary's tags, take a line of their own.
  static bool _partInline(DictSense s) =>
      s.guide.isEmpty &&
      s.level.isEmpty &&
      s.part.length <= 12 &&
      s.definition.isNotEmpty;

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
      child: InOwnDirection(
        english.first,
        child: TappableText(
          english.join('  ·  '),
          maxLines: expanded ? null : 2,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          onWord: (w) => onLookUp(w, fromBook: false),
        ),
      ),
    );
  }

  Widget _paragraph(BuildContext context, String text, {bool faint = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InOwnDirection(
        text,
        child: TappableText(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: faint ? theme.colorScheme.onSurfaceVariant : null,
          ),
          onWord: (w) => onLookUp(w, fromBook: false),
        ),
      ),
    );
  }

  Widget _appleSection(BuildContext context, AppleSection s) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InOwnDirection(
        s.runs.map((r) => r.text).join(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (s.name.isNotEmpty)
              Text(
                s.name,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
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
      ),
    );
  }
}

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
      final text = Theme.of(context).textTheme;
      final c = context.shiori.color;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          label: context.l10n.book_lookup_phrase(p.entry.base ?? p.phrase),
          excludeSemantics: true,
          onTap: () => onLookUp(p.phrase, fromBook: true),
          // Its ground reaches past the text, as a marked sense's does.
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -8,
                right: -8,
                top: 0,
                bottom: 0,
                child: Material(
                  color: c.ink2,
                  borderRadius: BorderRadius.circular(ShioriShape.card),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onLookUp(p.phrase, fromBook: true),
                  ),
                ),
              ),
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Text(
                        p.entry.base ?? p.phrase,
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          gloss,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(color: c.fgMuted),
                        ),
                      ),
                      Icon(
                        Symbols.chevron_right_rounded,
                        size: context.shiori.scaled(20),
                        color: c.fgMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
