import 'package:mangayomi/modules/lookup/entry_view.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';

class NoEntryView extends StatelessWidget {
  const NoEntryView({
    super.key,
    required this.term,
    required this.parts,
    required this.lookup,
    required this.translation,
    required this.dictionaryName,
    required this.translatorName,
    required this.onLookUp,
    required this.onRetry,
  });

  final String term;

  /// Words to look up instead.
  final List<String> parts;
  final WordLookup lookup;

  /// Asked for only when there is no entry.
  final Future<Translated> Function() translation;
  final String Function(String id) dictionaryName;
  final String translatorName;
  final LookUpWord onLookUp;
  final VoidCallback onRetry;

  /// The translation comes first, as a name has none in a dictionary.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final faint = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final none = <String>[], failed = <DictionaryAnswer>[];
    for (final id in lookup.ids) {
      final a = lookup.answers[id];
      // An offline one that isn't downloaded was never asked.
      if (a == null || a.error is OfflineMissing) continue;
      a.error == null ? none.add(id) : failed.add(a);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<Translated>(
          future: translation(),
          builder: (context, t) {
            if (t.connectionState != ConnectionState.done) {
              return const LookupSkeleton();
            }
            final text = t.data?.text ?? '';
            if (text.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InOwnDirection(
                    text,
                    child: SelectableText(
                      text,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  Text(
                    translatorName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        if (none.isNotEmpty)
          Text(
            failed.isEmpty && none.length > 1
                ? l10n.book_lookup_no_entry(term)
                : l10n.book_lookup_no_entry_in(
                    term,
                    _names(context, dictionaryName, none),
                  ),
            style: faint,
          ),
        _DidYouMean(lookup.suggestions, onLookUp: onLookUp),
        if (parts.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l10n.book_lookup_try_part, style: faint),
          _Words(parts, fromBook: true, onLookUp: onLookUp),
        ],
        if (failed.isNotEmpty)
          LookupNote(
            // Why, where one alone failed or the first and all others did.
            failed.length == 1 || none.isEmpty
                ? dictionaryFailureText(
                    context,
                    failed.first.error,
                    dictionaryName(failed.first.id),
                  )
                : l10n.book_lookup_no_answer(
                    _names(context, dictionaryName, [
                      for (final a in failed) a.id,
                    ]),
                  ),
            action: l10n.retry,
            onAction: onRetry,
          ),
      ],
    );
  }
}

class NotInView extends StatelessWidget {
  const NotInView(
    this.answer, {
    super.key,
    required this.term,
    required this.dictionaryName,
    required this.onLookUp,
    required this.onRetry,
  });

  final DictionaryAnswer answer;
  final String term;
  final String Function(String id) dictionaryName;
  final LookUpWord onLookUp;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (answer.error != null) {
      return LookupNote(
        dictionaryFailureText(context, answer.error, dictionaryName(answer.id)),
        action: l10n.retry,
        onAction: onRetry,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LookupNote(
          l10n.book_lookup_no_entry_in(term, dictionaryName(answer.id)),
        ),
        _DidYouMean(answer.suggestions, onLookUp: onLookUp),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words(this.words, {required this.fromBook, required this.onLookUp});
  final List<String> words;
  final bool fromBook;
  final LookUpWord onLookUp;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Wrap(
      spacing: 8,
      children: [
        for (final w in words)
          LookupChip(w, onTap: () => onLookUp(w, fromBook: fromBook)),
      ],
    ),
  );
}

class _DidYouMean extends StatelessWidget {
  const _DidYouMean(this.spellings, {required this.onLookUp});
  final List<String> spellings;
  final LookUpWord onLookUp;

  @override
  Widget build(BuildContext context) => spellings.isEmpty
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              context.l10n.book_lookup_did_you_mean,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            _Words(spellings, fromBook: false, onLookUp: onLookUp),
          ],
        );
}

String _names(
  BuildContext context,
  String Function(String id) name,
  List<String> ids,
) => ids
    .map(name)
    .join(context.l10n.localeName.startsWith(RegExp('zh|ja')) ? '、' : ', ');
