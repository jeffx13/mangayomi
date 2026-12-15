// The lookup card's translation side: the selection translated by the
// translator chosen (a word with its translations by part of speech, the
// one its sentence uses first), then its whole sentence with the word's
// translation marked, then what it means there; or a passage and its
// translation. A failure says which translator and why, with Retry and
// another translator to try.
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_dictionary_view.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// The translation side of the card.
class LookupTranslationView extends StatelessWidget {
  const LookupTranslationView({
    super.key,
    required this.text,
    required this.short,
    required this.sentenceText,
    required this.word,
    required this.sentence,
    required this.here,
    required this.translator,
    required this.translatorName,
    required this.fallback,
    required this.target,
    required this.expanded,
    required this.scroll,
    required this.footer,
    required this.onRetry,
    required this.onSecond,
    required this.onTry,
  });

  /// What was selected.
  final String text;

  /// Whether it is a word or phrase, rather than a passage.
  final bool short;

  /// The sentence the word is in; empty for a passage.
  final String sentenceText;
  final Future<Translated> word;
  final Future<Translated>? sentence;
  final Future<String?> here;
  final String translator;
  final String Function(String id) translatorName;

  /// Another translator to offer when this one fails.
  final String? fallback;
  final String target;
  final bool expanded;
  final Widget Function(Widget child) scroll;
  final Widget Function({bool more}) footer;
  final VoidCallback onRetry;

  /// Picks where text in the [target] language goes.
  final VoidCallback onSecond;
  final ValueChanged<String> onTry;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(child: scroll(short ? _word(context) : _passage(context))),
      footer(more: short ? sentence != null : text.length > 160),
    ],
  );

  Widget _word(BuildContext context) => FutureBuilder<Translated>(
    future: word,
    builder: (context, w) {
      if (w.connectionState != ConnectionState.done) {
        return const LookupSkeleton();
      }
      return FutureBuilder<Translated>(
        future: sentence,
        builder: (context, s) {
          final t = w.data;
          final st = s.data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (t != null)
                _candidates(context, t, st?.text ?? '')
              else
                _failure(context, w.error),
              // A translator that failed the word fails the sentence too:
              // said once.
              if (sentence != null && (t != null || st != null))
                _inSentence(context, s, t),
              _hereLine(context),
            ],
          );
        },
      );
    },
  );

  /// The word's translation, the one its sentence uses first, and its
  /// translations by part of speech.
  Widget _candidates(BuildContext context, Translated t, String inSentence) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final faint = scheme.onSurfaceVariant;
    final parts = sentenceFirst(t.parts, inSentence);
    final best = parts.firstOrNull?.terms.firstOrNull?.term;
    final main = best != null && inSentence.contains(best) ? best : t.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            main,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          // The reading is the translator's own answer's: not for another.
          if (t.reading case final r? when r != main && main == t.text)
            Text(r, style: theme.textTheme.bodySmall?.copyWith(color: faint)),
          for (final p in parts)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text.rich(
                TextSpan(
                  children: [
                    if (p.part.isNotEmpty)
                      TextSpan(
                        text: '${shortPart(p.part)} ',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    for (final (i, c)
                        in p.terms.take(expanded ? 8 : 4).indexed) ...[
                      if (i > 0) const TextSpan(text: '；'),
                      TextSpan(text: c.term),
                      if (expanded && c.back.isNotEmpty)
                        TextSpan(
                          text: ' (${c.back.take(3).join(', ')})',
                          style: TextStyle(color: faint),
                        ),
                    ],
                  ],
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }

  /// "In this sentence": the sentence translated, the word's part marked.
  Widget _inSentence(
    BuildContext context,
    AsyncSnapshot<Translated> s,
    Translated? word,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final faint = scheme.onSurfaceVariant;
    final Widget body;
    if (s.connectionState != ConnectionState.done) {
      body = const LookupSkeleton();
    } else if (s.data case final t?) {
      final at = findTranslation(
        t.text,
        word?.parts ?? const [],
        words: [t.word, word?.word, word?.text],
      );
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText.rich(
            TextSpan(
              children: at == null
                  ? [TextSpan(text: t.text)]
                  : [
                      TextSpan(text: t.text.substring(0, at.$1)),
                      TextSpan(
                        text: t.text.substring(at.$1, at.$2),
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: t.text.substring(at.$2)),
                    ],
            ),
            style: theme.textTheme.bodyMedium,
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                sentenceText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: faint,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      );
    } else {
      body = _failure(context, s.error);
    }
    return Container(
      margin: const EdgeInsets.only(top: 2, bottom: 8),
      padding: const EdgeInsetsDirectional.only(start: 10),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: faint.withValues(alpha: 0.35), width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.book_lookup_in_sentence,
            style: theme.textTheme.labelSmall?.copyWith(color: faint),
          ),
          body,
        ],
      ),
    );
  }

  /// What the word means in its sentence, from an on-device or the
  /// reader's model.
  Widget _hereLine(BuildContext context) => FutureBuilder<String?>(
    future: here,
    builder: (context, r) {
      final text = r.data;
      if (text == null) return const SizedBox.shrink();
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 2, end: 6),
              child: Icon(
                Symbols.auto_awesome_rounded,
                fill: 1,
                size: 15,
                color: theme.colorScheme.primary,
                semanticLabel: context.l10n.book_lookup_apple_model,
              ),
            ),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );
    },
  );

  /// A passage: its text, then its translation.
  Widget _passage(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            text,
            maxLines: expanded ? null : 3,
            overflow: expanded ? null : TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        FutureBuilder<Translated>(
          future: word,
          builder: (context, r) {
            if (r.connectionState != ConnectionState.done) {
              return const LookupSkeleton();
            }
            final t = r.data;
            if (t == null) return _failure(context, r.error);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(t.text, style: theme.textTheme.bodyLarge),
                if (t.reading case final reading?)
                  Text(
                    reading,
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// Why there is no translation, with what can be done: Retry, another
  /// translator, or Apple's download.
  Widget _failure(BuildContext context, Object? error) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final f = error is TranslateFailure
        ? error
        : failureOf(translator, error ?? 'no answer');
    final pair =
        '${languageName(f.source.isEmpty ? 'en' : f.source)} → ${languageName(target)}';
    final line = failureText(
      context,
      f,
      name: translatorName(f.by),
      pair: pair,
      target: languageName(target),
    );
    // Flush with the line above.
    final small = TextButton.styleFrom(
      minimumSize: Size.square(context.shiori.density.minTarget),
      padding: EdgeInsets.zero,
    );
    final other = fallback;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            line,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (f.kind == 'same')
            TextButton(
              style: small,
              onPressed: onSecond,
              child: Text(l10n.book_second_language),
            )
          else
            Wrap(
              spacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (f.kind == 'download')
                  FilledButton.tonalIcon(
                    icon: const Icon(Symbols.download_rounded, size: 18),
                    label: Text(l10n.book_lookup_download),
                    onPressed: () async {
                      final ready = await lookupChannel<bool>('download', {
                        'source': f.source,
                        'target': target,
                        'title': l10n.book_lookup_downloading(pair),
                      });
                      if (ready == true) onRetry();
                    },
                  )
                else if (f.kind != 'key' && f.kind != 'unsupported')
                  TextButton(
                    style: small,
                    onPressed: onRetry,
                    child: Text(l10n.retry),
                  ),
                if (other != null && other != f.by)
                  TextButton(
                    style: small,
                    onPressed: () => onTry(other),
                    child: Text(l10n.book_lookup_try(translatorName(other))),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
