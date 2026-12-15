import 'package:html/dom.dart';
import 'package:pseudom/src/selector/pseudo_selectors.dart';
import 'package:pseudom/src/selector/selector_group.dart';
import 'package:pseudom/src/selector/selector_groups.dart';
import 'package:pseudom/src/util/arguments.dart';
import 'package:pseudom/src/util/parse.dart';
import 'package:pseudom/src/util/tree.dart';
import 'package:pseudom/src/util/trim.dart';

typedef PseudoHandler = bool Function(Element element, String? args);

/// Pseudo-classes for what a parsed page never has, a pointer, a focus or a
/// visit, which a browser takes and matches nothing with.
const _unmatched = {
  'hover',
  'active',
  'focus',
  'focus-visible',
  'focus-within',
  'visited',
  'target',
};

/// Pseudo-elements, which a selector may end with; querySelectorAll returns
/// none of them. The first four may be written with one colon.
const _legacyElements = {'before', 'after', 'first-line', 'first-letter'};
const _elements = {
  ..._legacyElements,
  'selection',
  'marker',
  'placeholder',
  'backdrop',
  'file-selector-button',
  'target-text',
  'spelling-error',
  'grammar-error',
};

final _anPlusB = RegExp(r'^([+-]?\d*)n(?:\s*([+-])\s*(\d+))?$');
final _integer = RegExp(r'^[+-]?\d+$');
final _of = RegExp(
  r'^(.*?)\s+of\b\s*(.*)$',
  caseSensitive: false,
  dotAll: true,
);

class PseudoSelector {
  /// Pseudo-classes CSS does not have, such as jsoup's `:contains()`, by name
  /// in any case; the app adds its own.
  static final Map<String, PseudoHandler> handlers = {
    'first': first,
    'last': last,
    'contains': contains,
    'icontains': icontains,
  };

  late final PseudoHandler handler;

  /// The name, in lower case.
  final String type;

  /// The argument as [handlers] get it, without the quotes around it
  /// (`:contains("a")`).
  final String? args;

  /// CSS's own pseudo-classes come first and [handlers] cannot replace them;
  /// they read their argument as CSS does (a selector list, An+B).
  /// [functional] is whether it was written with parentheses, which one
  /// taking an argument needs and any other refuses.
  PseudoSelector(
    String name,
    String? argument, {
    bool functional = false,
    bool pseudoElement = false,
  })  : type = name.toLowerCase(),
        args = argument == null ? null : trim(trim(argument, '"'), "'") {
    if (pseudoElement || (_legacyElements.contains(type) && !functional)) {
      if (functional || !_elements.contains(type)) {
        throw FormatException('Unknown pseudo-element', name);
      }
      handler = _none;
      return;
    }
    String takes() {
      final text = argument?.trim() ?? '';
      if (!functional || text.isEmpty) {
        throw FormatException(':$name() needs an argument');
      }
      return text;
    }

    PseudoHandler plain(PseudoHandler handler) => functional
        ? throw FormatException(':$name takes no argument')
        : handler;

    handler = switch (type) {
      'first-child' => plain((e, _) => position(e).$1 == 0),
      'last-child' => plain((e, _) {
          final (i, n) = position(e);
          return i == n - 1;
        }),
      'only-child' => plain((e, _) => position(e).$2 == 1),
      'first-of-type' => plain((e, _) => typePosition(e).$1 == 0),
      'last-of-type' => plain((e, _) {
          final (i, n) = typePosition(e);
          return i == n - 1;
        }),
      'only-of-type' => plain((e, _) => typePosition(e).$2 == 1),
      'root' => plain((e, _) => e.parentNode is Document),
      'empty' => plain(empty),
      'scope' => plain((e, _) => e == scopeElement),
      'link' || 'any-link' => plain(_isLink),
      _ when _unmatched.contains(type) => plain(_none),
      'nth-child' ||
      'nth-last-child' ||
      'nth-of-type' ||
      'nth-last-of-type' =>
        _nth(type, takes()),
      // A forgiving list: what cannot be read is left out, and an empty one
      // matches nothing.
      'is' || 'where' => functional
          ? _anyOf(argument ?? '')
          : throw FormatException(':$name() needs an argument'),
      'inot' => _not(parse(takes(), relative: false)),
      'has' => _has(parse(takes())),
      'lang' => _lang(takes()),
      _ => _extra(name),
    };
  }

