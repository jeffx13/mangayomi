import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_translate.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:material_ui/material_ui.dart';

/// [text] by the translator chosen for words. Throws what [passageFailure]
/// puts in words.
Future<String> translatePassage(
  WidgetRef ref,
  String text, {
  required String language,
  required String target,
}) async {
  final o = ref.read(bookReaderOptionsProvider);
  final translated = await translateWith(
    o.translator,
    text,
    lang: language,
    target: target,
    o: o,
  );
  return translated.text;
}

/// Why [translatePassage] failed, or null where it was something else.
String? passageFailure(
  BuildContext context,
  WidgetRef ref,
  Object error, {
  required String language,
  required String target,
}) {
  if (error is! TranslateFailure) return null;
  final o = ref.read(bookReaderOptionsProvider);
  return failureText(
    context,
    error,
    name: translatorLabel(context, o.translator, o),
    pair: '${languageName(language)} → ${languageName(target)}',
    target: languageName(target),
  );
}
