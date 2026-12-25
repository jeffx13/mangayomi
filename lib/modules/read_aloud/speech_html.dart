import 'dart:math' as math;

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:mangayomi/modules/read_aloud/speech_blocks.dart';

/// The paragraphs of [htmlContent] that are read aloud.
List<String> extractParagraphs(String htmlContent) {
  final body = html_parser.parse(htmlContent).body;
  if (body == null) return [];
  return [for (final b in speechBlocks(body)) b.text.trim()];
}

/// Numbers the readable blocks, marks the active one and its word, and returns
/// the HTML with the number of blocks.
(String, int) highlightHtml(
  String htmlContent,
  int activeIndex, {
  int wordStart = -1,
  int wordEnd = -1,
}) {
  final doc = html_parser.parse(htmlContent);
  final body = doc.body;
  if (body == null) return (htmlContent, 0);
  final blocks = speechBlocks(body);
  if (blocks.isEmpty) return (htmlContent, 0);

  for (int i = 0; i < blocks.length; i++) {
    blocks[i].attributes['data-tts-index'] = '$i';
    if (i == activeIndex) {
      blocks[i].attributes['data-tts-active'] = 'true';
      if (wordStart >= 0 && wordEnd > wordStart) {
        _highlightWordInElement(blocks[i], wordStart, wordEnd);
      }
    } else {
      blocks[i].attributes.remove('data-tts-active');
    }
  }

  return (doc.outerHtml, blocks.length);
}

/// [highlightHtml] for a page cut from numbered HTML. A paragraph split across
/// pages loses its markup, so only a whole one has the word marked.
String highlightNumberedHtml(
  String html,
  int activeIndex, {
  int wordStart = -1,
  int wordEnd = -1,
}) {
  if (!html.contains('data-tts-index="$activeIndex"')) return html;
  final body = html_parser.parse(html).body;
  if (body == null) return html;
  for (final block in body.querySelectorAll(
    '[data-tts-index="$activeIndex"]',
  )) {
    block.attributes['data-tts-active'] = 'true';
    if (!block.attributes.containsKey('data-tts-part') &&
        wordStart >= 0 &&
        wordEnd > wordStart) {
      _highlightWordInElement(block, wordStart, wordEnd);
    }
  }
  return body.innerHtml;
}

/// [startOffset] and [endOffset] count in the element's plain text.
void _highlightWordInElement(
  dom.Element element,
  int startOffset,
  int endOffset,
) {
  final textNodes = <dom.Text>[];
  _collectTextNodes(element, textNodes);

  // Account for leading whitespace trimmed in extractParagraphs.
  final fullText = element.text;
  final trimmedText = fullText.trimLeft();
  final leadingOffset = fullText.length - trimmedText.length;
  final adjStart = startOffset + leadingOffset;
  final adjEnd = endOffset + leadingOffset;

  int currentOffset = 0;
  for (final textNode in textNodes) {
    final nodeText = textNode.text;
    final nodeStart = currentOffset;
    final nodeEnd = currentOffset + nodeText.length;

    if (adjStart < nodeEnd && adjEnd > nodeStart) {
      final localStart = math.max(0, adjStart - nodeStart);
      final localEnd = math.min(nodeText.length, adjEnd - nodeStart);

      final before = nodeText.substring(0, localStart);
      final word = nodeText.substring(localStart, localEnd);
      final after = nodeText.substring(localEnd);

      final parent = textNode.parent;
      if (parent == null) {
        currentOffset = nodeEnd;
        continue;
      }

      final idx = parent.nodes.indexOf(textNode);
      parent.nodes.removeAt(idx);

      int insertAt = idx;
      if (before.isNotEmpty) {
        parent.nodes.insert(insertAt, dom.Text(before));
        insertAt++;
      }

      final span = dom.Element.tag('span');
      span.attributes['data-tts-word'] = 'true';
      span.append(dom.Text(word));
      parent.nodes.insert(insertAt, span);
      insertAt++;

      if (after.isNotEmpty) {
        parent.nodes.insert(insertAt, dom.Text(after));
      }

      if (adjEnd <= nodeEnd) break;
    }

    currentOffset = nodeEnd;
  }
}

void _collectTextNodes(dom.Node node, List<dom.Text> result) {
  if (node is dom.Text) {
    result.add(node);
  } else {
    for (final child in node.nodes.toList()) {
      _collectTextNodes(child, result);
    }
  }
}
