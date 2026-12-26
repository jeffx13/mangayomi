import 'dart:math';

import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/chinese.dart';

/// Why something is offered but not taken by itself: it has another length, or
/// may be another season, another show or another [issue] of the right one.
enum DanmakuDoubt { length, season, name, issue }

final _tags = RegExp('<[^>]*>');

/// [text] without the markup searches put around what matched.
String plainText(String text) => text.replaceAll(_tags, '').trim();

/// Letters and digits alone, half width, lower case, in simplified Chinese.
String bareName(String name) {
  final half = String.fromCharCodes(
    plainText(name).runes
        .map((r) => r >= 0xFF01 && r <= 0xFF5E ? r - 0xFEE0 : r),
  );
  return simplified(half.toLowerCase())
      .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');
}

/// The language or quality of a copy, which sites put last: 山海情 原声版.
final _copy = RegExp(
  r'[\s\[(（【·-]*(?:国语|國語|粤语|粵語|普通话|普通話|日语|日語|英语|韩语|原声|双语|'
  r'日配|超清|高清|蓝光|4k|imax|修复|重映|未删减|完整|全网|tv)(?:中字)?版?'
  r'[\s\])）】]*$',
  caseSensitive: false,
);

String _withoutCopy(String name) {
  for (var text = name; ;) {
    final rest = text.replaceFirst(_copy, '');
    if (rest.trim().isEmpty || rest == text) return text;
    text = rest;
  }
}

/// One way to read a name: 庆余年2 is the second of 庆余年 or a name of its own,
/// 风味人间5·香料传奇 the fifth of 风味人间, whose [rest] is 香料传奇.
typedef _Reading = ({String base, int? season, int? year, String rest});

final _seasonMarks = [
  RegExp(r'第\s*([0-9]{1,2}|[一二三四五六七八九十]{1,3})\s*[季部期]'),
  RegExp(r'\bseason\s*([0-9]{1,2})\b', caseSensitive: false),
  RegExp(r'\b([0-9]{1,2})(?:st|nd|rd|th)\s+season\b', caseSensitive: false),
  RegExp(r'(?<![a-z0-9])s([0-9]{1,2})(?![a-z0-9])', caseSensitive: false),
];

/// A number in place of a season, which may as well belong to the name.
final _numberMark = RegExp(r'(?<![0-9.])([0-9]{1,2})(?=\s*$|\s*[·:：—\s]\s*\D)');
final _yearMark = RegExp(r'(?<![0-9])((?:19|20)[0-9]{2})(?![0-9])');
const _romans = 'ⅠⅡⅢⅣⅤⅥⅦⅧⅨⅩ';

List<_Reading> _readings(String name) {
  final text = _withoutCopy(plainText(name)).replaceAllMapped(
    RegExp('[$_romans]'),
    (m) => '${_romans.indexOf(m[0]!) + 1}',
  );
  final found = <_Reading>[
    (base: bareName(text), season: null, year: null, rest: ''),
  ];
  void cut(Match? m, {bool year = false}) {
    if (m == null || m.start == 0) return;
    final base = bareName(text.substring(0, m.start));
    if (base.isEmpty) return;
    final number =
        int.tryParse(m[1]!) ?? ChapterRecognition.chineseNumber(m[1]!);
    found.add((
      base: base,
      season: year ? null : number,
      year: year ? number : null,
      rest: bareName(text.substring(m.end)),
    ));
  }

  for (final mark in _seasonMarks) {
    if (mark.firstMatch(text) case final m? when m.start > 0) {
      cut(m);
      // It says its season: the number is no part of the name.
      return found;
    }
  }
  cut(_yearMark.firstMatch(text), year: true);
  if (found.length == 1) cut(_numberMark.firstMatch(text));
  return found;
}

/// 甄嬛传(别名:后宫甄嬛传), as Youku calls a show by both its names.
final _alias = RegExp(r'[(（]\s*别名\s*[:：]\s*([^)）]+)[)）]');

/// [title] without the second name that stands behind it.
String firstName(String title) => title.replaceFirst(_alias, '').trim();

