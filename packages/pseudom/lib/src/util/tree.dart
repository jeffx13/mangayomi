import 'package:html/dom.dart';

// A search's sibling positions hold until it ends: the DOM cannot change
// during a search, but may between them.
var _search = 0;
var _depth = 0;
Element? _scope;

/// Runs [search], in which `:scope` is [scope] unless an outer search, one
/// this runs inside of (as `:is()` runs in a select), set it.
T searching<T>(Element? scope, T Function() search) {
  if (_depth == 0) {
    _search++;
    _scope = scope;
  }
  _depth++;
  try {
    return search();
  } finally {
    if (--_depth == 0) {
      _scope = null;
    }
  }
}

/// What `:scope` matches in the search under way.
Element? get scopeElement => _scope;

/// An element's type for `:nth-of-type()` and the rest: its namespace and
/// local name.
String _type(Element element) => '${element.namespaceUri} ${element.localName}';

/// A parent's element children, with each one's index among them and among
/// those of its type, worked out once per search.
final class _Children {
  _Children(this.search, Node parent)
      : elements = [
          for (final node in parent.nodes)
            if (node is Element) node,
        ] {
    for (var i = 0; i < elements.length; i++) {
      index[elements[i]] = i;
    }
  }

  final int search;
  final List<Element> elements;
  final index = <Element, int>{};
  Map<Element, (int, int)>? _ofType;
  Map<Object, Map<Element, (int, int)>>? _filtered;

  (int, int) ofType(Element element) {
    final known = _ofType;
    if (known != null) {
      return known[element]!;
    }
    final groups = <String, List<Element>>{};
    for (final e in elements) {
      (groups[_type(e)] ??= []).add(e);
    }
    final made = _ofType = {};
    for (final group in groups.values) {
      for (var i = 0; i < group.length; i++) {
        made[group[i]] = (i, group.length);
      }
    }
    return made[element]!;
  }

  /// [element]'s index among the children that pass [test], and their count;
  /// (-1, count) when it does not pass. [key] stands for [test].
  (int, int) among(Element element, Object key, bool Function(Element) test) {
    final filtered = _filtered ??= {};
    final made = filtered[key] ??= () {
      final passing = elements.where(test).toList();
      return {
        for (var i = 0; i < passing.length; i++)
          passing[i]: (i, passing.length),
      };
    }();
    return made[element] ?? (-1, made.length);
  }

  /// The index of the last child that passes [test], or -1. [key] stands for
  /// [test].
  int last(Object key, bool Function(Element) test) =>
      (_last ??= {})[key] ??= elements.lastIndexWhere(test);
  Map<Object, int>? _last;
}

final _children = Expando<_Children>();

_Children? _childrenOf(Element element) {
  final parent = element.parentNode;
  if (parent == null) {
    return null;
  }
  final known = _children[parent];
  if (known != null && _depth > 0 && known.search == _search) {
    return known;
  }
  return _children[parent] = _Children(_search, parent);
}

/// [element]'s index among its parent's element children, and their count.
/// The root's parent is its document; an element without a parent is the
/// only child of none.
(int, int) position(Element element) {
  final children = _childrenOf(element);
  return children == null
      ? (0, 1)
      : (children.index[element]!, children.elements.length);
}

/// [position] among the children of [element]'s type.
(int, int) typePosition(Element element) =>
    _childrenOf(element)?.ofType(element) ?? (0, 1);

/// [position] among the children that pass [test], which [key] stands for in
/// the search's cache; (-1, count) when [element] does not pass.
(int, int) positionAmong(
  Element element,
  Object key,
  bool Function(Element) test,
) =>
    _childrenOf(element)?.among(element, key, test) ??
    (test(element) ? (0, 1) : (-1, 0));

/// Whether a sibling after [element] passes [test], which [key] stands for in
/// the search's cache.
bool passesAfter(Element element, Object key, bool Function(Element) test) {
  final children = _childrenOf(element);
  return children != null &&
      children.last(key, test) > children.index[element]!;
}

/// The element siblings before [element], nearest first.
Iterable<Element> before(Element element) sync* {
  final children = _childrenOf(element);
  if (children == null) {
    return;
  }
  final elements = children.elements;
  for (var i = children.index[element]! - 1; i >= 0; i--) {
    yield elements[i];
  }
}

/// The element sibling just before [element].
Element? previous(Element element) {
  final children = _childrenOf(element);
  if (children == null) {
    return null;
  }
  final i = children.index[element]!;
  return i > 0 ? children.elements[i - 1] : null;
}

/// The element siblings after [element], nearest first.
Iterable<Element> after(Element element) sync* {
  final children = _childrenOf(element);
  if (children == null) {
    return;
  }
  final elements = children.elements;
  for (var i = children.index[element]! + 1; i < elements.length; i++) {
    yield elements[i];
  }
}

/// The elements below [node], in document order.
Iterable<Element> below(Node node) sync* {
  final stack = <Element>[];
  void push(Node parent) {
    final nodes = parent.nodes;
    for (var i = nodes.length - 1; i >= 0; i--) {
      final child = nodes[i];
      if (child is Element) {
        stack.add(child);
      }
    }
  }

  push(node);
  while (stack.isNotEmpty) {
    final element = stack.removeLast();
    yield element;
    push(element);
  }
}
