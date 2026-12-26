import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/ai_translator.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_limit.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/widgets/count_down.dart';
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

class LookupTranslationView extends StatelessWidget {
  const LookupTranslationView({
    super.key,
    required this.text,
    required this.short,
    required this.sentenceText,
    required this.word,
    required this.sentence,
    required this.here,
    required this.explainable,
    required this.onExplain,
    required this.translator,
    required this.translatorName,
    required this.fallback,
    required this.target,
    required this.expanded,
    required this.scroll,
    required this.onMore,
    required this.onRetry,
    required this.onGoOn,
    required this.onSecond,
    required this.onTry,
    required this.onOtherModel,
    required this.onOtherTranslator,
  });

  final String text;

  /// A word or phrase, rather than a passage.
  final bool short;

  /// Empty for a passage.
  final String sentenceText;
  final Future<Translated> word;
  final Future<Translated>? sentence;

  /// Null until asked for.
  final Future<String?>? here;

  /// Whether a line offers to ask.
  final Future<bool> explainable;
  final VoidCallback onExplain;
  final String translator;
  final String Function(String id) translatorName;

  /// Offered when this one fails.
  final String? fallback;
  final String target;
  final bool expanded;
  final Widget Function(Widget child) scroll;

  /// Null where all of the text always shows.
  final VoidCallback? onMore;
  final VoidCallback onRetry;

  /// Asks again once a limit has passed; null once that was done often enough.
  final VoidCallback? onGoOn;

  /// Picks where text in the [target] language goes.
  final VoidCallback onSecond;
  final ValueChanged<String> onTry;
  final ValueChanged<String> onOtherModel;

  /// Lists them at the button.
  final void Function(BuildContext button) onOtherTranslator;

  @override
  Widget build(BuildContext context) =>
      scroll(short ? _word(context) : _passage(context));