/// Another cut of a show, or something beside it, under nearly its name.
final _otherCut = RegExp(
  '解说|解读|速看|高光|手语|助听|字幕|中配|配音|卫视版|剪辑|预告|花絮|总集|合集|集锦|'
  '剧场版|动态漫|纯享|加更|抢先|抢鲜|沉浸|大神|直拍|直播|彩蛋|会员|精编|精华|幕后|特辑|'
  '全纪录|vlog|作品集|纪念版|老友记|番外|外传|前传|后传|衍生',
  caseSensitive: false,
);

final _chinese = RegExp(r'[一-鿿]');
final _kana = RegExp(r'[぀-ヿ]');

/// Whether [name] is Chinese rather than Japanese or romanised.
bool isChineseName(String name) =>
    _chinese.hasMatch(name) && !_kana.hasMatch(name);

/// What a candidate has to be: one of [names], in the season asked.
class DanmakuWanted {
  DanmakuWanted(
    this.names,
    this.season, {
    this.film = false,
    this.typed,
    this.year,
    this.beside = '',
  }) {
    for (final name in names) {
      _own.addAll(
        _readings(name)
            .where((r) => r.base.length > 1 || _chinese.hasMatch(r.base)),
      );
    }
  }

  final List<String> names;
  final int season;
  final bool film;

  /// The name typed by hand, among [names].
  final String? typed;

  /// The year of what is asked, where a show has a season each year.
  final int? year;

  /// What is asked calls itself, where it comes beside a show's issues: a show
  /// of its own can hold just these (再见爱人4 沉浸版).
  final String beside;
  final _own = <_Reading>{};
  late final _said = simplified(names.join(' ').toLowerCase());

  String get _name => _withoutCopy(
    typed ?? names.firstWhere(isChineseName, orElse: () => names.first),
  );

  /// What to type into a platform's search: the [typed] name, else the
  /// Chinese one where known, with the season as the platforms write it.
  String get query => queryFor(_name);

  String queryFor(String name) {
    final text = simplified(name);
    return season > 1 && _readings(text).every((r) => r.season == null)
        ? '$text 第$season季'
        : text;
  }

  /// The [query] with its season written out, 现在就出发 第4季 for 现在就出发4,
  /// for a site that takes the number for a part of the name; null where it
  /// has none.
  String? get seasonQuery {
    final text = simplified(_name);
    final said = _readings(text).last;
    final season = said.season;
    if (season == null || season < 2 || said.rest.isNotEmpty) return null;
    final written = '${said.base} 第$season季';
    return bareName(written) == bareName(text) ? null : written;
  }

