// The user's pronunciation rules: replacements applied to text before a
// voice speaks it.

/// One replacement: [find] becomes [replace], as plain text or a regular
/// expression.
class SpeechRule {
  const SpeechRule({
    required this.find,
    this.replace = '',
    this.regex = false,
    this.enabled = true,
  });

  final String find;
  final String replace;
  final bool regex;
  final bool enabled;

  factory SpeechRule.fromJson(Map<String, dynamic> j) => SpeechRule(
    find: j['find'] is String ? j['find'] as String : '',
    replace: j['replace'] is String ? j['replace'] as String : '',
    regex: j['regex'] == true,
    enabled: j['enabled'] != false,
  );

  Map<String, dynamic> toJson() => {
    'find': find,
    'replace': replace,
    'regex': regex,
    'enabled': enabled,
  };

  SpeechRule copyWith({
    String? find,
    String? replace,
    bool? regex,
    bool? enabled,
  }) => SpeechRule(
    find: find ?? this.find,
    replace: replace ?? this.replace,
    regex: regex ?? this.regex,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is SpeechRule &&
      other.find == find &&
      other.replace == replace &&
      other.regex == regex &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(find, replace, regex, enabled);
}

/// Text after the rules, with a way back to the original's offsets.
class SpokenText {
  SpokenText._(this.text, this._original, this._steps);

  /// The text to speak.
  final String text;
  final int _original;

  // One step per rule that changed the text, in the order applied.
  final List<_Step> _steps;

  /// The offset in the original text of [spokenOffset] in [text]: the start
  /// of the span a replacement made, or the offset shifted by what earlier
  /// replacements added or removed.
  int sourceOffset(int spokenOffset) {
    var o = spokenOffset < 0 ? 0 : spokenOffset;
    if (o >= text.length) return _original;
    for (var i = _steps.length - 1; i >= 0; i--) {
      o = _steps[i].back(o);
    }
    return o > _original ? _original : o;
  }

  /// The span of the original text that [start, end) in [text] stands for:
  /// all of what a replacement replaced, for a word inside it.
  (int, int) sourceRange(int start, int end) {
    var last = end > text.length ? text.length : end;
    for (var i = _steps.length - 1; i >= 0; i--) {
      last = _steps[i].backEnd(last);
    }
    return (sourceOffset(start), last > _original ? _original : last);
  }

  /// The offset in [text] of [sourceOffset] in the original text: the start
  /// of the replacement, for a place inside what it replaced.
  int spokenOffset(int sourceOffset) {
    var o = sourceOffset;
    for (final step in _steps) {
      o = step.forward(o);
    }
    return o > text.length ? text.length : o;
  }
}

// The spans one rule replaced: [outStart, outEnd) in its output stands for
// [inStart, inEnd) in its input.
class _Step {
  _Step(this.outStart, this.outEnd, this.inStart, this.inEnd);
  final List<int> outStart, outEnd, inStart, inEnd;

  // The last span that starts at or before [o], or -1.
  static int _find(List<int> starts, int o) {
    var lo = 0, hi = starts.length - 1, at = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (starts[mid] <= o) {
        at = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return at;
  }

  int back(int o) {
    final at = _find(outStart, o);
    if (at < 0) return o;
    return o < outEnd[at] ? inStart[at] : o + inEnd[at] - outEnd[at];
  }

  /// [back] for the end of a span, exclusive: the end of what was replaced,
  /// for an end inside a replacement.
  int backEnd(int o) {
    final at = _find(outStart, o - 1);
    if (at < 0) return o;
    return o - 1 < outEnd[at] ? inEnd[at] : o + inEnd[at] - outEnd[at];
  }

  int forward(int o) {
    final at = _find(inStart, o);
    if (at < 0) return o;
    return o < inEnd[at] ? outStart[at] : o + outEnd[at] - inEnd[at];
  }
}

final _compiled = <String, RegExp?>{};

RegExp? _regExp(String pattern) {
  if (_compiled.length > 256) _compiled.clear();
  return _compiled.putIfAbsent(pattern, () {
    try {
      return RegExp(pattern, unicode: true);
    } on FormatException {
      return null;
    }
  });
}

/// Why [pattern] is not a regular expression, or null when it is one.
String? validateSpeechPattern(String pattern) {
  if (pattern.isEmpty) return null;
  try {
    RegExp(pattern, unicode: true);
    return null;
  } on FormatException catch (e) {
    return e.message;
  }
}

String _expand(String template, Match m) {
  if (!template.contains(r'$')) return template;
  final b = StringBuffer();
  for (var i = 0; i < template.length; i++) {
    final c = template[i];
    if (c != r'$' || i + 1 == template.length) {
      b.write(c);
      continue;
    }
    final n = template[i + 1];
    if (n == r'$') {
      b.write(r'$');
      i++;
    } else if (n == '&') {
      b.write(m[0]);
      i++;
    } else if (n.codeUnitAt(0) >= 0x31 &&
        n.codeUnitAt(0) <= 0x39 &&
        n.codeUnitAt(0) - 0x30 <= m.groupCount) {
      b.write(m[n.codeUnitAt(0) - 0x30] ?? '');
      i++;
    } else {
      b.write(c);
    }
  }
  return b.toString();
}

/// What books decorate their lines with, which a voice may say by name, and a
/// line of marks alone. A ○ among letters is a zero: 二○○八.
const _decorations = SpeechRule(
  find:
      r'^[^\p{L}\p{N}]+$'
      r'|[\u2022\u203b\u3013\u25a0-\u25ca\u25cc-\u2775\u2794-\u27bf]+'
      r'|(?<![\p{L}\p{N}\u25cb])\u25cb(?![\p{L}\p{N}\u25cb])',
  regex: true,
);

/// [text] with each enabled rule applied in order to the previous one's
/// output, then without its decorations. A rule with an empty find or an
/// invalid pattern is skipped.
SpokenText applySpeechRules(String text, List<SpeechRule> rules) {
  var current = text;
  final steps = <_Step>[];
  for (final rule in [...rules, _decorations]) {
    if (!rule.enabled || rule.find.isEmpty) continue;
    final Iterable<Match> found;
    if (rule.regex) {
      final re = _regExp(rule.find);
      if (re == null) continue;
      found = re.allMatches(current);
    } else {
      found = _literal(current, rule.find);
    }
    final b = StringBuffer();
    final step = _Step([], [], [], []);
    var read = 0;
    for (final m in found) {
      if (m.end == m.start) continue;
      b.write(current.substring(read, m.start));
      final out = b.length;
      b.write(rule.regex ? _expand(rule.replace, m) : rule.replace);
      step.outStart.add(out);
      step.outEnd.add(b.length);
      step.inStart.add(m.start);
      step.inEnd.add(m.end);
      read = m.end;
    }
    if (step.outStart.isEmpty) continue;
    b.write(current.substring(read));
    current = b.toString();
    steps.add(step);
  }
  return SpokenText._(current, text.length, steps);
}

Iterable<Match> _literal(String text, String find) sync* {
  var at = text.indexOf(find);
  while (at >= 0) {
    yield _Hit(at, at + find.length);
    at = text.indexOf(find, at + find.length);
  }
}

class _Hit implements Match {
  _Hit(this.start, this.end);
  @override
  final int start, end;
  @override
  String? operator [](int group) => null;
  @override
  String? group(int group) => null;
  @override
  List<String?> groups(List<int> groupIndices) => const [];
  @override
  int get groupCount => 0;
  @override
  String get input => '';
  @override
  Pattern get pattern => '';
}
