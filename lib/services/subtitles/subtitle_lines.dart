/// The lines of an SRT, VTT, ASS/SSA or LRC file, as plain text.
library;

import 'dart:math';

/// One line with its time: [text], and [second] where the file says the same
/// in two languages at once.
typedef SubtitleLine = ({
  Duration start,
  Duration end,
  String text,
  String? second,
});

final _time = RegExp(r'(?:(\d+):)?(\d{1,2}):(\d{1,2})[,.](\d{1,3})');

Duration? _timeOf(String text) {
  final m = _time.firstMatch(text);
  if (m == null) return null;
  return Duration(
    hours: int.parse(m[1] ?? '0'),
    minutes: int.parse(m[2]!),
    seconds: int.parse(m[3]!),
    milliseconds: int.parse(m[4]!.padRight(3, '0')),
  );
}

final _assTags = RegExp(r'\{[^}]*\}');
final _assDrawing = RegExp(r'\{[^}]*\\p[1-9][^}]*\}.*?(\{[^}]*\\p0[^}]*\}|$)');
final _htmlTags = RegExp('<[^>]*>');

String _plain(String line) => line
    .replaceAll(_assDrawing, '')
    .replaceAll(_assTags, '')
    .replaceAll(_htmlTags, '')
    .replaceAll(r'\h', ' ')
    .replaceAll('&lrm;', '')
    .replaceAll('&rlm;', '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .trim();

final _cjk = RegExp(r'[぀-ヿ一-鿿가-힣]');
final _letter = RegExp(r'\p{L}', unicode: true);

/// The rows of one line, those of one script together, apart from the other's.
(String, String?) _twoLanguages(List<String> rows) {
  final cjk = <String>[], other = <String>[];
  var cjkFirst = false;
  for (final row in rows) {
    if (_cjk.hasMatch(row)) {
      cjkFirst |= other.isEmpty && cjk.isEmpty;
      cjk.add(row);
    } else if (_letter.hasMatch(row)) {
      other.add(row);
    } else {
      // Numbers and marks go with what stands before them.
      (other.isEmpty || cjk.isNotEmpty && cjkFirst ? cjk : other).add(row);
    }
  }
  if (cjk.isEmpty || !other.any(_letter.hasMatch)) {
    return (rows.join('\n'), null);
  }
  final (first, second) = cjkFirst ? (cjk, other) : (other, cjk);
  return (first.join('\n'), second.join('\n'));
}

final _stamp = RegExp(r'\[(\d{1,3}):(\d{2})(?:[.:](\d{1,3}))?\]');
final _lrcRow = RegExp(r'^\s*(\[\d{1,3}:\d{2}(?:[.:]\d{1,3})?\]\s*)+');
final _lrcOffset = RegExp(r'^\s*\[offset:\s*([+-]?\d+)\]', multiLine: true);

/// An LRC file says when a line starts alone: it lasts until the next.
List<(Duration, Duration, List<String>)> _lrc(String file, List<String> rows) {
  // A positive offset shows the words sooner.
  final early = int.parse(_lrcOffset.firstMatch(file)?[1] ?? '0');
  final at = <int, List<String>>{};
  for (final row in rows) {
    final head = _lrcRow.matchAsPrefix(row);
    if (head == null) continue;
    final text = _plain(row.substring(head.end));
    for (final m in _stamp.allMatches(head[0]!)) {
      final ms =
          int.parse(m[1]!) * 60000 +
          int.parse(m[2]!) * 1000 +
          int.parse((m[3] ?? '').padRight(3, '0'));
      // An empty one ends the line before it.
      (at[max(0, ms - early).toInt()] ??= []).addAll([
        if (text.isNotEmpty) text,
      ]);
    }
  }
  final starts = at.keys.toList()..sort();
  return [
    for (final (i, start) in starts.indexed)
      if (at[start]!.isNotEmpty)
        (
          Duration(milliseconds: start),
          Duration(
            milliseconds: i + 1 < starts.length ? starts[i + 1] : start + 5000,
          ),
          at[start]!,
        ),
  ];
}

/// The lines of [file], in the order of time.
List<SubtitleLine> parseSubtitleLines(String file) {
  final rows = file.replaceAll('\r', '').split('\n');
  final found = <(Duration, Duration, List<String>)>[];
  if (rows.any((r) => r.startsWith('Dialogue:'))) {
    var count = 10, start = 1, end = 2;
    var events = false;
    for (final row in rows) {
      if (row.startsWith('[')) {
        events = row.trim().toLowerCase() == '[events]';
      } else if (events && row.startsWith('Format:')) {
        final names = [
          for (final n in row.substring(7).split(',')) n.trim().toLowerCase(),
        ];
        count = names.length;
        start = names.indexOf('start');
        end = names.indexOf('end');
      } else if (row.startsWith('Dialogue:') && start >= 0 && end >= 0) {
        final fields = row.substring(9).split(',');
        if (fields.length < count) continue;
        final from = _timeOf(fields[start]), to = _timeOf(fields[end]);
        if (from == null || to == null) continue;
        // The text is last and may hold commas.
        final text = [
          for (final part
              in fields.sublist(count - 1).join(',').split(RegExp(r'\\[Nn]')))
            _plain(part),
        ].where((t) => t.isNotEmpty).toList();
        if (text.isNotEmpty) found.add((from, to, text));
      }
    }
  } else if (!rows.any((r) => r.contains('-->')) &&
      rows.any(_lrcRow.hasMatch)) {
    found.addAll(_lrc(file, rows));
  } else {
    for (var i = 0; i < rows.length; i++) {
      final arrow = rows[i].indexOf('-->');
      if (arrow < 0) continue;
      final from = _timeOf(rows[i].substring(0, arrow));
      final to = _timeOf(rows[i].substring(arrow + 3));
      if (from == null || to == null) continue;
      final text = <String>[];
      while (i + 1 < rows.length && rows[i + 1].trim().isNotEmpty) {
        // A file without blank lines between its entries.
        if (rows[i + 1].contains('-->')) {
          if (text.isNotEmpty && int.tryParse(text.last) != null) {
            text.removeLast();
          }
          break;
        }
        final plain = _plain(rows[++i]);
        if (plain.isNotEmpty) text.add(plain);
      }
      if (text.isNotEmpty) found.add((from, to, text));
    }
  }
  // Two languages in two entries of one time are one line too.
  final joined = <(Duration, Duration), List<String>>{};
  for (final (from, to, text) in found) {
    final rows = joined[(from, to)] ??= [];
    rows.addAll(text.where((t) => !rows.contains(t)));
  }
  final lines = [
    for (final MapEntry(key: (from, to), :value) in joined.entries)
      if (_twoLanguages(value) case (final text, final second))
        (start: from, end: to, text: text, second: second),
  ];
  return lines..sort((a, b) => a.start.compareTo(b.start));
}
