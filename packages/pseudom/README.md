# pseudom 1.0.1, vendored

[hubble459/pseudom](https://github.com/hubble459/pseudom) 1.0.1 (MIT, see LICENSE), the selector engine behind the
extensions' `select` and `selectFirst` (lib/utils/extensions/dom_extensions.dart), copied here so selectors match as
CSS defines them and as Chrome's `querySelectorAll` does. What differs from 1.0.1 (the lexer and parser in lib/src/csslib,
the base visitors and lib/src/util/trim.dart differ only by `dart format`):

- A selector is matched from its right end, as browsers do (lib/src/selector/selector_group.dart), against every
  element below the starting node in document order, each once. 1.0.1 searched from the left and stopped descending at
  a match, so `div` missed a div inside a div and `ul li` the items of a nested list, `A ~ B` found only the first
  sibling, and a selector list came back group by group. What is known of an element is kept for the rest of the
  search, so a long selector on a deep page does not test the same ancestors over and over, and each parent's children
  are counted once per search (lib/src/util/tree.dart), so `+`, `~` and `:nth-child()` stay fast in a list of
  thousands.
- `select` and `selectFirst` take a node. Below an element the whole selector must match below it, as with cheerio's
  `find` or a browser's `:scope`, and `> li` means its children; a document is searched whole, `<html>` included. A
  selector that names `:scope` itself is matched as a browser matches it, `:scope` being the element (or a document's
  root).
- Tag, attribute and pseudo-class names match in any case, an SVG or MathML element's names too (`clippath` finds
  `clipPath`), as browsers match them in an HTML document. `*|` takes any namespace, `|` none (nothing in an HTML
  document), and any other prefix is refused, as querySelectorAll refuses it.
- Every id in a compound must match (`#a#b` matches nothing); 1.0.1 checked the first. `#1a` is refused.
- The values of the attributes HTML lists as case-insensitive (`type`, `lang`, `rel` and the rest) match in any ASCII
  case, as in browsers, unless the selector says `s`.
- `.name` and `[attr~=name]` match a whole word of the whitespace-separated value. 1.0.1 searched the value for the
  regular expression `\bname\b`, so `.info` also matched `col-info-desc` (a hyphen is a word boundary) and a name
  holding `.` or `+` was read as regex syntax.
- `[attr|=name]` matches `name` and `name-` followed by anything; 1.0.1 looked for `name` after any word boundary.
- `[attr="value" i]` matches the value in any ASCII case and `s` as written: lib/src/util/arguments.dart takes the flag
  off before parsing, which the grammar has no place for, and marks the attribute's name. (Chrome refuses `s`; Firefox
  and Safari take it, and so does this.)
- `[attr~=""]`, `[attr^=""]`, `[attr$=""]` and `[attr*=""]` match nothing, as in CSS, and neither does `[attr~="a b"]`;
  1.0.1 matched every element that has the attribute, or the words in a row.
- Class names, ids, attribute names and values have their CSS escapes undone (`.md\:flex`, `#a\.b`, `.\31 x`,
  `[title="say \"hi\""]`), and a quoted value loses only its own quotes. 1.0.1 kept the backslashes, which worked only
  for a class whose escape meant the same in a regular expression, and trimmed every quote off both ends.
- A functional pseudo-class gets its argument whole: lib/src/util/arguments.dart writes it as a hex identifier before
  parsing, since the grammar split `:is(.a, .b)` at the comma into two selectors and refused `:has(> img)`.
- CSS's pseudo-classes are built in (lib/src/selector/pseudo_selector.dart), parsed once, and the app's handlers (jsoup's
  `:contains()` and the rest) cannot replace them. 1.0.1 had only `:has`, as a search below the element, and `:empty`
  mapped to it; the app added the structural ones, which missed `<html>` and read a bad An+B as 0.
  - `:not()`, `:is()`, `:where()` and `:has()` take selector lists and complex selectors; `:has()` takes relative ones
    too (`> img`, `+ p`, `~ p`). `:is()` and `:where()` forgive as browsers do: a part they cannot read is left out.
  - `:first-child`, `:last-child`, `:only-child`, the `-of-type` ones and `:nth-child()`, `:nth-last-child()` (with
    `of S`), `:nth-of-type()` and `:nth-last-of-type()` with CSS's An+B; `<html>` counts as its document's child.
  - `:root`, `:empty` (no element or text inside, comments aside), `:scope`, `:link`, `:any-link` and `:lang()`.
  - `:hover`, `:active`, `:focus`, `:focus-visible`, `:focus-within`, `:visited`, `:target` and pseudo-elements
    (`::before` and the rest) match nothing, as on a page nobody points at.
  - Not supported, so refused: the form states (`:checked`, `:disabled`, `:enabled` and the rest) and `:dir()`.
- A selector a browser refuses (`div,`, `:not(`, `div )`, `[href=/a]`, `div $`, `:nth-child(2n 1)`, `:empty()`) throws
  a `FormatException`, so `select` gives null. 1.0.1 printed ANTLR's errors to the console and matched whatever its
  recovery left: `:not(` matched everything. As in CSS, what is still open at the end is closed (`[href`, `:is(div`, a
  comment), and a leading combinator is taken only at the top and in `:has()` (`> li`, as jsoup and cheerio take it).

1.0.1's example, tests and ANTLR grammar are left out. To move to a newer
pseudom, start from its release and make these changes again.
