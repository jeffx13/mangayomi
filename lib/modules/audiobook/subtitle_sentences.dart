import 'package:mangayomi/modules/read_aloud/sentences.dart';
import 'package:mangayomi/services/book_voice/line_up.dart';
import 'package:mangayomi/services/subtitles/subtitle_lines.dart';

/// A pause this long ends what was being said.
const _pause = Duration(seconds: 2);

/// A sentence that never ends, in a text without marks, is cut at a line about
/// here, counted as [speechLength] does.
const _long = 240;

/// The sounds that write no spaces between words.
final _unspaced = RegExp(
  r'[\u3000-\u30ff\u3400-\u9fff\uf900-\ufaff\uff00-\uffef]',
);

/// The sentences of a subtitle file's [lines]: lines are joined until one
/// ends, and each sentence is timed by where in its lines it starts and ends.
List<Sentence> sentencesOf(List<SubtitleLine> lines) {
  final out = <Sentence>[];
  var paragraph = 0;
  for (var first = 0; first < lines.length;) {
    var end = first + 1;
    while (end < lines.length &&
        lines[end].start - lines[end - 1].end <= _pause) {
      end++;
    }
    _join(lines.sublist(first, end), paragraph++, out);
    first = end;
  }
  return out;
}

/// Where a line's words stand in the joined text, and when they are heard.
typedef _Part = ({int from, int to, SubtitleLine line});

void _join(List<SubtitleLine> lines, int paragraph, List<Sentence> out) {
  final text = StringBuffer();
  final parts = <_Part>[];
  var last = '';
  for (final line in lines) {
    final words = line.text.split('\n').map((r) => r.trim()).fold('', (a, b) {
      if (a.isEmpty || b.isEmpty) return '$a$b';
      return _spaced(a, b) ? '$a $b' : '$a$b';
    });
    if (words.isEmpty) continue;
    if (last.isNotEmpty && _spaced(last, words)) text.write(' ');
    parts.add((from: text.length, to: text.length + words.length, line: line));
    text.write(words);
    last = words;
  }
  if (parts.isEmpty) return;
  final whole = '$text';

  /// When the letter at [at] is heard.
  int time(int at, {bool end = false}) {
    var part = parts.first;
    for (final p in parts) {
      if (p.from > at - (end ? 1 : 0)) break;
      part = p;
    }
    final (:from, :to, :line) = part;
    final all = speechLength(whole, from, to);
    final into = speechLength(whole, from, at.clamp(from, to));
    final span = line.end - line.start;
    return (line.start + span * (all == 0 ? 0 : into / all)).inMilliseconds;
  }

  final starts = <int>[];
  final ends = sentenceStarts(whole);
  for (final (i, start) in ends.indexed) {
    final next = i + 1 < ends.length ? ends[i + 1] : whole.length;
    var at = start;
    starts.add(at);
    for (final part in parts) {
      if (part.from <= at || part.from >= next) continue;
      if (speechLength(whole, at, part.to.clamp(at, next)) > _long) {
        starts.add(at = part.from);
      }
    }
  }
  for (final (i, start) in starts.indexed) {
    final next = i + 1 < starts.length ? starts[i + 1] : whole.length;
    final said = whole.substring(start, next).trimRight();
    if (said.isEmpty) continue;
    out.add((
      start: time(start),
      end: time(start + said.length, end: true),
      text: said,
      paragraph: paragraph,
    ));
  }
}

bool _spaced(String before, String after) =>
    !_unspaced.hasMatch(before[before.length - 1]) &&
    !_unspaced.hasMatch(after[0]);
