import 'package:html/dom.dart';
import 'package:pseudom/src/selector/selector.dart';
import 'package:pseudom/src/selector/selector_combinator.dart';
import 'package:pseudom/src/util/tree.dart';

/// One complex selector: compound selectors joined by combinators.
class SelectorGroup {
  final List<Selector> selectors;

  SelectorGroup(this.selectors);

  /// Whether a part of it names `:scope`, which then says where it stands,
  /// instead of the whole selector being kept below the element searched.
  late final bool namesScope = selectors.any(
    (selector) => selector.pseudoSelectors.any((p) => p.type == 'scope'),
  );

  /// Whether [element] matches, read from the right as browsers do.
  ///
  /// With an element as [scope], the first part must stand in its combinator's
  /// relation to [scope] (below it, unless the selector starts with >, + or ~)
  /// and no part may match [scope] or anything above it; a document as
  /// [scope] limits nothing. [memo] keeps what is known of the elements
  /// passed on the way for the same [scope], so a search does not test an
  /// ancestor again for every element below it.
  bool matches(
    Element element, {
    Node? scope,
    Map<(int, Element), bool>? memo,
  }) =>
      selectors.isNotEmpty &&
      _matches(
        element,
        selectors.length - 1,
        scope is Element ? scope : null,
        memo ?? {},
      );

  bool _matches(
    Element element,
    int index,
    Element? scope,
    Map<(int, Element), bool> memo,
  ) {
    if (index == selectors.length - 1) {
      return _test(element, index, scope, memo);
    }
    return memo[(index, element)] ??= _test(element, index, scope, memo);
  }

  bool _test(
    Element element,
    int index,
    Element? scope,
    Map<(int, Element), bool> memo,
  ) {
    final selector = selectors[index];
    if (!selector.matches(element)) {
      return false;
    }
    if (index == 0) {
      if (scope == null) {
        return true;
      }
      return switch (selector.combinator) {
        // Every element passed on the way from below [scope] is below it.
        SelectorCombinator.descendant => true,
        SelectorCombinator.child => element.parent == scope,
        SelectorCombinator.nextSibling => previous(element) == scope,
        SelectorCombinator.subsequentSibling => before(element).contains(scope),
      };
    }
    final left = index - 1;
    switch (selector.combinator) {
      case SelectorCombinator.child:
        final parent = element.parent;
        return parent != null &&
            parent != scope &&
            _matches(parent, left, scope, memo);
      case SelectorCombinator.descendant:
        for (var ancestor = element.parent;
            ancestor != null && ancestor != scope;
            ancestor = ancestor.parent) {
          if (_matches(ancestor, left, scope, memo)) {
            return true;
          }
        }
        return false;
      case SelectorCombinator.nextSibling:
        final sibling = previous(element);
        return sibling != null &&
            sibling != scope &&
            _matches(sibling, left, scope, memo);
      case SelectorCombinator.subsequentSibling:
        for (final sibling in before(element)) {
          if (sibling == scope) {
            return false;
          }
          if (_matches(sibling, left, scope, memo)) {
            return true;
          }
        }
        return false;
    }
  }
}