  /// The same, where [others] are names of it too.
  DanmakuWanted calledAlso(List<String> others) => DanmakuWanted(
    [...names, ...others],
    season,
    film: film,
    typed: typed,
    year: year,
    beside: beside,
  );

  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);
  late final _firsts = {
    for (final one in _own) String.fromCharCode(one.base.runes.first),
  };

  /// Whether [judge] could say yes, told at a glance: for thousands of names.
  bool startsLike(String candidate) {
    final first = _letter.stringMatch(candidate);
    return first != null && _firsts.contains(bareName(first));
  }

  /// The name without its season, for a site that knows the show and not that
  /// season of it; null where that is the [query] itself.
  String? get plainQuery {
    final name = simplified(_name);
    final base = _readings(name).last.base;
    return !isChineseName(base) || base.length < 2 || base == bareName(query)
        ? null
        : base;
  }

  /// Whether the show called [candidate] can be the one, [year] being what the
  /// site says of it, and what speaks against it.
  (bool, DanmakuDoubt?) judge(String candidate, {int? year}) {
    final (:far, :doubt) = rate(candidate, year: year);
    return (far != null, doubt);
  }

  /// Whether what is asked says which season it is.
  late final bool saysSeason = season > 1 || _own.any((r) => r.season != null);

  /// Whether [candidate] bears the show's name, whatever else it says.
  bool holds(String candidate) {
    final name = bareName(candidate);
    return _own.any((mine) => name.contains(mine.base));
  }

  /// [judge], and how far the name is from what is asked, null for no: the
  /// nearest of a site's shows is looked into first.
  ({int? far, DanmakuDoubt? doubt}) rate(String candidate, {int? year}) {
    if (_alias.firstMatch(candidate) case final m?) {
      final one = rate(candidate.replaceRange(m.start, m.end, ''), year: year);
      final other = rate(m[1]!, year: year);
      return (other.far ?? 99) < (one.far ?? 99) ? other : one;
    }
    var text = simplified(_withoutCopy(plainText(candidate)));
    // 声生不息 舞台纯享版 for what is asked beside 声生不息.
    final all = besideIn(text, beside);
    if (all.isNotEmpty) {
      text = text.substring(0, text.toLowerCase().lastIndexOf(all));
    }
    for (final m in _otherCut.allMatches(text)) {
      final word = m[0]!.toLowerCase();
      // A film is what a title's film is.
      if (film && word == '剧场版') continue;
      if (!_said.contains(word)) return (far: null, doubt: null);
    }
    final theirs = _readings(text);
    ({int? far, DanmakuDoubt? doubt})? best;
    for (final mine in _own) {
      for (final their in theirs) {
        if (mine.base != their.base) continue;
        final (far, doubt) = _apart(mine, their, year);
        if (best == null || far < best.far!) best = (far: far, doubt: doubt);
      }
    }
    if (best != null) return best;
    bool any(bool Function(String mine, String their) alike) => _own.any(
      (mine) => theirs.any(
        (their) =>
            mine.base.length > 1 &&
            their.base.length > 1 &&
            alike(mine.base, their.base),
      ),
    );
    // 奔跑吧 lacks more of 奔跑吧大湾区篇 than what only says more than that.
    final more = any((mine, their) => their.contains(mine))
        ? 4
        : any((mine, their) => mine.startsWith(their))
        ? 6
        : null;
    return more == null
        ? (far: null, doubt: null)
        : (far: more + _years(year, this.year), doubt: DanmakuDoubt.name);
  }

  static int _years(int? a, int? b) =>
      a == null || b == null ? 0 : (a - b).abs().clamp(0, 9);

  /// How far two names of one base are apart, and what makes them so.
  (int, DanmakuDoubt?) _apart(_Reading mine, _Reading their, int? siteYear) {
    final asked = mine.year ?? year, said = their.year ?? siteYear;
    if (their.season == null && mine.season == null) {
      if (their.year != null && asked == null) return (4, DanmakuDoubt.season);
      if (asked != null && said != null && asked != said) {
        return (3 + _years(asked, said), DanmakuDoubt.season);
      }
      // The names say no season, the question does.
      if (their.year == null && season > 1) return (4, DanmakuDoubt.season);
    } else {
      final own = mine.season ?? season, other = their.season ?? 1;
      if (own != other) {
        // Where both say it they mean two seasons; else one may count from
        // elsewhere, or by years.
        final both = mine.season != null && their.season != null;
        return ((both ? 14 : 3) + _years(asked, said), DanmakuDoubt.season);
      }
    }
    if (mine.rest != their.rest) {
      // 风味人间5·香料传奇 is 风味人间 第五季: both say which one they are.
      final told = mine.season != null && their.season != null;
      final longer = mine.rest.isEmpty || their.rest.isEmpty;
      return (2, told && longer ? null : DanmakuDoubt.name);
    }
    return (asked != null && asked == said ? 0 : 1, null);
  }
}

/// The part of [kind], what comes beside a show's issues calls itself, that
/// the show called [title] is made of alone: 纯享 of 再见爱人4 纯享版.
String besideIn(String title, String kind) {
  final text = simplified(title).toLowerCase().replaceFirst(_edition, '');
  for (
    var from = max(0, text.length - kind.length);
    from < text.length;
    from++
  ) {
    final end = text.substring(from);
    if (kind.toLowerCase().contains(end) && _otherCut.hasMatch(end)) return end;
  }
  return '';
}

final _edition = RegExp(r'\s*版?\s*$');

/// The entry of [byNumber] that is episode [number], in a list that may count
/// on from the season before.
T? episodeOf<T>(Map<int, T> byNumber, int number) {
  if (byNumber.isEmpty) return null;
  final lowest = byNumber.keys.reduce((a, b) => a < b ? a : b);
  if (lowest > 1 && number < lowest) return byNumber[lowest + number - 1];
  return byNumber[number];
}
