import 'dart:math';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:mangayomi/modules/novel/tts/sentences.dart';
import 'package:mangayomi/modules/novel/tts/speech_blocks.dart';

/// A section's text as read aloud speaks it: [paragraphs] cut from one [text]
/// that the reader page builds the same way from the section on screen
/// (textIndexOf in reader.js), so a paragraph or a place named by one side is
/// found by the other.
class SectionText {
  SectionText._(this.text, this.paragraphs, this._starts);

  /// The text of a section's [html], without what is not read aloud.
  factory SectionText(String html) {
    final body = html_parser.parse(_openSelfClosed(html)).body;
    if (body == null) return SectionText._('', const [], const []);
    for (final e in body.querySelectorAll('*').toList()) {
      if (_unspoken(e)) e.remove();
    }
    final blocks = speechBlocks(body).toSet();
    final out = <int>[];
    final paragraphs = <String>[], starts = <int>[];
    var gap = false;
    var from = -1; // the open paragraph's first character, once written
    void walk(dom.Node parent) {
      for (final node in parent.nodes) {
        if (node is dom.Text) {
          final data = node.data;
          for (var i = 0; i < data.length; i++) {
            final c = data.codeUnitAt(i);
            if (isSpeechSpace(c)) {
              gap = true;
              continue;
            }
            if (gap && out.isNotEmpty) out.add(0x20);
            gap = false;
            if (from < 0) from = out.length;
            out.add(c);
          }
        } else if (node is dom.Element && !_skipped.contains(node.localName)) {
          final breaks = _gapTags.contains(node.localName);
          final paragraph = blocks.contains(node);
          gap |= breaks;
          if (paragraph) from = -1;
          walk(node);
          if (paragraph && from >= 0) {
            final whole = String.fromCharCodes(out, from);
            for (final (start, end) in _pieces(whole)) {
              starts.add(from + start);
              paragraphs.add(whole.substring(start, end));
            }
          }
          gap |= breaks;
        }
      }
    }

    walk(body);
    return SectionText._(String.fromCharCodes(out), paragraphs, starts);
  }

  final String text;
  final List<String> paragraphs;

  /// Where each of [paragraphs] starts in [text].
  final List<int> _starts;

  bool get isEmpty => paragraphs.isEmpty;

  /// Where paragraph [index] starts in [text], and the end of what it
  /// follows: the page tells it from the same words elsewhere by them.
  (int, String) placeIn(int index) {
    final start = _starts[index];
    return (start, text.substring(max(0, start - 100), start));
  }

  /// How far into [text] the character at [offset] of paragraph [index] is,
  /// with the text before and after it, by which [placeOf] finds it again.
  ({int start, String before, String after}) around(int index, int offset) {
    final at = min(_starts[index] + offset, text.length);
    return (
      start: at,
      before: text.substring(max(0, at - 100), at),
      after: text.substring(at, min(at + 200, text.length)),
    );
  }

  /// The paragraph, and the character in it, at the place in the section that
  /// has [before] before it and [after] after it; the first paragraph when
  /// there is no such place.
  ({int index, int offset}) placeOf(String before, String after) {
    for (final length in {after.length, min(after.length, 40)}) {
      final want = after.substring(0, length);
      if (want.isEmpty) break;
      var best = -1, bestShared = -1;
      for (
        var at = text.indexOf(want);
        at >= 0;
        at = text.indexOf(want, at + 1)
      ) {
        var shared = 0;
        while (shared < before.length &&
            shared < at &&
            before.codeUnitAt(before.length - 1 - shared) ==
                text.codeUnitAt(at - 1 - shared)) {
          shared++;
        }
        if (shared > bestShared) {
          best = at;
          bestShared = shared;
        }
      }
      if (best >= 0) return _placeAt(best);
    }
    return (index: 0, offset: 0);
  }

  ({int index, int offset}) _placeAt(int at) {
    for (final (i, start) in _starts.indexed) {
      if (at < start + paragraphs[i].length) {
        return (index: i, offset: max(0, at - start));
      }
    }
    return (index: 0, offset: 0);
  }

  /// The longest a paragraph may be: Android speaks 4,000 characters at most,
  /// and a chapter without line breaks should still be marked as it goes.
  static const _longest = 1200;