  Widget _more(BuildContext context) => switch (onMore) {
    null => const SizedBox.shrink(),
    final onTap => LookupMore(
      expanded ? context.l10n.book_lookup_less : context.l10n.book_lookup_more,
      open: expanded,
      onTap: onTap,
    ),
  };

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
              // A translator that failed the word fails the sentence too: said
              // once.
              if (sentence != null && (t != null || st != null))
                _inSentence(context, s, t),
              _hereLine(context),
              if (t != null && (sentence != null || t.parts.isNotEmpty))
                _more(context),
            ],
          );
        },
      );
    },
  );

  Widget _candidates(BuildContext context, Translated t, String inSentence) {
    final theme = Theme.of(context);
    final faint = theme.colorScheme.onSurfaceVariant;
    final parts = sentenceFirst(t.parts, inSentence);
    final best = parts.firstOrNull?.terms.firstOrNull?.term;
    final main = best != null && inSentence.contains(best) ? best : t.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InOwnDirection(
            main,
            child: SelectableText(
              main,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // The reading is the translator's own answer's: not for another.
          if (t.reading case final r? when r != main && main == t.text)
            Text(r, style: theme.textTheme.bodySmall?.copyWith(color: faint)),
          for (final p in parts)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: InOwnDirection(
                p.terms.firstOrNull?.term ?? '',
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (p.part.isNotEmpty)
                        TextSpan(
                          text: '${shortPart(p.part)} ',
                          style: TextStyle(
                            color: faint,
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
            ),
        ],
      ),
    );
  }

  Widget _inSentence(
    BuildContext context,
    AsyncSnapshot<Translated> s,
    Translated? word,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final faint = theme.colorScheme.onSurfaceVariant;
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
          InOwnDirection(
            t.text,
            child: SelectableText.rich(
              TextSpan(
                children: at == null
                    ? [TextSpan(text: t.text)]
                    : [
                        TextSpan(text: t.text.substring(0, at.$1)),
                        TextSpan(
                          text: t.text.substring(at.$1, at.$2),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: t.text.substring(at.$2)),
                      ],
              ),
              style: theme.textTheme.bodyLarge,
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: InOwnDirection(
                sentenceText,
                child: Text(
                  sentenceText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: faint,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
        ],
      );
    } else {
      body = _failure(context, s.error);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.book_lookup_in_sentence,
            style: theme.textTheme.labelSmall?.copyWith(color: faint),
          ),
          const SizedBox(height: 2),
          body,
        ],
      ),
    );
  }

  Widget _hereLine(BuildContext context) => FutureBuilder<String?>(
    future: here,
    builder: (context, r) {
      if (r.connectionState == ConnectionState.waiting) {
        return const LookupSkeleton();
      }
      final text = r.data;
      if (text == null) {
        return _askHere(context, asked: here != null, why: r.error);
      }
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
                color: theme.colorScheme.onSurfaceVariant,
                semanticLabel: context.l10n.ask_ai,
              ),
            ),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );
    },
  );

  Widget _askHere(BuildContext context, {required bool asked, Object? why}) =>
      FutureBuilder<bool>(
        future: explainable,
        builder: (context, can) {
          if (can.data != true) return const SizedBox.shrink();
          final theme = Theme.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: Size.square(lookupRowHeight(context)),
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerStart,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(
                  Symbols.auto_awesome_rounded,
                  size: context.shiori.scaled(18),
                ),
                label: Text(context.l10n.book_lookup_ask_meaning),
                onPressed: onExplain,
              ),
              if (asked)
                Text(
                  why is TranslateFailure
                      ? _why(context, why)
                      : context.l10n.book_lookup_no_reply,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          );
        },
      );

  /// The whole passage shows on asking: the card's title has its start.
  Widget _passage(BuildContext context) {
    final theme = Theme.of(context);
    final faint = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<Translated>(
          future: word,
          builder: (context, r) {
            if (r.connectionState != ConnectionState.done) {
              return const LookupSkeleton.text();
            }
            final t = r.data;
            if (t == null) return _failure(context, r.error);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InOwnDirection(
                  t.text,
                  child: SelectableText(
                    t.text,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                if (t.reading case final reading?)
                  Text(
                    reading,
                    style: theme.textTheme.bodySmall?.copyWith(color: faint),
                  ),
              ],
            );
          },
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: InOwnDirection(
              text,
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: faint,
                  // Chinese has no italics.
                  fontStyle: hasCjk(text) ? null : FontStyle.italic,
                ),
              ),
            ),
          ),
        if (text.length > 80) _more(context),
      ],
    );
  }

  String _why(BuildContext context, TranslateFailure f) => failureText(
    context,
    f,
    name: translatorName(f.by),
    pair: _pair(f),
    target: languageName(target),
  );

  String _pair(TranslateFailure f) =>
      '${languageName(f.source.isEmpty ? 'en' : f.source)} → ${languageName(target)}';

  Widget _failure(BuildContext context, Object? error) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final f = error is TranslateFailure
        ? error
        : failureOf(translator, error ?? 'no answer');
    if (f is AiTranslateFailure && f.why.kind == 'limit') {
      return _limit(context, f);
    }
    final line = _why(context, f);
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
            Padding(
              padding: const EdgeInsets.only(top: ShioriSpace.s8),
              child: ShioriButton.secondary(
                label: l10n.book_second_language,
                onPressed: onSecond,
              ),
            )
          else
            Wrap(
              spacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (f.kind == 'download')
                  ShioriButton.secondary(
                    icon: Symbols.download_rounded,
                    label: l10n.book_lookup_download,
                    onPressed: () async {
                      final ready = await lookupChannel<bool>('download', {
                        'source': f.source,
                        'target': target,
                        'title': l10n.book_lookup_downloading(_pair(f)),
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

  Widget _limit(BuildContext context, AiTranslateFailure f) {
    final l10n = context.l10n;
    Widget view(int seconds) => LookupLimit(
      f.why,
      service: f.service,
      seconds: seconds,
      ways: [
        ShioriButton.secondary(
          label: l10n.ask_other_model,
          onPressed: () => onOtherModel(f.service),
        ),
        Builder(
          builder: (button) => ShioriButton.quiet(
            label: l10n.ask_other_translator,
            onPressed: () => onOtherTranslator(button),
          ),
        ),
      ],
    );
    return switch ((f.resumes, onGoOn)) {
      (final until?, final goOn?) => CountDown(
        key: ValueKey(until),
        until: until,
        onDone: goOn,
        builder: (_, seconds) => view(math.max(1, seconds)),
      ),
      _ => view(0),
    };
  }
}
