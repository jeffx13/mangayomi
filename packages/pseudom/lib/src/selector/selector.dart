import 'package:html/dom.dart';
import 'package:pseudom/src/selector/attribute_matcher.dart';
import 'package:pseudom/src/selector/attribute_selector.dart';
import 'package:pseudom/src/selector/pseudo_selector.dart';
import 'package:pseudom/src/selector/selector_combinator.dart';

/// HTML's whitespace, which separates the words of an attribute such as class.
final _whitespace = RegExp(r'[ \t\n\f\r]+');

/// Whether [element] is an HTML one, whose tag and attribute names the
/// parser lowered, rather than SVG or MathML, which keep theirs (viewBox).
bool _isHtml(Element element) =>
    element.namespaceUri == null ||
    element.namespaceUri == 'http://www.w3.org/1999/xhtml';

/// Attributes whose values match in any case in an HTML document, unless the
/// selector says `s`: HTML's list, which browsers keep.
const _caseInsensitiveValues = {
  'accept', 'accept-charset', 'align', 'alink', 'axis', 'bgcolor', 'charset', //
  'checked', 'clear', 'codetype', 'color', 'compact', 'declare', 'defer',
  'dir', 'direction', 'disabled', 'enctype', 'face', 'frame', 'hreflang',
  'http-equiv', 'lang', 'language', 'link', 'media', 'method', 'multiple',
  'nohref', 'noresize', 'noshade', 'nowrap', 'readonly', 'rel', 'rev',
  'rules', 'scope', 'scrolling', 'selected', 'shape', 'target', 'text',
  'type', 'valign', 'valuetype', 'vlink',
};

/// One compound selector: a tag, ids, attributes and pseudo-classes that the
/// same element must all have.
class Selector {
  String? tagName;
  List<String> ids = [];
  List<AttributeSelector> attributeSelectors = [];
  List<PseudoSelector> pseudoSelectors = [];

  /// Set for a part no element of an HTML document can match, such as
  /// `|div`, which asks for no namespace.
  bool impossible = false;

  /// How this part relates to the one before it, or for the first part of a
  /// relative selector (`> img` in `:has(> img)`), to the element it is
  /// relative to.
  SelectorCombinator combinator = SelectorCombinator.descendant;

  late final String? _lowerTagName = tagName?.toLowerCase();

  @override
  String toString() {
    return "com=$combinator,ids=$ids,tagName=$tagName,attributeSelectors=$attributeSelectors,pseudoSelectors=$pseudoSelectors";
  }

  bool matches(Element node) {
    if (impossible) {
      return false;
    }
    for (final id in ids) {
      if (node.id != id) {
        return false;
      }
    }

    final html = _isHtml(node);
    // An SVG or MathML element's name matches in any case too, as browsers
    // match one in an HTML document (clippath for clipPath).
    if (tagName != null &&
        node.localName != tagName &&
        (html ? node.localName : node.localName?.toLowerCase()) !=
            _lowerTagName) {
      return false;
    }

    for (final attributeSelector in attributeSelectors) {
      var value = _attribute(node, attributeSelector, html);
      if (value == null) {
        return false;
      }
      var wanted = attributeSelector.value;
      if (wanted == null) {
        continue;
      }
      if (attributeSelector.ignoreCase ??
          _caseInsensitiveValues.contains(attributeSelector.lowerAttribute)) {
        value = _asciiLower(value);
        wanted = _asciiLower(wanted);
      }

      // As CSS defines them: ~= (and .class) a whole word, |= the value alone
      // or before a hyphen, and ~=, ^=, $= or *= with "" nothing at all.
      final matched = switch (attributeSelector.attributeMatcher) {
        AttributeMatcher.exact => value == wanted,
        AttributeMatcher.includes =>
          wanted.isNotEmpty && value.split(_whitespace).contains(wanted),
        AttributeMatcher.dash =>
          value == wanted || value.startsWith('$wanted-'),
        AttributeMatcher.prefix =>
          wanted.isNotEmpty && value.startsWith(wanted),
        AttributeMatcher.suffix => wanted.isNotEmpty && value.endsWith(wanted),
        AttributeMatcher.substring =>
          wanted.isNotEmpty && value.contains(wanted),
        AttributeMatcher.exists => true,
      };
      if (!matched) {
        return false;
      }
    }

    for (var pseudoSelector in pseudoSelectors) {
      if (!pseudoSelector.matches(node)) {
        return false;
      }
    }

    return true;
  }

  /// [node]'s value of the attribute [selector] names: in any case on an
  /// SVG or MathML element too (viewbox for viewBox), as browsers do, and
  /// for `*|` in any namespace (xlink:href for href).
  static String? _attribute(
    Element node,
    AttributeSelector selector,
    bool html,
  ) {
    final attributes = node.attributes;
    final value = attributes[selector.attribute] ??
        (html ? attributes[selector.lowerAttribute] : null);
    if (value != null || (html && !selector.anyNamespace)) {
      return value;
    }
    for (final MapEntry(:key, :value) in attributes.entries) {
      final name = key is AttributeName
          ? (selector.anyNamespace ? key.name : null)
          : key as String;
      if (name != null && name.toLowerCase() == selector.lowerAttribute) {
        return value;
      }
    }
    return null;
  }
}

final _asciiUpper = RegExp('[A-Z]');

String _asciiLower(String s) =>
    s.replaceAllMapped(_asciiUpper, (m) => m[0]!.toLowerCase());
