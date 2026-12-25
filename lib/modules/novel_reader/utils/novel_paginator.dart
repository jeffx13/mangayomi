import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

class NovelPaginationResult {
  final List<String> pages;
  final Map<int, int> blockToPageMap;

  const NovelPaginationResult({
    required this.pages,
    required this.blockToPageMap,
  });

  int get pageCount => pages.length;
  int get spreadCount => (pageCount / 2).ceil();

  String leftPageForSpread(int spreadIndex) {
    final leftPageIndex = spreadIndex * 2;
    if (leftPageIndex < pageCount) {
      return pages[leftPageIndex];
    }
    return '';
  }

  String? rightPageForSpread(int spreadIndex) {
    final rightPageIndex = spreadIndex * 2 + 1;
    if (rightPageIndex < pageCount) {
      return pages[rightPageIndex];
    }
    return null;
  }

  String pageLabelForSpread(int spreadIndex) {
    if (pageCount == 0) return '0 / 0';
    final p1 = spreadIndex * 2 + 1;
    final p2 = p1 + 1;
    if (p2 <= pageCount) {
      return '$p1-$p2 / $pageCount';
    }
    return '$p1 / $pageCount';
  }

  String spreadLabelForSpread(int spreadIndex) {
    if (pageCount == 0) return '0';
    final p1 = spreadIndex * 2 + 1;
    final p2 = p1 + 1;
    if (p2 <= pageCount) {
      return '$p1-$p2';
    }
    return '$p1';
  }

  int spreadForProgress(double progress) {
    if (spreadCount <= 1) return 0;
    final targetSpread = ((progress * pageCount) / 2).floor();
    return targetSpread.clamp(0, spreadCount - 1);
  }

  // The last spread, or a lone page, shows the end; otherwise a short
  // chapter never reached the 90% that marks it read.
  double progressForSpread(int spreadIndex) {
    if (pageCount == 0) return 0.0;
    if (spreadIndex >= spreadCount - 1) return 1.0;
    return ((spreadIndex * 2) / pageCount).clamp(0.0, 1.0);
  }

  String pageForIndex(int pageIndex) {
    if (pageIndex >= 0 && pageIndex < pageCount) {
      return pages[pageIndex];
    }
    return '';
  }

  String pageLabelForIndex(int pageIndex) {
    if (pageCount == 0) return '0 / 0';
    return '${pageIndex + 1} / $pageCount';
  }

  int pageForProgress(double progress) {
    if (pageCount <= 1) return 0;
    final targetPage = (progress * (pageCount - 1)).round();
    return targetPage.clamp(0, pageCount - 1);
  }

  double progressForPage(int pageIndex) {
    if (pageCount <= 1) return pageCount.toDouble();
    return (pageIndex / (pageCount - 1)).clamp(0.0, 1.0);
  }

  int pageForBlock(int blockIndex) {
    final page = blockToPageMap[blockIndex] ?? 0;
    return page.clamp(0, math.max(0, pageCount - 1));
  }

  /// The paragraph at the top of [page]: one continuing from an earlier page,
  /// or else the first that starts on it.
  int blockAtPage(int page) {
    int? first, before;
    for (final MapEntry(key: block, value: start) in blockToPageMap.entries) {
      if (start == page && (first == null || block < first)) first = block;
      if (start < page && (before == null || block > before)) before = block;
    }
    if (before != null &&
        page < pageCount &&
        pages[page].contains('data-tts-index="$before"')) {
      return before;
    }
    return first ?? before ?? 0;
  }
}

const _wrapperTags = {'div', 'section', 'article', 'main', 'aside', 'figure'};
const _pictureTags = {'img', 'svg'};
const _blockTags = {'p', 'li', 'ul', 'ol', 'blockquote', ..._wrapperTags};

// A paragraph can end a page after a word, or after any Chinese or Japanese
// character that no closing mark follows.
final _wordEnd = RegExp(
  r'\s+|(?<=[\u3040-\u30ff\u3400-\u9fff\uf900-\ufaff])'
  r'(?![\s、。，．：；？！」』）】〉》…]|$)',
);

class NovelPaginator {
  const NovelPaginator._();

