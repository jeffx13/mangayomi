import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/chinese.dart';

const _count = '[0-9]{1,3}|[零〇一二两三四五六七八九十百]{1,5}';

/// Said of what comes beside a show's issues.
const _beside =
    '加更|纯享|花絮|幕后|彩蛋|抢[鲜先]|超前|会员|精[编华选]|沉浸|回顾|特辑|[合全]集|'
    '集锦|番外|外传|衍生|陪看|轻量|轻体量|加餐|加料|直拍|未播|未公开|日记|手记|营业|'
    r'企划|特别[版篇]|大电影|见面会|探班|vlog|plus|reaction|top\s*[0-9]+';

/// 上, 中 or 下, or one half of a part: 中（上）.
const _half = '[上中下](?:\\s*\\(?\\s*[上中下](?=\$|[^\\p{L}]|$_beside)\\)?)?';

/// The part of an issue behind its number: right behind it, unless a word
/// begins with it (第3期上海站), or apart from it; or counted as in 第10期(四)
/// and 第一期01.
const _part =
    '(?:($_half)(?![海国秋班学餐山午线场岸车台乡雨雪年月周])(?:[集篇半](?!\\p{L}))?'
    '|\\s*\\(?\\s*($_half)(?:[集篇半](?!\\p{L}))?\\s*\\)?'
    '(?=\$|[^\\p{L}\\p{N}]|$_beside)'
    r'|\s*\(\s*([一二三四五六1-6])\s*\)|0([1-6])(?![0-9]))?';

final _besideWord = RegExp(_beside);
final _spaces = RegExp(r'\s+');
final _fullWidth = RegExp('[\uFF01-\uFF5E]');
final _notWords = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

final _date = RegExp(
  '第?(?<![0-9])((?:19|20)[0-9]{2})(?:([01][0-9])([0-3][0-9])|'
  '[-./年] ?([0-9]{1,2})[-./月] ?([0-9]{1,2})日?)(?![0-9])期?',
);

/// 171230 names a day of 2017.
final _shortDate = RegExp(r'^([0-9]{2})([01][0-9])([0-3][0-9])(?:期|$)');

/// 1219期, 高糖纯享1224 and 12月19日 tell their day without the year.
final _yearless = RegExp(
  '第?(?<![0-9])(?:([0-9]{1,2})月([0-9]{1,2})日|([01][0-9])([0-3][0-9])'
  r'(?:期|(?=\s*$)))',
);

/// 第3期（下）, 第10期(四), 第一期01 and 01案上.
final _numbered = RegExp(
  '(?:第\\s*($_count)|(?<![0-9])([0-9]{1,3}))\\s*[期案]$_part|先导[片篇]?$_part',
  unicode: true,
);

final _place = RegExp(r'^ep ?[0-9.]+ ?· ?');
final _behindColon = RegExp('期 ?: ?([上中下]) ?:');
final _dot = RegExp(r'[\s·]+$');

/// 纯享下集 and 加更版上.
final _halfAtEnd = RegExp(r'([上中下])[集篇]?$');
final _halfInTitle = RegExp(r'\(\s*([上中下])\s*\)');
final _suffix = RegExp(r'[版篇]$');
final _episode = RegExp(
  '第\\s*(?:$_count)\\s*[集话回](?!顾)|^(?:ep?|第)?\\s*[0-9]{1,3}\$',
);
final _issue = RegExp(
  '第\\s*(?:$_count)\\s*期|^[01][0-9][0-3][0-9]期|^先导[片篇]?|${_date.pattern}',
);
final _whole = RegExp(r'^(?:完整|全网|高清)*(?:正片)?$');

/// An issue of a variety show, or what comes beside its issues, as a source or
/// a site names it: "第3期下", "加更版 · 8月8日", "第1期（上）：嘉宾来了",
/// "20261219期".
class ShowIssue {
  const ShowIssue({
    this.number,
    this.part = '',
    this.day,
    this.yearless = false,
    this.kind = '',
  });

  /// Of 第N期, 0 for the pilot, null where none is said.
  final int? number;

  /// 上, 中 or 下, or 一, 二, 三 and on; empty for a whole one.
  final String part;

  /// The day it aired, at midnight UTC; [yearless] where its year is unknown.
  final DateTime? day;
  final bool yearless;

  /// What an extra calls itself, in letters alone; empty for an issue itself.
  final String kind;

  /// [day] where its year is known.
  DateTime? get fullDay => yearless ? null : day;

  bool get extra => kind.isNotEmpty;

  /// Whether [kind] is one of the usual ones, not a title.
  bool get usual => _besideWord.hasMatch(kind);

  /// Whether nothing is said that tells it from the show's others.
  bool get plain => number == null && day == null && !extra;