  /// [paragraph] whole, or a long one cut where sentences start.
  static Iterable<(int, int)> _pieces(String paragraph) sync* {
    var from = 0;
    if (paragraph.length > _longest) {
      final cuts = [
        for (final s in sentenceStarts(paragraph)) s,
        paragraph.length,
      ];
      for (var i = 1; i < cuts.length; i++) {
        if (cuts[i] - from <= _longest) continue;
        if (cuts[i - 1] > from) {
          yield (from, _trimmedEnd(paragraph, cuts[i - 1]));
          from = cuts[i - 1];
        }
        // One sentence longer than that, cut after a comma or a space.
        while (cuts[i] - from > _longest) {
          var end = paragraph.lastIndexOf(_pauses, from + _longest - 1) + 1;
          if (end <= from) end = from + _longest;
          // Never inside a character of two code units.
          if (paragraph.codeUnitAt(end) & 0xfc00 == 0xdc00) end--;
          yield (from, _trimmedEnd(paragraph, end));
          from = paragraph[end] == ' ' ? end + 1 : end;
        }
      }
    }
    yield (from, paragraph.length);
  }

  static final _pauses = RegExp('[ ,;，、；]');

  static int _trimmedEnd(String s, int end) =>
      end > 0 && s[end - 1] == ' ' ? end - 1 : end;
}

/// The first section from [index] on, stepping with [next], that has
/// something to read aloud (a cover or a page of pictures has not).
Future<(int, SectionText)?> firstReadable(
  int index,
  int? Function(int) next,
  Future<String?> Function(int) htmlOf,
) async {
  for (int? i = index; i != null; i = next(i)) {
    final html = await htmlOf(i);
    if (html == null) continue;
    final text = SectionText(html);
    if (!text.isEmpty) return (i, text);
  }
  return null;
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

// What the page leaves out of its text and reads a gap at: GAP_TAGS,
// SKIPPED_TAGS and the UNSPOKEN lists in reader.js.
const _gapTags = {
  'p', 'div', 'li', 'ul', 'ol', 'dl', 'dd', 'dt', 'blockquote', 'pre', 'br', //
  'hr', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'table', 'tr', 'td', 'th',
  'caption', 'section', 'article', 'aside', 'nav', 'header', 'footer', 'main',
  'figure', 'figcaption', 'address', 'details', 'summary', 'body',
};
const _skipped = {'script', 'style', 'template', 'noscript'};
const _unspokenTags = {'rt', 'rp', 'figcaption', 'figure', 'aside'};
const _unspokenTypes = {
  'noteref', 'backlink', 'pagebreak', 'footnote', 'footnotes', 'endnote', //
  'endnotes', 'rearnote', 'sidebar',
};
const _unspokenRoles = {
  'doc-noteref', 'doc-backlink', 'doc-pagebreak', 'doc-footnote', //
  'doc-endnote', 'doc-endnotes',
};

/// Whether [e] and what is in it is not read aloud: note markers and notes,
/// back links, print page numbers, readings above Han characters, sidebars,
/// and figures with their captions.
bool _unspoken(dom.Element e) =>
    _unspokenTags.contains(e.localName) ||
    (e.attributes['epub:type'] ?? '')
        .split(RegExp(r'\s+'))
        .any(_unspokenTypes.contains) ||
    _unspokenRoles.contains(e.attributes['role']) ||
    (e.localName == 'sup' && e.querySelector('a') != null);

/// HTML's void elements, the only ones an HTML parser lets close themselves.
const _voidElements = {
  'area', 'base', 'br', 'col', 'embed', 'hr', 'img', 'input', 'link', 'meta', //
  'param', 'source', 'track', 'wbr',
};

/// A tag that closes itself, `<span id="p9"/>`, its quoted values kept whole.
final _selfClosed = RegExp(
  r'''<([A-Za-z][\w:.-]*)((?:[^<>"']|"[^"]*"|'[^']*')*?)\s*/>''',
);

/// [html] with every self-closed element but the void ones opened and closed.
/// An EPUB's sections are XHTML, where `<a id="x"/>` is an empty element; an
/// HTML parser reads it as an open one holding the rest of the section, which
/// would then go unspoken with it.
String _openSelfClosed(String html) => html.replaceAllMapped(_selfClosed, (m) {
  final name = m[1]!;
  return _voidElements.contains(name.toLowerCase())
      ? m[0]!
      : '<$name${m[2]}></$name>';
});
