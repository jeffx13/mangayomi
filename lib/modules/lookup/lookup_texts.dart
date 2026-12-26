import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ai_translator.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:material_ui/material_ui.dart';

/// [short] is the card footer's, where room is tight.
String dictionaryLabel(BuildContext context, String id, {bool short = false}) =>
    switch (id) {
      'youdao' => 'Youdao',
      'bing' => 'Bing',
      'cambridge-zh' =>
        short
            ? context.l10n.book_dictionary_cambridge_zh_short
            : context.l10n.book_dictionary_cambridge_zh,
      'offline' || 'cedict' => context.l10n.book_offline_dictionary,
      'cambridge' => 'Cambridge',
      'oxford' => "Oxford Learner's",
      'longman' => 'Longman',
      'google' => 'Google',
      'vocabulary' => 'Vocabulary.com',
      'apple' => context.l10n.book_ios_dictionary,
      'guifan' => short ? '规范词典' : '现代汉语规范词典',
      'moedict' => '國語辭典',
      'hanying' => '汉英大辞典',
      'baike' => '百度百科',
      'wiktionary' => 'Wiktionary',
      _ => ownDictionaries.byId(id)?.title ?? id,
    };

String dictionaryAbout(BuildContext context, String id) {
  final l10n = context.l10n;
  return switch (id) {
    'youdao' => l10n.book_dictionary_about_youdao,
    'bing' => l10n.book_dictionary_about_bing,
    'cambridge-zh' => l10n.book_dictionary_about_cambridge_zh,
    'offline' => l10n.book_dictionary_about_offline,
    'cambridge' => l10n.book_dictionary_about_cambridge,
    'oxford' => l10n.book_dictionary_about_oxford,
    'longman' => l10n.book_dictionary_about_longman,
    'google' => l10n.book_dictionary_about_google,
    'vocabulary' => l10n.book_dictionary_about_vocabulary,
    'apple' => l10n.book_dictionary_about_apple,
    'guifan' => l10n.book_dictionary_about_guifan,
    'moedict' => l10n.book_dictionary_about_moedict,
    'hanying' => l10n.book_dictionary_about_hanying,
    'cedict' => l10n.book_dictionary_about_cedict,
    'baike' => l10n.book_dictionary_about_baike,
    'wiktionary' => l10n.book_dictionary_about_wiktionary,
    _ => switch (ownDictionaries.byId(id)) {
      null => '',
      final d => l10n.dictionary_own_about(d.bytes.formattedFileSize()),
    },
  };
}

/// An AI model's is the model's name.
String translatorLabel(BuildContext context, String id, BookReaderOptions o) =>
    switch (id) {
      'google' => 'Google Translate',
      'apple' => context.l10n.book_translator_apple,
      'deepl' => 'DeepL',
      'azure' => 'Microsoft Translator',
      'ai' => switch (askConfig(o)?.model ?? '') {
        '' => context.l10n.book_translator_ai,
        final model => model,
      },
      _ => id,
    };

String translatorAbout(BuildContext context, String id) {
  final l10n = context.l10n;
  return switch (id) {
    'google' => l10n.book_translator_about_google,
    'apple' => l10n.book_translator_about_apple,
    'deepl' => l10n.book_translator_about_deepl,
    'azure' => l10n.book_translator_about_azure,
    'ai' => l10n.book_translator_about_ai,
    _ => '',
  };
}

String dictionaryGroupName(BuildContext context, String group) =>
    switch (group) {
      'en' => context.l10n.book_dictionary_en,
      'zh' => context.l10n.book_dictionary_zh,
      'ja' => context.l10n.book_dictionary_ja,
      _ => context.l10n.book_dictionary_other,
    };

String dictionaryFailureText(BuildContext context, Object? error, String name) {
  final l10n = context.l10n;
  return switch (dictionaryFailureKind(error)) {
    'blocked' => l10n.book_lookup_blocked(name),
    'timeout' => l10n.book_lookup_timeout(name),
    'unreadable' => l10n.book_lookup_unreadable(name),
    _ => l10n.book_lookup_unreachable(name),
  };
}

String failureText(
  BuildContext context,
  TranslateFailure f, {
  required String name,
  required String pair,
  required String target,
}) {
  if (f is AiTranslateFailure) {
    return askFailureText(context, f.why, service: f.service, model: f.model);
  }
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
