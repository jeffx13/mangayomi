import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/tts_settings_tab.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The index of the paragraph in [paragraphs] that starts like [text],
/// where reading aloud starts from the text on screen. [before] is how many
/// paragraphs that start the same come earlier in the chapter, so a repeated
/// line is found at its own place.
int paragraphOf(List<String> paragraphs, String text, {int before = 0}) {
  String norm(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();
  final want = norm(text);
  if (want.isEmpty) return 0;
  final head = want.substring(0, min(want.length, 40));
  final hits = [
    for (final (i, p) in paragraphs.indexed)
      if (norm(p).startsWith(head)) i,
  ];
  if (hits.isEmpty) return 0;
  return hits[min(before, hits.length - 1)];
}

/// HTML's void elements, the only ones an HTML parser lets close themselves.
const _voidElements = {
  'area',
  'base',
  'br',
  'col',
  'embed',
  'hr',
  'img',
  'input',
  'link',
  'meta',
  'param',
  'source',
  'track',
  'wbr',
};

/// A tag that closes itself, `<span id="p9"/>`, its quoted values kept whole.
final _selfClosed = RegExp(
  r'''<([A-Za-z][\w:.-]*)((?:[^<>"']|"[^"]*"|'[^']*')*?)\s*/>''',
);

/// [html] prepared for reading aloud: without note markers, back links from
/// notes, or print page numbers.
///
/// An EPUB's sections are XHTML, where `<a id="x"/>` is an empty element; an
/// HTML parser reads it as an open one holding the rest of the section, which
/// went with it when it was a page number, so it is written out first.
String speakableHtml(String html) {
  final doc = html_parser.parse(
    html.replaceAllMapped(_selfClosed, (m) {
      final name = m[1]!;
      return _voidElements.contains(name.toLowerCase())
          ? m[0]!
          : '<$name${m[2]}></$name>';
    }),
  );
  bool marked(dom.Element e, String what) =>
      (e.attributes['epub:type'] ?? '').split(' ').contains(what) ||
      e.attributes['role'] == 'doc-$what';
  for (final e in doc.querySelectorAll('*').toList()) {
    if (marked(e, 'noteref') ||
        marked(e, 'backlink') ||
        marked(e, 'pagebreak') ||
        (e.localName == 'sup' && e.querySelector('a') != null)) {
      e.remove();
    }
  }
  return doc.outerHtml;
}

/// The language of [text] from a book that does not say: Chinese when most of
/// its letters are Han characters, otherwise English.
// ponytail: Han or not; an undeclared Japanese or French book reads with an
// English voice until the speech settings name its language.
String guessLanguage(String text) {
  final sample = text.length > 2000 ? text.substring(0, 2000) : text;
  int count(String pattern) =>
      RegExp(pattern, unicode: true).allMatches(sample).length;
  return count(r'\p{Script=Han}') * 2 > count(r'\p{L}') ? 'zh' : 'en';
}

/// The first section from [index] on, stepping with [next], that has
/// something to read aloud (a cover or a page of pictures has not), with its
/// HTML from [htmlOf] and its paragraphs.
Future<(int, String, List<String>)?> firstReadable(
  int index,
  int? Function(int) next,
  Future<String?> Function(int) htmlOf,
) async {
  for (int? i = index; i != null; i = next(i)) {
    final html = await htmlOf(i);
    if (html == null) continue;
    final paragraphs = NovelTtsService.instance.extractParagraphs(html);
    if (paragraphs.isNotEmpty) return (i, html, paragraphs);
  }
  return null;
}

/// The sleep timer value for stopping at the end of the chapter; other
/// values are minutes, and 0 is off.
const sleepAtChapterEnd = -1;

/// The sleep timer and voice controls next to the read-aloud bar.
class BookSpeechControls extends ConsumerWidget {
  const BookSpeechControls({
    super.key,
    required this.sleep,
    required this.onSleep,
    required this.language,
  });

  /// Minutes left, 0 or [sleepAtChapterEnd].
  final int sleep;
  final void Function(int) onSleep;

  /// The book's language, whose voices are listed first.
  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final label = switch (sleep) {
      0 => l10n.book_sleep_timer,
      sleepAtChapterEnd => l10n.book_sleep_chapter_end,
      _ => l10n.book_sleep_in(sleep),
    };
    return Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      children: [
        PopupMenuButton<int>(
          onSelected: onSleep,
          itemBuilder: (context) => [
            PopupMenuItem(value: 0, child: Text(l10n.book_sleep_off)),
            for (final m in const [5, 10, 15, 30, 45, 60])
              PopupMenuItem(value: m, child: Text(l10n.book_sleep_in(m))),
            PopupMenuItem(
              value: sleepAtChapterEnd,
              child: Text(l10n.book_sleep_chapter_end),
            ),
          ],
          child: Chip(
            avatar: const Icon(Symbols.bedtime_rounded, size: 18),
            label: Text(label),
          ),
        ),
        ActionChip(
          avatar: const Icon(Symbols.record_voice_over_rounded, size: 18),
          label: Text(l10n.book_voice),
          onPressed: () => showVoicePicker(context, ref, language),
        ),
      ],
    );
  }
}

/// Shows the speech settings and voices for [language] (others after); the
/// chosen voice is remembered.
void showVoicePicker(BuildContext context, WidgetRef ref, String language) {
  final want = language.toLowerCase().split(RegExp('[-_]')).first;
  final voices = NovelTtsService.instance.getVoices().then((list) {
    int rank(Map<String, String> v) =>
        ((v['locale'] ?? '').toLowerCase().startsWith(want) ? 0 : 3) +
        switch (v['quality']) {
          'premium' => 0,
          'enhanced' => 1,
          _ => 2,
        };
    return list..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : '${a['name']}'.compareTo('${b['name']}');
    });
  });
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scroll) => Consumer(
        builder: (context, ref, _) {
          final chosen = ref.watch(bookReaderOptionsProvider).voice;
          return FutureBuilder<List<Map<String, String>>>(
            future: voices,
            builder: (context, result) => ListView(
              controller: scroll,
              children: [
                const TtsSettingsTab(),
                const Divider(),
                // Apple's systems speak with a compact voice until a better
                // one is downloaded, which only their Settings can do.
                if (isApple &&
                    isMobile &&
                    language.isNotEmpty &&
                    result.data != null &&
                    bestVoice(result.data!, speechLocale(language)) == null)
                  ListTile(
                    dense: true,
                    leading: const Icon(Symbols.download_rounded),
                    title: Text(context.l10n.book_voice_download),
                  ),
                for (final v in result.data ?? const <Map<String, String>>[])
                  ListTile(
                    dense: true,
                    title: Text('${v['name']}'),
                    subtitle: Text(
                      [
                        '${v['locale']}',
                        if (v['quality'] == 'premium')
                          context.l10n.book_voice_premium,
                        if (v['quality'] == 'enhanced')
                          context.l10n.book_voice_enhanced,
                      ].join(' · '),
                    ),
                    trailing: chosen == _key(v)
                        ? const Icon(Symbols.check_rounded)
                        : null,
                    onTap: () {
                      ref
                          .read(bookReaderOptionsProvider.notifier)
                          .set((o) => o.voice = _key(v));
                      NovelTtsService.instance.setVoice({
                        'name': '${v['name']}',
                        'locale': '${v['locale']}',
                      });
                    },
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

String _key(Map<String, String> v) =>
    jsonEncode({'name': v['name'], 'locale': v['locale']});
