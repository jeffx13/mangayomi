import 'dart:convert';

final _function = RegExp(r':(-?[_a-zA-Z][\w-]*)\(');

/// An attribute selector's inside with a case flag after its value.
final _flagged = RegExp(
  r'''^(\s*)([^=]*?=\s*(?:"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|(?:[^\s"'\\]|\\.)+))\s+([iIsS])\s*$''',
);

/// Marks an attribute that [encodeArguments] found flagged `i`, which the
/// grammar has no place for.
const ignoreCaseMark = '-pseudom-i-';

/// Marks one flagged `s`.
const exactCaseMark = '-pseudom-s-';

/// [selector] with the argument of each functional pseudo-class written as a
/// hex identifier, which [decodeArgument] undoes, so that it reaches its
/// handler whole: the grammar would split a selector list at its comma and
/// refuse a relative selector. `:not(` becomes `:inot(`, which the grammar
/// would otherwise read as a narrower negation of its own. An attribute's
/// case flag goes too, marking its name with [ignoreCaseMark] or
/// [exactCaseMark].
String encodeArguments(String selector) {
  final out = StringBuffer();
  var i = 0;
  while (i < selector.length) {
    if (selector[i] == '[') {
      final close = _bracket(selector, i + 1);
      final flagged = close == -1
          ? null
          : _flagged.firstMatch(selector.substring(i + 1, close));
      if (flagged != null) {
        final ignoreCase = flagged[3]!.toLowerCase() == 'i';
        out.write(
          '[${flagged[1]}${ignoreCase ? ignoreCaseMark : exactCaseMark}'
          '${flagged[2]}]',
        );
        i = close + 1;
        continue;
      }
    }
    final function =
        selector[i] == ':' ? _function.matchAsPrefix(selector, i) : null;
    final close = function == null ? -1 : _closing(selector, function.end);
    if (close == -1) {
      final end = _skip(selector, i);
      out.write(selector.substring(i, end));
      i = end;
      continue;
    }
    final name = function![1]!;
    final hex = utf8
        .encode(selector.substring(function.end, close))
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    out.write(':${name.toLowerCase() == 'not' ? 'inot' : name}(zq$hex)');
    i = close + 1;
  }
  return out.toString();
}

/// [selector] with what is still open at its end closed, as CSS reads it: a
/// comment, a string, then brackets and parentheses, innermost first.
String closeAtEnd(String selector) {
  final open = <String>[];
  var i = 0;
  while (i < selector.length) {
    final char = selector[i];
    if (char == '/' && i + 1 < selector.length && selector[i + 1] == '*') {
      final end = selector.indexOf('*/', i + 2);
      if (end == -1) {
        return '$selector*/${open.reversed.join()}';
      }
      i = end + 2;
      continue;
    }
    if (char == '"' || char == "'") {
      final end = _skip(selector, i);
      if (end == selector.length &&
          (end - i < 2 ||
              selector[end - 1] != char ||
              _escaped(selector, end - 1))) {
        return '$selector$char${open.reversed.join()}';
      }
      i = end;
      continue;
    }
    if (char == '(') {
      open.add(')');
    } else if (char == '[') {
      open.add(']');
    } else if (open.isNotEmpty && char == open.last) {
      open.removeLast();
    }
    i = _skip(selector, i);
  }
  return selector + open.reversed.join();
}

/// Whether the character at [i] follows an odd run of backslashes.
bool _escaped(String text, int i) {
  var slashes = 0;
  while (i - slashes - 1 >= 0 && text[i - slashes - 1] == '\\') {
    slashes++;
  }
  return slashes.isOdd;
}

/// [list] cut at the commas between its selectors, not those in brackets,
/// parentheses or quotes.
List<String> splitList(String list) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  var i = 0;
  while (i < list.length) {
    final char = list[i];
    if (char == '(' || char == '[') {
      depth++;
    } else if (char == ')' || char == ']') {
      depth--;
    } else if (char == ',' && depth == 0) {
      parts.add(list.substring(start, i));
      start = i + 1;
    }
    i = _skip(list, i);
  }
  parts.add(list.substring(start));
  return parts;
}

/// The argument [encodeArguments] wrote as [text].
String decodeArgument(String text) {
  final hex = text.trim();
  if (!hex.startsWith('zq')) {
    return text;
  }
  return utf8.decode([
    for (var i = 2; i + 1 < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
}

/// Where the bracket opened before [start] closes, or -1.
int _bracket(String selector, int start) {
  var i = start;
  while (i < selector.length && selector[i] != ']') {
    i = _skip(selector, i);
  }
  return i < selector.length ? i : -1;
}

/// Where the parenthesis opened before [start] closes, or -1.
int _closing(String selector, int start) {
  var depth = 1;
  var i = start;
  while (i < selector.length) {
    final char = selector[i];
    if (char == '(') {
      depth++;
    } else if (char == ')' && --depth == 0) {
      return i;
    }
    i = _skip(selector, i);
  }
  return -1;
}

/// The end of the character, escape or quoted string at [i].
int _skip(String selector, int i) {
  final char = selector[i];
  if (char == '\\') {
    return i + 2 < selector.length ? i + 2 : selector.length;
  }
  if (char != '"' && char != "'") {
    return i + 1;
  }
  var j = i + 1;
  while (j < selector.length && selector[j] != char) {
    j += selector[j] == '\\' ? 2 : 1;
  }
  return j < selector.length ? j + 1 : selector.length;
}
