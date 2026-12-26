import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/paragraph_translations.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The word card over a page that is a picture, in the app's own colors.
class PageLookupCard extends StatelessWidget {
  const PageLookupCard({
    super.key,
    required this.lookup,
    required this.onClose,
  });

  final BookLookup lookup;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    return BookLookupCard(
      lookup: lookup,
      colors: BookTheme(
        'app',
        c.ink0,
        c.fg,
        c.accentInk,
        dark: Theme.of(context).brightness == Brightness.dark,
      ),
      onClose: onClose,
    );
  }
}

/// Who translates, and into what: a translation kept is that of both.
String pageTranslator(WidgetRef ref) {
  final o = ref.read(bookReaderOptionsProvider);
  return '${o.translator}|${translateTarget(o)}';
}

/// Who translates a page's texts; a test puts its own in place.
final translatePageProvider = Provider((ref) => translateParagraphLines);

/// A page's [texts] by the translator chosen for words, in one request where
/// the service takes them so.
Future<({Map<String, String> done, TranslateFailure? failure})>
translatePageTexts(WidgetRef ref, List<String> texts, {required String lang}) {
  final o = ref.read(bookReaderOptionsProvider);
  return ref.read(translatePageProvider)(
    texts,
    by: o.translator,
    lang: lang,
    target: translateTarget(o),
    o: o,
  );
}

/// [failure] in words, naming who failed.
String pageTranslationFailure(
  BuildContext context,
  WidgetRef ref,
  TranslateFailure failure, {
  required String lang,
}) {
  final o = ref.read(bookReaderOptionsProvider);
  final from = failure.source.isNotEmpty ? failure.source : lang;
  final target = languageName(translateTarget(o));
  return failureText(
    context,
    failure,
    name: translatorLabel(context, failure.by, o),
    pair: '${languageName(from.isEmpty ? 'en' : from)} → $target',
    target: target,
  );
}
