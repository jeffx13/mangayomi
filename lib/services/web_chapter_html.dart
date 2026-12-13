import 'dart:convert';

import 'package:html/dom.dart';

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
