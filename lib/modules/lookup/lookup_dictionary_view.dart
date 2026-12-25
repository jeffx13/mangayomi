import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/lookup/entry_view.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/no_entry_view.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class LookupDictionaryView extends StatelessWidget {
  const LookupDictionaryView({
    super.key,
    required this.term,
    required this.parts,
    required this.lookup,
    required this.shown,
    required this.match,
    required this.phrase,
    required this.translation,
    required this.dictionaryName,
    required this.translatorName,
    required this.expanded,
    required this.withSentence,
    required this.scroll,
    required this.onMore,
    required this.onLookUp,
    required this.onRetry,
    required this.onDictionaries,
  });

  final String term;

  /// Words to look up instead when there is no entry.
  final List<String> parts;
  final WordLookup lookup;

  /// Null for the first that answers.
  final String? shown;

  /// The sense the sentence uses; it arrives late, and is marked in place.
  final int? match;
  final Future<PhraseEntry?> phrase;

  /// Asked for only when no dictionary has an entry.
  final Future<Translated> Function() translation;
  final String Function(String id) dictionaryName;
  final String translatorName;
  final bool expanded;

  /// Two senses show at first with a sentence, else three.
  final bool withSentence;
  final Widget Function(Widget child) scroll;

  final VoidCallback onMore;
  final LookUpWord onLookUp;
  final VoidCallback onRetry;

  final VoidCallback onDictionaries;

  @override
  Widget build(BuildContext context) => FutureBuilder<DictionaryAnswer?>(
    // Another dictionary starts over, not with the last one's entry.
    key: ValueKey(shown),
    future: shown == null ? lookup.best : lookup.ask(shown!),
    initialData: shown == null ? lookup.found : lookup.answers[shown],
    builder: (context, r) {
      final answer = r.data;
      if (answer == null) {
        return scroll(
          r.connectionState == ConnectionState.done
              ? _noneOn(context)
              : const LookupSkeleton(bilingual: true),
        );
      }
      final entry = answer.entry;
      if (entry != null) {
        return scroll(
          EntryView(
            entry,
            term: term,
            lookup: lookup,
            match: match,
            phrase: phrase,
            dictionaryName: dictionaryName,
            expanded: expanded,
            withSentence: withSentence,
            onMore: onMore,
            onLookUp: onLookUp,
            onRetry: onRetry,
          ),
        );
      }
      if (answer.error case OfflineMissing(:final files)) {
        return scroll(_OfflineDownload(files: files, onDone: onRetry));
      }
      return scroll(
        shown == null
            ? NoEntryView(
                term: term,
                parts: parts,
                lookup: lookup,
                translation: translation,
                dictionaryName: dictionaryName,
                translatorName: translatorName,
                onLookUp: onLookUp,
                onRetry: onRetry,
              )
            : NotInView(
                answer,
                term: term,
                dictionaryName: dictionaryName,
                onLookUp: onLookUp,
                onRetry: onRetry,
              ),
      );
    },
  );

  Widget _noneOn(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(context.l10n.book_lookup_none_on),
      TextButton.icon(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        icon: const Icon(Symbols.tune_rounded, size: 18),
        label: Text(context.l10n.book_dictionaries),
        onPressed: onDictionaries,
      ),
    ],
  );
}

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
            ShioriButton.secondary(
              icon: Symbols.download_rounded,
              label: l10n.book_offline_download(
                files.downloadBytes.formattedFileSize(),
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
