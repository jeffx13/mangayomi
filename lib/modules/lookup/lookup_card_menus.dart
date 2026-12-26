// The lists that open at the card's pills and More button, and what picks do.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/card_asks.dart';
import 'package:mangayomi/modules/lookup/dictionaries_screen.dart';
import 'package:mangayomi/modules/lookup/lookup_session.dart';
import 'package:mangayomi/modules/lookup/translator_sheet.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_menu.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Picks that are no dictionary, translator or service.
const cardWeb = ':web', cardMore = ':more', cardFind = ':find';

/// The card opens the sheet, and sees to what it changed.
typedef OpenOverCard = Future<void> Function(Future<void> Function() sheet);

Future<void> searchGoogle(String query) => launchUrl(
  Uri.https('www.google.com', '/search', {'q': query}),
  mode: LaunchMode.externalApplication,
);

Future<void> pickCardDictionary(
  BuildContext pill,
  LookupSession session,
) async {
  final s = session.subject;
  final lookup = session.entries.lookup;
  final group = dictionaryGroup(s.lang, s.term);
  if (lookup.ids.isEmpty) return openDictionaries(pill, group);
  unawaited(lookup.askRest());
  final picked = await _dictionaryMenu(pill, lookup, () => session.dictionary);
  if (picked == null || session.closed) return;
  if (picked == cardWeb) {
    final now = session.subject;
    return searchGoogle(now.short ? now.term : now.text);
  }
  if (picked != cardMore) return session.pick(picked);
  if (pill.mounted) await openDictionaries(pill, group);
}

/// One that isn't ready is set up first.
Future<void> pickCardTranslator(
  BuildContext pill,
  WidgetRef ref,
  LookupSession session,
  OpenOverCard open,
) async {
  final o = ref.read(bookReaderOptionsProvider);
  final picked = await _translatorMenu(
    pill,
    o,
    () => session.translations.translator,
  );
  if (session.closed ||
      picked == null ||
      picked == session.translations.translator) {
    return;
  }
  if (picked != cardMore && translatorReady(picked, o)) {
    // Back to the one chosen, after another was tried in its place.
    if (picked == o.translator) session.tryTranslator(null);
    return ref
        .read(bookReaderOptionsProvider.notifier)
        .set((o) => o.translator = picked);
  }
  if (pill.mounted) await open(() => pickTranslator(pill, ref));
}

/// Another one asks the last question again under its answer.
Future<void> pickCardService(
  BuildContext pill,
  WidgetRef ref,
  CardAsks asks,
  OpenOverCard open,
) async {
  final picked = await _serviceMenu(
    pill,
    ref.read(bookReaderOptionsProvider),
    on: () => asks.service,
    device: asks.device,
  );
  if (asks.closed || picked == null || picked == asks.service) return;
  if (picked != cardMore) {
    return ref
        .read(bookReaderOptionsProvider.notifier)
        .set((o) => useAskService(o, picked));
  }
  if (pill.mounted) await open(() => showAskSettings(pill));
}

Future<String?> _dictionaryMenu(
  BuildContext pill,
  WordLookup lookup,
  String? Function() on,
) {
  final l10n = pill.l10n;
  // Named now: the pill may be gone by the time an answer redraws the list.
  final names = {for (final id in lookup.ids) id: dictionaryLabel(pill, id)};
  return showLookupMenu(
    pill,
    changes: lookup.changed,
    () => [
      for (final id in lookup.ids)
        switch (lookup.answers[id]) {
          null => LookupChoice(id, names[id]!, busy: true, on: id == on()),
          final a => LookupChoice(
            id,
            names[id]!,
            note: a.entry != null || a.error is OfflineMissing
                ? ''
                : a.error == null
                ? l10n.book_lookup_has_none
                : l10n.book_lookup_no_reply,
            sign: a.error is OfflineMissing ? Symbols.download_rounded : null,
            on: id == on(),
            dim: a.entry == null && a.error is! OfflineMissing,
          ),
        },
      null,
      LookupChoice(
        cardWeb,
        l10n.book_lookup_google,
        icon: Symbols.search_rounded,
      ),
      LookupChoice(
        cardMore,
        l10n.book_lookup_arrange,
        icon: Symbols.tune_rounded,
      ),
    ],
  );
}

Future<String?> _translatorMenu(
  BuildContext pill,
  BookReaderOptions o,
  String Function() on,
) {
  final l10n = pill.l10n;
  final service = askServiceId(o);
  return showLookupMenu(
    pill,
    () => [
      for (final id in translators)
        if (availableHere(id))
          LookupChoice(
            id,
            id == 'ai' && service.isNotEmpty
                ? askServiceName(pill, service)
                : translatorLabel(pill, id, o),
            about: switch (id) {
              'apple' => l10n.book_lookup_on_device,
              'ai' when service.isNotEmpty => l10n.ask_ai,
              _ => '',
            },
            note: translatorReady(id, o) ? '' : l10n.book_lookup_wants_key,
            on: id == on(),
            dim: !translatorReady(id, o),
          ),
      null,
      LookupChoice(
        cardMore,
        l10n.book_lookup_keys_languages,
        icon: Symbols.tune_rounded,
      ),
    ],
  );
}

Future<String?> _serviceMenu(
  BuildContext pill,
  BookReaderOptions o, {
  required String Function() on,
  required String device,
}) {
  final l10n = pill.l10n;
  final ready = askServicesReady(o, device);
  return showLookupMenu(
    pill,
    () => [
      for (final id in {...ready, on()})
        LookupChoice(
          id,
          askServiceName(pill, id),
          about: id == deviceService
              ? l10n.book_lookup_on_device
              : askConfig(o, id)?.modelName ?? '',
          note: ready.contains(id) ? '' : l10n.book_lookup_wants_key,
          on: id == on(),
          dim: !ready.contains(id),
        ),
      null,
      LookupChoice(
        cardMore,
        l10n.ask_add_or_change,
        icon: Symbols.tune_rounded,
      ),
    ],
  );
}

/// [find] adds the book's search to [search]'s; Ask AI's side also picks the
/// answers' language, `app` or `book`.
Future<String?> moreMenu(
  BuildContext button, {
  required bool search,
  required bool find,
  // Null on a page, where the card has no edge to move to.
  required bool? top,
  ({String app, String book, bool inBook})? answers,
}) {
  final l10n = button.l10n;
  String answer(String language) =>
      '${l10n.ask_answer_in}: ${languageName(language)}';
  return showLookupMenu(
    button,
    () => [
      if (search) ...[
        if (find)
          LookupChoice(
            cardFind,
            l10n.book_lookup_find,
            icon: Symbols.find_in_page_rounded,
          ),
        LookupChoice(
          cardWeb,
          l10n.book_lookup_google,
          icon: Symbols.search_rounded,
        ),
      ],
      if (top != null)
        LookupChoice(
          cardMore,
          top ? l10n.book_lookup_to_bottom : l10n.book_lookup_to_top,
          icon: top
              ? Symbols.vertical_align_bottom_rounded
              : Symbols.vertical_align_top_rounded,
        ),
      if (answers != null) ...[
        null,
        LookupChoice('app', answer(answers.app), on: !answers.inBook),
        LookupChoice('book', answer(answers.book), on: answers.inBook),
      ],
    ],
    clear: true,
  );
}
