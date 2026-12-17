/// Picking the right entry out of a title search.
///
/// A library title comes from whichever source it was added from, and those
/// disagree with a metadata database about punctuation, romanisation and how
/// much of a subtitle to keep. Taking the first hit and trusting it is how a
/// lookup ends up confidently describing a different series.
library;

import 'package:mangayomi/utils/chapter_recognition.dart';

/// Lowercased, accents and width folded, punctuation dropped, whitespace
/// collapsed.
///
/// Only separators and marks are removed, so scripts that do not use spaces
/// are left as one token rather than being erased.
String normalizeTitle(String title) =>
    _foldWidthAndAccents(title.toLowerCase())
        .replaceAll(RegExp(r'[^\p{L}\p{N}\p{M}]+', unicode: true), ' ')
        .trim();

const _accentSource = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
const _accentTarget = 'aaaaaaceeeeiiiinooooouuuuyy';

String _foldWidthAndAccents(String text) {
  final out = StringBuffer();
  for (final unit in text.runes) {
    if (unit == 0x3000) {
      out.write(' ');
    } else if (unit >= 0xFF01 && unit <= 0xFF5E) {
      out.writeCharCode(unit - 0xFEE0);
    } else if (unit >= 0x300 && unit <= 0x36F) {
      continue;
    } else {
      final accent = _accentSource.indexOf(String.fromCharCode(unit));
      out.write(accent < 0 ? String.fromCharCode(unit) : _accentTarget[accent]);
    }
  }
  return out.toString();
}

/// What tells one show from the next in a title, however it is written: its
/// name without case, spaces and punctuation, and the season and part it says
/// it is ("第3季", "Season 3", "3rd Season"; "Part 2", "第2クール").
typedef ShowKey = ({String name, int season, int part});

const _ordinal = '([0-9]+|[一二三四五六七八九十]+)';
final _partMark = RegExp('第\\s*$_ordinal\\s*(?:部分|クール)|\\bpart[ .]*([0-9]+)');
final _seasonMark = RegExp(
  '第\\s*$_ordinal\\s*[季期部]|\\bs(?:eason)?\\s*([0-9]+)\\b|'
  '\\b([0-9]+)(?:st|nd|rd|th) season',
);

/// The language of a dub, which sources put last: "（国语）", "中配版", "(Dub)".
final _dubMark = RegExp(
  r'\s*(?:(?:中文配音|国语|國語|日语|日語|粤语|粵語|普通话|中配|日配)版?|'
  r'[(\[（【]\s*(?:中文配音|国语|國語|日语|日語|粤语|粵語|普通话|中配|日配|'
  r'dub(?:bed)?|sub(?:bed)?|uncensored|tv)版?\s*[)\]）】])\s*$',
  caseSensitive: false,
);

/// [title] without the language a source has dubbed it in.
String withoutDub(String title) {
  final name = title.replaceFirst(_dubMark, '').trim();
  return name.isEmpty ? title : name;
}

/// The number [match] found: 3 in "第3季" and in "第三季".
int ordinalIn(Match match) {
  final text = [for (var i = 1; i <= match.groupCount; i++) match[i]]
      .nonNulls
      .first;
  return int.tryParse(text) ?? ChapterRecognition.chineseNumber(text);
}

ShowKey showKey(String title) {
  var season = 1, part = 1;
  final name = _foldWidthAndAccents(withoutDub(title).toLowerCase())
      .replaceAllMapped(_partMark, (m) {
        part = ordinalIn(m);
        return ' ';
      })
      .replaceAllMapped(_seasonMark, (m) {
        season = ordinalIn(m);
        return ' ';
      });
  return (
    name: normalizeTitle(name).replaceAll(' ', ''),
    season: season,
    part: part,
  );
}

List<String> _tokens(String normalized) =>
    normalized.split(' ').where((t) => t.isNotEmpty).toList();

/// How well two titles match, from 0 to 1.
///
/// Token overlap rather than substring, because a database subtitle
/// ("Chainsaw Man: Buddy Stories") shares every word of the shorter title and
/// should still score below the title itself.
double titleSimilarity(String a, String b) {
  final left = normalizeTitle(a);
  final right = normalizeTitle(b);
  if (left.isEmpty || right.isEmpty) return 0;
  if (left == right) return 1;

  final leftTokens = _tokens(left).toSet();
  final rightTokens = _tokens(right).toSet();
  if (leftTokens.isEmpty || rightTokens.isEmpty) return 0;

  final shared = leftTokens.intersection(rightTokens).length;
  if (shared == 0) return 0;
  return shared / leftTokens.union(rightTokens).length;
}

/// The best of [candidates] for [query], or null when none is close enough.
///
/// Each candidate is every name the database knows it by, so a library holding
/// the Japanese title still matches an entry whose English title is different
/// but which lists both.
///
/// Returning null matters as much as returning a match: "nothing related was
/// found" is a true answer, and the relations of some other series is not.
int? bestTitleMatch(
  String query,
  List<List<String>> candidates, {
  double floor = 0.5,
}) {
  var bestIndex = -1;
  var bestScore = 0.0;

  for (var i = 0; i < candidates.length; i++) {
    for (final title in candidates[i]) {
      final score = titleSimilarity(query, title);
      // Strictly greater, so an earlier candidate wins a tie. The search comes
      // back in the database's own relevance order and that is a better
      // tiebreak than position in this loop.
      if (score > bestScore) {
        bestScore = score;
        bestIndex = i;
      }
    }
  }

  return bestScore >= floor ? bestIndex : null;
}
