import 'package:html/dom.dart';
import 'package:pseudom/src/selector/selector_combinator.dart';
import 'package:pseudom/src/selector/selector_group.dart';
import 'package:pseudom/src/util/tree.dart';

/// A selector list: the selectors written between commas.
class SelectorGroups {
  final List<SelectorGroup> groups;
  final String rawSelector;

  SelectorGroups(this.groups, this.rawSelector);

  /// The elements below [node] that match, in document order. Below an
  /// element the whole selector must match below it, as with cheerio's find
  /// or a browser's `:scope` selector, unless it names `:scope` itself; a
  /// document is searched whole.
  Set<Element> select(Node node) =>
      searching(_scopeOf(node), () => {..._matching(node)});

  Element? selectFirst(Node node) =>
      searching(_scopeOf(node), () => _matching(node).firstOrNull);

  /// Whether [element] matches, its ancestors and siblings taken as far as
  /// they go, as in `:not()` and `:is()`.
  bool matches(Element element) => searching(
        element,
        () => groups.any((group) => group.matches(element)),
      );

  /// Whether something matches this relative selector list from [element],
  /// as in `:has()`: below it, or after it for one that starts with + or ~.
  bool hasMatch(Element element) => searching(element, () {
        for (final group in groups) {
          final memo = <(int, Element), bool>{};
          final parts = group.selectors;
          final first = parts.firstOrNull?.combinator;
          final sideways = first == SelectorCombinator.nextSibling ||
              first == SelectorCombinator.subsequentSibling;
          // `~ p` needs only whether a later sibling is a p.
          if (parts.length == 1 &&
              first == SelectorCombinator.subsequentSibling) {
            final part = parts.single;
            if (passesAfter(element, part, part.matches)) {
              return true;
            }
            continue;
          }
          // Siblings' insides matter only past a combinator that goes down.
          final down = parts.skip(1).any(
                (part) =>
                    part.combinator == SelectorCombinator.child ||
                    part.combinator == SelectorCombinator.descendant,
              );
          final candidates = !sideways
              ? below(element)
              : down
                  ? after(element)
                      .expand((sibling) => [sibling, ...below(sibling)])
                  : after(element);
          if (candidates.any(
            (candidate) => group.matches(candidate, scope: element, memo: memo),
          )) {
            return true;
          }
        }
        return false;
      });

  /// What `:scope` matches when searching [node]: the element, or a
  /// document's root.
  static Element? _scopeOf(Node node) => switch (node) {
        Element() => node,
        Document() => node.documentElement,
        _ => null,
      };

  Iterable<Element> _matching(Node node) {
    final memos = [for (final _ in groups) <(int, Element), bool>{}];
    return below(node).where((element) {
      for (var i = 0; i < groups.length; i++) {
        final group = groups[i];
        // One that names :scope says where it stands itself.
        final scope = group.namesScope ? null : node;
        if (group.matches(element, scope: scope, memo: memos[i])) {
          return true;
        }
      }
      return false;
    });
  }
}
