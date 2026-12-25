import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Design values written by hand where Shiori has a token, and words in the
/// accent. One with a reason says so on its line or the line above, `// shiori:
/// <reason>`, or once for its whole file, `// shiori-file: <reason>`.
const _patterns = {
  // Colors.black, Colors.white and Colors.transparent are allowed: they are
  // what a contrast decision returns, or no colour at all.
  'named colour (Colors.*)':
      r'\bColors\.(?!black\b|white\b|transparent\b)[a-zA-Z]\w*',
  'hex colour (Color(0x...))': r'\bColor\(\s*0x[0-9A-Fa-f]{8}\s*\)',
  'font size (fontSize: n)': r'\bfontSize:\s*[0-9]',
  'corner radius (BorderRadius.circular(n))':
      r'BorderRadius\.circular\(\s*[0-9]',
  // Motion only: a value given to something named for its duration. Timers,
  // delays and gesture windows are behaviour, not motion, and stay free.
  'animation duration (duration: Duration(milliseconds: n))':
      r'\b\w*[dD]uration\w*\s*[:=]\s*(?:const\s+)?'
      r'Duration\(\s*milliseconds:\s*[0-9]',
  // On Material's secondaryContainer, the ground of what is chosen.
  'tonal button': r'\.(?:tonal|tonalIcon|filledTonal)\(',
};

const _tokenFor = {
  'named colour (Colors.*)': 'context.shiori.color',
  'hex colour (Color(0x...))': 'context.shiori.color',
  'font size (fontSize: n)': 'context.shiori.text',
  'corner radius (BorderRadius.circular(n))': 'ShioriShape',
  'animation duration (duration: Duration(milliseconds: n))': 'ShioriMotion',
  'tonal button': 'ShioriButton.secondary, or an IconButton on ink2,',
};

/// What gives words their color.
final _wordStyle = RegExp(
  r'\b(?:TextStyle|\.copyWith|'
  r'(?:Text|Outlined|Elevated|Filled|MenuItem|Segmented)Button\.styleFrom)\(',
);

final _accent = RegExp(r'\b(?:accent|accentInk|primaryColor)\b|\.primary\b');

final _onFill = RegExp(r'\bonFill\([^()]*\)');

/// The offsets in [source] where a text style or a text button's style takes
/// its color from the accent.
Iterable<int> _accentWords(String source) sync* {
  for (final call in _wordStyle.allMatches(source)) {
    var depth = 0;
    var from = call.end;
    for (var i = call.end; i < source.length && depth >= 0; i++) {
      final char = source[i];
      if (source.startsWith('//', i)) {
        i = source.indexOf('\n', i);
        if (i < 0) break;
        continue;
      }
      if (char == "'" || char == '"') {
        do {
          i++;
          if (i < source.length && source[i] == r'\') i += 2;
        } while (i < source.length && source[i] != char);
        continue;
      }
      if ('([{'.contains(char)) depth++;
      if (')]}'.contains(char)) depth--;
      if (depth < 0 || (depth == 0 && char == ',')) {
        final argument = source.substring(from, i);
        final color = RegExp(r'^\s*(?:color|foregroundColor):')
            .firstMatch(argument.replaceAll(RegExp(r'//.*'), ''));
        // The color that reads on the accent is not the accent.
        final accent = color == null
            ? null
            : _accent.firstMatch(
                argument.replaceAllMapped(_onFill, (m) => ' ' * m[0]!.length),
              );
        if (accent != null) yield from + accent.start;
        from = i + 1;
      }
    }
  }
}

final _allow = RegExp(r'//\s*shiori:\s*\S');
final _allowFile = RegExp(r'//\s*shiori-file:\s*\S');

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) =>
            f.path.endsWith('.dart') &&
            !f.path.endsWith('.g.dart') &&
            !f.path.endsWith('.freezed.dart'),
      )
      .toList();

  for (final MapEntry(key: name, value: pattern) in _patterns.entries) {
    test('no $name in lib without a reason', () {
      final regex = RegExp(pattern);
      final offenders = <String>[];
      for (final file in files) {
        final lines = file.readAsLinesSync();
        if (lines.any(_allowFile.hasMatch)) continue;
        for (var i = 0; i < lines.length; i++) {
          if (!regex.hasMatch(lines[i])) continue;
          final reasoned =
              _allow.hasMatch(lines[i]) ||
              (i > 0 && _allow.hasMatch(lines[i - 1]));
          if (!reasoned) offenders.add('${file.path}:${i + 1}');
        }
      }
      expect(
        offenders,
        isEmpty,
        reason:
            'Use ${_tokenFor[name]} instead of a literal, or give the literal '
            'a "// shiori: <reason>" comment; see docs/design/DESIGN.md.',
      );
    });
  }

  test('no word in the accent in lib without a reason', () {
    final offenders = <String>[];
    for (final file in files) {
      final lines = file.readAsLinesSync();
      if (lines.any(_allowFile.hasMatch)) continue;
      final source = lines.join('\n');
      for (final at in _accentWords(source)) {
        final i = '\n'.allMatches(source.substring(0, at)).length;
        final reasoned =
            _allow.hasMatch(lines[i]) ||
            (i > 0 && _allow.hasMatch(lines[i - 1]));
        if (!reasoned) offenders.add('${file.path}:${i + 1}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'No word is in the accent: use context.shiori.color.fg or fgMuted, '
          'bolder on the color.chosen ground for what is picked, or give the '
          'line a "// shiori: <reason>" comment; see docs/design/DESIGN.md.',
    );
  });

  test('the accent is found in a word, not in an icon or a fill', () {
    int found(String source) => _accentWords(source).length;
    expect(found('TextStyle(color: c.accentInk)'), 1);
    expect(
      found('TextStyle(\n  fontWeight: w,\n  color: scheme.primary,\n)'),
      1,
    );
    expect(
      found('meta.copyWith(color: on ? context.shiori.color.accent : f)'),
      1,
    );
    expect(found('TextButton.styleFrom(foregroundColor: c.accentInk)'), 1);
    expect(found('TextStyle(color: c.onAccent)'), 0);
    expect(found('TextStyle(color: on ? ShioriColors.onFill(accent) : f)'), 0);
    expect(found('TextStyle(color: scheme.onPrimary)'), 0);
    expect(found('Icon(Symbols.check, color: c.accentInk)'), 0);
    expect(found('BoxDecoration(color: c.accent)'), 0);
    expect(found('style.copyWith(color: c.fg, shadows: [c.accent])'), 0);
  });

  test('a reason is never left empty', () {
    final empty = RegExp(r'//\s*shiori(?:-file)?:\s*$');
    final offenders = <String>[];
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (empty.hasMatch(lines[i])) offenders.add('${file.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
