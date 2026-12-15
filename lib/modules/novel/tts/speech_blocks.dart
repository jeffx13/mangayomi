import 'package:html/dom.dart' as dom;

const _blockTags = {
  'p',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'li',
  'blockquote',
  'div',
};
final _blockSelector = '${_blockTags.join(', ')}, span[data-tts-run]';

/// The elements of [body] that each hold one paragraph, in order. Lines split
/// by `<br>`, text beside other blocks and a body without any are first
/// wrapped, run by run, in `<span data-tts-run>` elements, which count as
/// paragraphs too.
List<dom.Element> speechBlocks(dom.Element body) {
  _wrapLooseRuns(body);
  final all = body.querySelectorAll(_blockSelector);
  final allSet = all.toSet();
  return [
    for (final el in all)
      // A wrapper around blocks with text is not a paragraph of its own.
      if (el.text.trim().isNotEmpty &&
          !el
              .querySelectorAll(_blockSelector)
              .any(
                (child) =>
                    child != el &&
                    allSet.contains(child) &&
                    child.text.trim().isNotEmpty,
              ))
        el,
  ];
}

void _wrapLooseRuns(dom.Element body) {
  bool isBlockish(dom.Element e) =>
      e.localName == 'br' ||
      _blockTags.contains(e.localName) ||
      e.attributes.containsKey('data-tts-run') ||
      e.querySelector(_blockSelector) != null;
  for (final parent in [body, ...body.querySelectorAll('*')]) {
    final children = parent.nodes.toList();
    if (parent != body &&
        !children.any((n) => n is dom.Element && isBlockish(n))) {
      continue;
    }
    var run = <dom.Node>[];
    void flush() {
      final nodes = run;
      run = [];
      if (nodes.every((n) => (n.text ?? '').trim().isEmpty)) return;
      final span = dom.Element.tag('span')..attributes['data-tts-run'] = 'true';
      parent.insertBefore(span, nodes.first);
      for (final n in nodes) {
        span.append(n);
      }
    }

    for (final n in children) {
      if (n is dom.Element && isBlockish(n)) {
        flush();
      } else if (n is dom.Text || n is dom.Element) {
        run.add(n);
      }
    }
    flush();
  }
}