  static bool _none(Element element, String? args) => false;

  static PseudoHandler _extra(String name) {
    final type = name.toLowerCase();
    for (final MapEntry(:key, :value) in handlers.entries) {
      if (key.toLowerCase() == type) {
        return value;
      }
    }
    throw FormatException('Unknown pseudo-class', ':$name');
  }

  static PseudoHandler _not(SelectorGroups list) =>
      (element, _) => !list.matches(element);

  static PseudoHandler _has(SelectorGroups list) =>
      (element, _) => list.hasMatch(element);

  static PseudoHandler _anyOf(String args) {
    final groups = <SelectorGroup>[];
    for (final part in splitList(args)) {
      try {
        groups.addAll(parse(part, relative: false).groups);
      } on FormatException {
        // Left out, as a browser leaves it out.
      }
    }
    if (groups.isEmpty) {
      return _none;
    }
    final list = SelectorGroups(groups, args);
    return (element, _) => list.matches(element);
  }

  /// `:nth-child(An+B of S)` and the rest: the element is the An+Bth of its
  /// siblings, of its type, or of those matching S, counted from the end for
  /// the `-last-` ones.
  static PseudoHandler _nth(String type, String args) {
    final split = _of.firstMatch(args);
    if (split != null && type.endsWith('of-type')) {
      throw FormatException(':$type() takes no "of"', args);
    }
    final of = split == null ? null : parse(split[2]!, relative: false);
    final (a, b) = _parseNth(split?[1] ?? args);
    final last = type.startsWith('nth-last');
    final ofType = type.endsWith('of-type');
    return (element, _) {
      final (index, count) = ofType
          ? typePosition(element)
          : of == null
              ? position(element)
              : positionAmong(element, of, of.matches);
      if (index < 0) {
        return false;
      }
      final n = last ? count - index : index + 1;
      return a == 0 ? n == b : (n - b) % a == 0 && (n - b) ~/ a >= 0;
    };
  }

  /// CSS's An+B: odd, even, an integer, or An with an optional signed B.
  static (int, int) _parseNth(String text) {
    final s = text.trim().toLowerCase();
    if (s == 'odd') {
      return (2, 1);
    }
    if (s == 'even') {
      return (2, 0);
    }
    if (_integer.hasMatch(s)) {
      return (0, int.parse(s));
    }
    final m = _anPlusB.firstMatch(s);
    if (m == null) {
      throw FormatException('Not An+B', text);
    }
    final a = switch (m[1]!) {
      '' || '+' => 1,
      '-' => -1,
      final n => int.parse(n),
    };
    return (a, m[2] == null ? 0 : int.parse('${m[2]}${m[3]}'));
  }

  /// `:lang(en, zh)`: the language the nearest `lang` attribute gives, the
  /// range itself or a subtag of it, in any case.
  static PseudoHandler _lang(String args) {
    final ranges = [
      for (final part in splitList(args))
        trim(trim(part.trim(), '"'), "'").toLowerCase(),
    ];
    if (ranges.any((range) => range.isEmpty)) {
      throw FormatException('Empty language range', args);
    }
    return (element, _) {
      for (Element? at = element; at != null; at = at.parent) {
        final lang = at.attributes['lang'];
        if (lang != null) {
          final l = lang.toLowerCase();
          return ranges.any((range) => l == range || l.startsWith('$range-'));
        }
      }
      return false;
    };
  }

  /// `:link` and `:any-link`: HTML's a and area, and SVG's a, with a link.
  static bool _isLink(Element element, String? args) {
    final name = element.localName;
    if (element.namespaceUri == 'http://www.w3.org/2000/svg') {
      return name == 'a' &&
          element.attributes.keys.any(
            (key) =>
                key == 'href' || (key is AttributeName && key.name == 'href'),
          );
    }
    return (name == 'a' || name == 'area') &&
        element.attributes.containsKey('href');
  }

  @override
  String toString() {
    return "type=$type,args=$args";
  }

  bool matches(Element element) {
    return handler(element, args);
  }
}
