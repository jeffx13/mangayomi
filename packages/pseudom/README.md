# pseudom 1.0.1, vendored

[hubble459/pseudom](https://github.com/hubble459/pseudom) 1.0.1 (MIT, see LICENSE), the selector engine behind the
extensions' `select` and `selectFirst` (lib/utils/extensions/dom_extensions.dart), copied here so attributes match as
CSS defines them. What differs from 1.0.1, in `Selector.matches` (lib/src/selector/selector.dart) and the visitor that
builds selectors (lib/src/selector/css_selector_visitor.dart); every other file differs only by `dart format`:

- `.name` and `[attr~=name]` match a whole word of the whitespace-separated value. 1.0.1 searched the value for the
  regular expression `\bname\b`, so `.info` also matched `col-info-desc` (a hyphen is a word boundary) and a name
  holding `.` or `+` was read as regex syntax.
- `[attr|=name]` matches `name` and `name-` followed by anything; 1.0.1 looked for `name` after any word boundary.
- `[attr~=""]`, `[attr^=""]`, `[attr$=""]` and `[attr*=""]` match nothing, as in CSS, and neither does `[attr~="a b"]`;
  1.0.1 matched every element that has the attribute, or the words in a row.
- Class names, ids, attribute names and values have their CSS escapes undone (`.md\:flex`, `#a\.b`, `.\31 x`,
  `[title="say \"hi\""]`), and a quoted value loses only its own quotes. 1.0.1 kept the backslashes, which worked only for a class whose escape meant the same in a regular
  expression, and trimmed every quote off both ends.

1.0.1's example, tests and ANTLR grammar are left out. To move to a newer
pseudom, start from its release and make these changes again.