  /// [layOut] says how high a block of HTML stands on the page. Only a plain
  /// paragraph, as most are, is measured here, which is much quicker.
  static NovelPaginationResult paginate({
    required String htmlContent,
    required double pageWidth,
    required double pageHeight,
    required double fontSize,
    required double lineHeight,
    double padding = 16.0,
    String? fontFamily,
    bool removeExtraSpacing = false,
    TextAlign textAlign = TextAlign.start,
    TextScaler textScaler = TextScaler.noScaling,
    required double Function(String html) layOut,
  }) {
    if (htmlContent.trim().isEmpty) {
      return const NovelPaginationResult(pages: [''], blockToPageMap: {});
    }

    final safeWidth = math.max(100.0, pageWidth - (padding * 2));
    final safeHeight = math.max(150.0, pageHeight - (padding * 2));
    final paragraphMargin = removeExtraSpacing ? 4.0 : 8.0;

    // Room to spare, so flutter_html never overflows the page by a fraction.
    final maxContentHeight = math.max(50.0, safeHeight - 8.0);

    final document = html_parser.parse(htmlContent);
    final body = document.body;
    if (body == null) {
      return NovelPaginationResult(pages: [htmlContent], blockToPageMap: {});
    }

    final container = body.querySelector('#readerViewContent') ?? body;

    final List<dom.Element> blockElements = [];

    void processContainer(dom.Element element) {
      final nodes = element.nodes;
      var currentParagraphNodes = <dom.Node>[];

      void flushParagraph() {
        if (currentParagraphNodes.isEmpty) return;
        final combinedText = currentParagraphNodes
            .map((n) => n.text ?? '')
            .join()
            .trim();
        final hasPicture = currentParagraphNodes.any(
          (n) =>
              n is dom.Element &&
              (_pictureTags.contains(n.localName) ||
                  n.querySelector('img, svg') != null),
        );
        if (combinedText.isNotEmpty || hasPicture) {
          final p = dom.Element.tag('p');
          if (element.attributes.containsKey('data-tts-index')) {
            p.attributes['data-tts-index'] =
                element.attributes['data-tts-index']!;
          }
          for (final n in currentParagraphNodes) {
            p.append(n.clone(true));
          }
          blockElements.add(p);
        }
        currentParagraphNodes = [];
      }

      for (int i = 0; i < nodes.length; i++) {
        final node = nodes[i];
        if (node is dom.Element) {
          final tag = node.localName?.toLowerCase() ?? '';
          if (tag == 'br') {
            flushParagraph();
          } else if (_wrapperTags.contains(tag)) {
            flushParagraph();
            processContainer(node);
          } else if (tag == 'p' ||
              tag.startsWith('h') && tag.length == 2 ||
              tag == 'hr' ||
              tag == 'blockquote' ||
              tag == 'table' ||
              tag == 'img' ||
              tag == 'ul' ||
              tag == 'ol' ||
              tag == 'li') {
            flushParagraph();
            if (tag == 'p') {
              final hasBr = node.querySelectorAll('br').isNotEmpty;
              if (hasBr) {
                processContainer(node);
              } else {
                if (node.text.trim().isNotEmpty ||
                    node.querySelector('img') != null) {
                  blockElements.add(node);
                }
              }
            } else {
              blockElements.add(node);
            }
          } else {
            currentParagraphNodes.add(node);
          }
        } else if (node is dom.Text) {
          // In bare text a line is a paragraph, in a paragraph a line break of
          // the source is a space.
          final lines = element.localName == 'p'
              ? [node.data]
              : node.data.split('\n');
          for (final (j, line) in lines.indexed) {
            if (j > 0) flushParagraph();
            if (line.isNotEmpty) currentParagraphNodes.add(dom.Text(line));
          }
        }
      }
      flushParagraph();
    }

    processContainer(container);
    if (blockElements.isEmpty) {
      if (container.children.isNotEmpty) {
        blockElements.addAll(container.children);
      } else {
        blockElements.add(container);
      }
    }

    final pages = <String>[];
    final blockToPageMap = <int, int>{};

    var currentPageNodes = <dom.Element>[];
    var currentPageHeight = 0.0;

    void flushCurrentPage() {
      if (currentPageNodes.isEmpty) return;
      final buffer = StringBuffer('<div id="readerViewContent">');
      for (final node in currentPageNodes) {
        buffer.write(node.outerHtml);
      }
      buffer.write('</div>');
      pages.add(buffer.toString());
      currentPageNodes = [];
      currentPageHeight = 0.0;
    }

    void recordBlockIndices(dom.Element element, int pageIndex) {
      // A paragraph split across pages belongs to the page it starts on.
      for (final block in [
        element,
        ...element.querySelectorAll('[data-tts-index]'),
      ]) {
        final index = int.tryParse(block.attributes['data-tts-index'] ?? '');
        if (index != null) blockToPageMap.putIfAbsent(index, () => pageIndex);
      }
    }

    double heightOf(dom.Element block) {
      if (block.localName != 'p' || block.children.isNotEmpty) {
        return layOut(block.outerHtml);
      }
      final painter = TextPainter(
        text: TextSpan(
          text: block.text.trim().replaceAll(RegExp(r'\s+'), ' '),
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: fontSize,
            height: lineHeight,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: textAlign,
        textScaler: textScaler,
      )..layout(maxWidth: safeWidth);
      final height = painter.height;
      painter.dispose();
      return height + paragraphMargin;
    }

    // What of [block] fits [room], and the rest; null when nothing of it does.
    (dom.Element, dom.Element)? cut(dom.Element block, double room) {
      final ends = _ends(block);
      var fits = 0, most = ends.length;
      while (fits < most) {
        final middle = (fits + most + 1) ~/ 2;
        if (heightOf(_halves(block, ends[middle - 1]).$1) <= room) {
          fits = middle;
        } else {
          most = middle - 1;
        }
      }
      return fits == 0 ? null : _halves(block, ends[fits - 1]);
    }

    void add(dom.Element block, double height) {
      currentPageNodes.add(block);
      currentPageHeight += height;
      recordBlockIndices(block, pages.length);
    }

    final left = Queue.of(blockElements);
    while (left.isNotEmpty) {
      final block = left.removeFirst();
      final height = heightOf(block);
      final room = maxContentHeight - currentPageHeight;
      if (height <= room) {
        add(block, height);
        continue;
      }
      // One that would leave much of the page empty is begun on it.
      final fill = room > maxContentHeight / 4 && !_heading(block);
      final parts = fill || height > maxContentHeight ? cut(block, room) : null;
      if (parts != null) {
        add(parts.$1, room);
        left.addFirst(parts.$2);
      } else if (currentPageNodes.isEmpty) {
        add(block, height);
      } else {
        left.addFirst(block);
      }
      flushCurrentPage();
    }

    flushCurrentPage();

    if (pages.isEmpty) {
      pages.add(htmlContent);
    }

    return NovelPaginationResult(pages: pages, blockToPageMap: blockToPageMap);
  }
}

/// How far into [block]'s text a page can end: after a word, an item, a row
/// or a paragraph, with something left on both sides.
List<int> _ends(dom.Element block) {
  final ends = <int>{};
  var read = 0;
  void walk(dom.Node node) {
    if (node is dom.Text) {
      for (final word in _wordEnd.allMatches(node.data)) {
        ends.add(read + word.end);
      }
      read += node.data.length;
    } else if (node is dom.Element && node.localName == 'tr') {
      ends.add(read += node.text.length);
    } else {
      node.nodes.forEach(walk);
      if (node is dom.Element && _blockTags.contains(node.localName)) {
        ends.add(read);
      }
    }
  }

  walk(block);
  final text = block.text;
  final from = text.length - text.trimLeft().length;
  final to = text.trimRight().length;
  return [
    for (final end in ends)
      if (end > from && end < to) end,
  ];
}

bool _heading(dom.Element block) =>
    RegExp(r'^h[1-6]$').hasMatch(block.localName ?? '');

/// [block] before and after the letter [at] of its text, each with the markup
/// around what it holds. An ordered list counts on in the second.
(dom.Element, dom.Element) _halves(dom.Element block, int at) {
  dom.Element half({required bool first}) {
    var read = 0;
    dom.Node? of(dom.Node node) {
      final start = read;
      if (node is dom.Text) {
        read += node.data.length;
        final split = (at - start).clamp(0, node.data.length);
        final part = first
            ? node.data.substring(0, split)
            : node.data.substring(split);
        return part.isEmpty ? null : dom.Text(part);
      }
      if (node is! dom.Element) return null;
      if (node.localName == 'tr') {
        read += node.text.length;
        return (start < at) == first ? node.clone(true) : null;
      }
      // A picture or a line break goes with the text before it.
      if (node.nodes.isEmpty) {
        return (start <= at) == first ? node.clone(false) : null;
      }
      final copy = node.clone(false);
      for (final child in node.nodes) {
        if (of(child) case final part?) copy.append(part);
      }
      if (node.attributes.containsKey('data-tts-index') &&
          start < at &&
          at < read) {
        // Read aloud marks one that goes on elsewhere as a whole.
        copy.attributes['data-tts-part'] = 'true';
      }
      return copy.nodes.isEmpty ? null : copy;
    }

    return of(block)! as dom.Element;
  }

  final first = half(first: true), rest = half(first: false);
  if (block.localName == 'ol') {
    int items(dom.Element list) =>
        list.children.where((child) => child.localName == 'li').length;
    final start = int.tryParse(block.attributes['start'] ?? '') ?? 1;
    // An item that goes on is counted in both.
    rest.attributes['start'] = '${start + items(block) - items(rest)}';
  }
  return (first, rest);
}