  /// [name] of an issue of [show], which may stand before it, aired on [day]
  /// unless the name says when.
  factory ShowIssue.read(String name, {String show = '', DateTime? day}) {
    var text = _tidy(withoutShow(name, show)).replaceFirst(_place, '');
    var yearless = false;
    DateTime? said;
    DateTime? valid(int year, String month, String date) {
      final day = DateTime.utc(year, int.parse(month), int.parse(date));
      return day.month == int.parse(month) && day.day == int.parse(date)
          ? day
          : null;
    }

    if (_date.firstMatch(text) case final m?) {
      said = valid(int.parse(m[1]!), (m[2] ?? m[4])!, (m[3] ?? m[5])!);
      if (said != null) text = text.replaceRange(m.start, m.end, ' ');
    } else if (_shortDate.firstMatch(text) case final m?) {
      said = valid(2000 + int.parse(m[1]!), m[2]!, m[3]!);
      if (said != null) text = text.replaceRange(m.start, m.end, ' ');
    }
    // 第10期 : 下 : … has its half behind a colon.
    text = text.replaceFirstMapped(_behindColon, (m) => '期${m[1]}:');
    final colon = text.indexOf(':');
    var label = (colon < 0 ? text : text.substring(0, colon)).trim();
    if (_yearless.firstMatch(label) case final m?) {
      final about = valid(2000, (m[1] ?? m[3])!, (m[2] ?? m[4])!);
      if (about != null) {
        label = label.replaceRange(m.start, m.end, ' ').trim();
        if (said == null && day == null) {
          said = about;
          yearless = true;
        }
      }
    }
    label = label.replaceFirst(_dot, '');

    int? number;
    var part = '', kind = '';
    // What an issue is called follows its number and a space, or a colon.
    String firstWord(String text) => text.trim().split(' ').first;
    if (_numbered.firstMatch(label) case final m?) {
      final count = m[1] ?? m[2];
      number = count == null
          ? 0
          : int.tryParse(count) ?? ChapterRecognition.chineseNumber(count);
      part = _words(m[3] ?? m[4] ?? m[7] ?? m[8] ?? '');
      if (m[5] ?? m[6] ?? m[9] ?? m[10] case final digit?) {
        part = int.tryParse(digit) == null
            ? digit
            : '一二三四五六'[int.parse(digit) - 1];
      }
      final before = label.substring(0, m.start);
      final after = label.substring(m.end);
      final next = colon < 0 ? firstWord(after) : after;
      kind = _words(before).isNotEmpty
          ? before
          : after.startsWith(' ') && !_besideWord.hasMatch(next)
          ? ''
          : next;
    } else {
      kind = colon < 0 && label.contains(' ') && _besideWord.hasMatch(label)
          ? firstWord(label)
          : label;
    }
    kind = _words(kind);
    if (kind == '期') kind = '';
    if (part.isEmpty) {
      if (_halfAtEnd.firstMatch(kind) case final m?) {
        part = m[1]!;
        kind = kind.substring(0, m.start);
      } else if (_halfInTitle.firstMatch(text) case final m?) {
        part = m[1]!;
      }
    }
    kind = kind.replaceFirst(_suffix, '');
    if (_whole.hasMatch(kind)) kind = '';
    return ShowIssue(
      number: number,
      part: part,
      day: said ?? day,
      yearless: yearless,
      kind: kind,
    );
  }

  /// Whether [name] says that it is an issue: 第3期, a day, the pilot.
  static bool names(String name) {
    final text = _tidy(name);
    return !_episode.hasMatch(text) &&
        (_issue.hasMatch(text) || _shortDate.hasMatch(text));
  }

  /// Whether [name] is an episode's: 第3集, 12.
  static bool namesEpisode(String name) => _episode.hasMatch(_tidy(name));

  /// The day in China at [time], in milliseconds.
  static DateTime dayOf(int time) {
    final there = DateTime.fromMillisecondsSinceEpoch(
      time,
      isUtc: true,
    ).add(const Duration(hours: 8));
    return DateTime.utc(there.year, there.month, there.day);
  }

  /// How many days lie between the two, null where one doesn't say its day.
  int? daysFrom(ShowIssue other) {
    final own = day, theirs = other.day;
    if (own == null || theirs == null) return null;
    DateTime inYear(DateTime day, int year) =>
        DateTime.utc(year, day.month, day.day);
    final (a, b) = yearless
        ? (inYear(own, theirs.year), theirs)
        : other.yearless
        ? (own, inYear(theirs, own.year))
        : (own, theirs);
    return a.difference(b).inDays.abs();
  }

  static String _words(String text) => text.replaceAll(_notWords, '');

  static String _tidy(String text) => simplified(
    text
        .replaceAllMapped(
          _fullWidth,
          (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0xFEE0),
        )
        .toLowerCase(),
  ).replaceAll(_spaces, ' ').trim();

  /// "你好，星期六2026 加更版第1期" without the name of [show], its season and
  /// year; punctuation may differ.
  static String withoutShow(String name, String show) {
    // 种地吧4 is how iQIYI's rows call 种地吧第4季.
    for (final said in {show, show.replaceFirst(_seasonAtEnd, '')}) {
      final wanted = _words(_tidy(said));
      if (wanted.isEmpty) continue;
      var at = 0, matched = 0;
      while (at < name.length && matched < wanted.length) {
        final letter = _words(_tidy(name[at]));
        if (letter.isNotEmpty) {
          if (letter != wanted[matched]) break;
          matched++;
        }
        at++;
      }
      if (matched < wanted.length) continue;
      final rest = name.substring(at).replaceFirst(_seasonBehind, '').trim();
      return rest.isEmpty ? name : rest;
    }
    return name;
  }

  static final _seasonAtEnd = RegExp(
    '\\s*(?:第\\s*(?:$_count)\\s*季|(?<![0-9])(?:20[0-9]{2}|[0-9]{1,2}))\\s*\$',
  );
  static final _seasonBehind = RegExp(
    '^[》\\s]*(?:第\\s*(?:$_count)\\s*季|'
    '(?:20[0-9]{2}|[0-9]{1,2})(?![0-9期案集]))?[》\\s]*',
  );
}
