import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/parser.dart' show parseFragment;
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:photo_view/photo_view.dart';
import 'package:url_launcher/url_launcher.dart';

/// Apple's dictionary and translation, on iOS (`AppDelegate.swift`).
const _lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');

Future<T?> _ask<T>(String method, [Object? args]) async {
  if (!Platform.isIOS) return null;
  try {
    return await _lookup.invokeMethod<T>(method, args);
  } on MissingPluginException {
    return null;
  }
}

/// A picture of the book, full screen: pinch or double-tap to zoom.
void showBookImage(BuildContext context, Uint8List data) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      pageBuilder: (context, _, _) => Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PhotoView(
              imageProvider: MemoryImage(data),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 4,
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),
            SafeArea(
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The language part of a tag: `en` of `en-US`.
String _base(String lang) => lang.split(RegExp('[-_]')).first.toLowerCase();

Future<void> _card(BuildContext context, Widget Function(BuildContext) body) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.92,
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: body(context),
        ),
      ),
    );

// ---------------------------------------------------------------------------
// Define
// ---------------------------------------------------------------------------

/// One sense of a word: its part of speech and what it means.
typedef Sense = ({String language, String part, List<String> meanings});

final _definitions = <String, Future<List<Sense>>>{};

/// The word's Wiktionary entries, the book's language first. English
/// Wiktionary's definitions API covers every language, in English.
Future<List<Sense>> wiktionary(
  String word,
  String lang,
) => _definitions['$lang/$word'] ??=
    () async {
      Future<http.Response> get(String w) => http.get(
        Uri.https(
          'en.wiktionary.org',
          '/api/rest_v1/page/definition/${Uri.encodeComponent(w)}',
          {'redirect': 'true'},
        ),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
        },
      );
      var response = await get(word);
      if (response.statusCode == 404 && word != word.toLowerCase()) {
        response = await get(word.toLowerCase());
      }
      if (response.statusCode == 404) return <Sense>[];
      if (response.statusCode != 200) {
        throw HttpException('Wiktionary: ${response.statusCode}');
      }
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final want = _base(lang);
      final keys = json.keys.toList()
        ..sort((a, b) => (a == want ? 0 : 1).compareTo(b == want ? 0 : 1));
      return [
        for (final key in keys)
          for (final entry in (json[key] as List).cast<Map>())
            (
              language: '${entry['language'] ?? key}',
              part: '${entry['partOfSpeech'] ?? ''}',
              meanings: [
                for (final d
                    in (entry['definitions'] as List? ?? const []).cast<Map>())
                  if (parseFragment('${d['definition'] ?? ''}').text?.trim()
                      case final String t when t.isNotEmpty)
                    t,
              ],
            ),
      ].where((s) => s.meanings.isNotEmpty).toList();
    }().catchError((Object e) {
      _definitions.remove('$lang/$word'); // a failure is tried again
      throw e;
    });

