import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' show parse;

/// A source's chapter text, which arrives as `JSON.stringify` output (quotes
/// included) or, from a downloaded file, the same.
String decodeWebChapterHtml(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is String) return decoded;
  } on FormatException {
    // Not a JSON string: fall through to the plain unescape.
  }
  final inner = raw.length >= 2 && raw.startsWith('"') && raw.endsWith('"')
      ? raw.substring(1, raw.length - 1)
      : raw;
  return inner
      .replaceAll("\\n", " ")
      .replaceAll("\\t", " ")
      .replaceAll("\\\"", "\"")
      .replaceAll("\\'", "'")
      .replaceAll("\\&quot;", "\"");
}

const _unsafeTags =
    'iframe, script, style, link, object, embed, form, [data-aa]';

/// Drops what a source's markup could run or restyle: active and styling
/// tags, `on*` handlers and `javascript:` URLs.
void stripUnsafeMarkup(Document document) {
  document.querySelectorAll(_unsafeTags).forEach((el) => el.remove());
  for (final el in document.querySelectorAll('*')) {
    el.attributes.removeWhere((name, value) {
      final key = name.toString().toLowerCase();
      return key.startsWith('on') ||
          (const {
                'href',
                'src',
                'xlink:href',
                'action',
                'formaction',
              }.contains(key) &&
              value
                  .replaceAll(RegExp(r'[\s\x00-\x1f]'), '')
                  .toLowerCase()
                  .startsWith('javascript:'));
    });
  }
}

/// Whether the page has anything to read: text or an image.
bool hasReadableContent(Document document) =>
    (document.body?.text.trim().isNotEmpty ?? false) ||
    document.querySelector('img, svg, video, audio') != null;

/// Where a chapter's page is: its [chapterUrl] on the source's [baseUrl] when
/// that is relative.
Uri? chapterPageUrl(String? baseUrl, String? chapterUrl) {
  final chapter = Uri.tryParse(chapterUrl?.trim() ?? '');
  if (chapter == null) return null;
  if (chapter.hasScheme) return chapter;
  final base = Uri.tryParse(baseUrl?.trim() ?? '');
  return base != null && base.hasScheme ? base.resolveUri(chapter) : null;
}

/// [html] with each distinct picture address replaced by what [replace]
/// returns for it; null leaves it. The html comes back untouched when it
/// has no picture to replace.
Future<String> rewriteImageSources(
  String html,
  Future<String?> Function(String src) replace, {
  int parallel = 4,
}) async {
  if (!html.contains(RegExp('<img', caseSensitive: false))) return html;
  final document = parse(html);
  final images = document.querySelectorAll('img[src]');
  final sources = {for (final image in images) image.attributes['src']!.trim()}
      .where((src) => src.isNotEmpty)
      .toList();
  final replaced = <String, String>{};
  for (var i = 0; i < sources.length; i += parallel) {
    final batch = sources.skip(i).take(parallel);
    final answers = await Future.wait(batch.map(replace));
    for (final (n, src) in batch.indexed) {
      final answer = answers[n];
      if (answer != null) replaced[src] = answer;
    }
  }
  if (replaced.isEmpty) return html;
  for (final image in images) {
    final now = replaced[image.attributes['src']!.trim()];
    if (now != null) image.attributes['src'] = now;
  }
  return document.body?.innerHtml ?? html;
}

/// Makes the relative picture addresses in [html] absolute against [page],
/// so they load away from the chapter's own page.
Future<String> resolveImageSources(String html, Uri? page) async {
  if (page == null) return html;
  return rewriteImageSources(html, (src) async {
    final uri = Uri.tryParse(src);
    return uri == null || uri.hasScheme
        ? null
        : page.resolveUri(uri).toString();
  });
}

/// [html] passed through a source's own cleaner. One that fails, or leaves
/// nothing, is skipped; a source that has none ("not implemented") is not
/// reported.
Future<String> cleanWebChapter(
  String html,
  Future<String> Function(String html) clean, {
  void Function(Object error)? onError,
}) async {
  try {
    final cleaned = await clean(html);
    // A source's own JavaScript answers in JSON, the others as they are.
    final text = cleaned == html ? html : decodeWebChapterHtml(cleaned);
    return text.trim().isEmpty ? html : text;
  } catch (e) {
    if (!'$e'.contains('not implemented')) onError?.call(e);
    return html;
  }
}