/// The selected word's meaning, from Wiktionary; on iOS also Apple's
/// dictionary when it has the word.
void showDefinition(
  BuildContext context, {
  required String word,
  required String lang,
  required String sentence,
}) {
  final term = word.trim().replaceAll(
    RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true),
    '',
  );
  if (term.isEmpty) return;
  final senses = wiktionary(term, lang);
  final apple = _ask<bool>('hasDefinition', term);
  unawaited(
    _card(context, (context) {
      final l10n = context.l10n;
      final scheme = Theme.of(context).colorScheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  term,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              FutureBuilder<bool?>(
                future: apple,
                builder: (context, has) => has.data == true
                    ? TextButton.icon(
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(l10n.book_ios_dictionary),
                        onPressed: () => _ask<void>('showDefinition', term),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          if (sentence.isNotEmpty && sentence != term)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Text(
                sentence,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          const SizedBox(height: 8),
          FutureBuilder<List<Sense>>(
            future: senses,
            builder: (context, result) {
              if (result.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (result.hasError) return Text(l10n.book_lookup_failed);
              final list = result.data ?? const [];
              if (list.isEmpty) return Text(l10n.book_no_definition);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final sense in list.take(8)) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 4),
                      child: Text(
                        '${sense.part} · ${sense.language}',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (final (i, m) in sense.meanings.take(6).indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('${i + 1}. $m'),
                      ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: const Text('Wiktionary'),
            onPressed: () => launchUrl(
              Uri.https(
                'en.wiktionary.org',
                '/wiki/${Uri.encodeComponent(term)}',
              ),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      );
    }),
  );
}

// ---------------------------------------------------------------------------
// Translate
// ---------------------------------------------------------------------------

/// Languages offered to translate into, by their own names.
const translateLanguages = {
  'en': 'English',
  'zh': '中文',
  'ja': '日本語',
  'ko': '한국어',
  'es': 'Español',
  'fr': 'Français',
  'de': 'Deutsch',
  'it': 'Italiano',
  'pt': 'Português',
  'ru': 'Русский',
  'ar': 'العربية',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'th': 'ไทย',
  'vi': 'Tiếng Việt',
  'tr': 'Türkçe',
  'uk': 'Українська',
  'pl': 'Polski',
  'nl': 'Nederlands',
};

/// The selection translated: by Apple, on the device, on iOS 18 and later;
/// elsewhere through Google Translate or DeepL in the browser.
void showTranslation(
  BuildContext context,
  WidgetRef ref, {
  required String text,
  required String lang,
}) {
  unawaited(
    _card(context, (context) => _Translate(text: text, from: _base(lang))),
  );
}

class _Translate extends ConsumerStatefulWidget {
  const _Translate({required this.text, required this.from});
  final String text;
  final String from;

  @override
  ConsumerState<_Translate> createState() => _TranslateState();
}

class _TranslateState extends ConsumerState<_Translate> {
  late Future<String?> _apple = _translate();

  String get _to {
    final chosen = ref.read(bookReaderOptionsProvider).translateTo;
    return chosen.isNotEmpty
        ? chosen
        : WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  }

  Future<String?> _translate() => _ask<String>('translate', {
    'text': widget.text,
    'source': widget.from,
    'target': _to,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final to = _to;
    final text = Uri.encodeComponent(widget.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.text, style: TextStyle(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(l10n.book_translate_into),
            const SizedBox(width: 12),
            DropdownButton<String>(
              value: translateLanguages.containsKey(to) ? to : 'en',
              items: [
                for (final e in translateLanguages.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) {
                if (v == null) return;
                ref
                    .read(bookReaderOptionsProvider.notifier)
                    .set((o) => o.translateTo = v);
                setState(() => _apple = _translate());
              },
            ),
          ],
        ),
        FutureBuilder<String?>(
          future: _apple,
          builder: (context, result) {
            if (!Platform.isIOS) return const SizedBox.shrink();
            if (result.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final out = result.data;
            if (out == null || out.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SelectableText(
                out,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          },
        ),
        Wrap(
          spacing: 8,
          children: [
            if (Platform.isIOS)
              TextButton.icon(
                icon: const Icon(Icons.translate),
                label: Text(l10n.book_system_translate),
                onPressed: () => _ask<void>('showTranslation', widget.text),
              ),
            TextButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: const Text('Google Translate'),
              onPressed: () => launchUrl(
                Uri.parse(
                  'https://translate.google.com/?sl=auto&tl=$to&op=translate&text=$text',
                ),
                mode: LaunchMode.externalApplication,
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: const Text('DeepL'),
              onPressed: () => launchUrl(
                Uri.parse(
                  'https://www.deepl.com/translator#auto/$to/${text.replaceAll('%2F', '%5C%2F')}',
                ),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Notes and the end of the book
// ---------------------------------------------------------------------------

/// The note on a highlight, edited; null when left unchanged.
Future<String?> editBookNote(
  BuildContext context, {
  required String text,
  required String note,
}) {
  final field = TextEditingController(text: note);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.only(start: 12),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: highlightColors['yellow']!, width: 3),
              ),
            ),
            child: Text(text, maxLines: 4, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: field,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            decoration: InputDecoration(
              hintText: context.l10n.book_note_hint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, field.text.trim()),
                child: Text(context.l10n.save),
              ),
            ],
          ),
        ],
      ),
    ),
  ).whenComplete(field.dispose);
}

/// The end of the book, with the next one of the title when there is one.
void showBookEnd(
  BuildContext context, {
  required Chapter? next,
  required void Function(Chapter next) onNext,
}) {
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_stories_outlined, size: 40),
              const SizedBox(height: 12),
              Text(
                sheet.l10n.book_finished,
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              if (next != null)
                FilledButton.icon(
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(sheet.l10n.book_next(next.name ?? '')),
                  onPressed: () {
                    Navigator.pop(sheet);
                    onNext(next);
                  },
                )
              else
                FilledButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: Text(sheet.l10n.close),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
