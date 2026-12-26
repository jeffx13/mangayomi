import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

class _WordSet {
  final List<String> words;
  late final List<String> _lowerWords;

  _WordSet(this.words) {
    _lowerWords = words.map((w) => w.toLowerCase()).toList();
  }

  /// Whether a word of the date text is one of the set's, or a longer form ("weeks").
  /// Short words match whole tokens; scripts without spaces ("天") may match anywhere.
  bool matchesUnit(String lowerDate, List<String> tokens) {
    for (final word in _lowerWords) {
      if (word.runes.any((r) => r > 0x24F)) {
        if (lowerDate.contains(word)) return true;
      } else if (word.length <= 2) {
        if (tokens.contains(word)) return true;
      } else if (tokens.any((t) => t.startsWith(word))) {
        return true;
      }
    }
    return false;
  }

  bool startsWith(String dateString) {
    final lower = dateString.toLowerCase();
    for (final word in _lowerWords) {
      if (lower.startsWith(word)) return true;
    }
    return false;
  }

  bool endsWith(String dateString) {
    final lower = dateString.toLowerCase();
    for (final word in _lowerWords) {
      if (lower.endsWith(word)) return true;
    }
    return false;
  }
}

final Set<String> _initializedLocales = {};

/// Parses a list of dates to millisecondsSinceEpoch strings. A date that is
/// missing or unreadable comes back as '' so the caller keeps the stored one.
List parseDates(List value, String dateFormat, String dateFormatLocale) {
  final val = [for (final e in value) e?.toString().trim() ?? ''];
  if (val.every((s) => s.isEmpty)) return [];

  final valD = <String>[];

  for (final date in val) {
    valD.add(
      date.isEmpty
          ? ''
          : parseChapterDate(date, dateFormat, dateFormatLocale, (v) {
              if (!v.$3) {
                dateFormat = v.$1;
                dateFormatLocale = v.$2;
              }
            }),
    );
  }
  return valD;
}

final RegExp _digitsOnlyRegExp = RegExp(r'^\d+$');
final RegExp _digitsRegExp = RegExp(r'\d+');
final RegExp _ordinalRegExp = RegExp(
  r'(\d+)(st|nd|rd|th)\b',
  caseSensitive: false,
);
final RegExp _hasLettersRegExp = RegExp(r'\p{L}', unicode: true);
final RegExp _wordRegExp = RegExp(r'[\p{L}\p{M}]+', unicode: true);

final _WordSet _yesterdayWords = _WordSet([
  'yesterday',
  'ayer',
  'hier',
  'ieri',
  'gestern',
  'dün',
  'kemarin',
  'يوم واحد',
  'أمس',
  '昨天',
  'hôm qua',
]);
final _WordSet _todayWords = _WordSet([
  'today',
  'hoy',
  "aujourd'hui",
  'oggi',
  'heute',
  'bugün',
  'hari ini',
  'اليوم',
  '今天',
  'hôm nay',
]);
final _WordSet _twoDaysAgoWords = _WordSet([
  'يومين',
  'anteayer',
  'avant-hier',
  "l'altro ieri",
  'vorgestern',
  '前天',
  'hôm kia',
]);
final _WordSet _agoSuffixWords = _WordSet([
  'ago',
  'atrás',
  'önce',
  'قبل',
  'fa',
  'vor',
  'trước',
]);
final _WordSet _agoPrefixWords = _WordSet(['hace', 'il y a', 'vor']);

final _WordSet _daysWords = _WordSet([
  'hari',
  'gün',
  'jour',
  'día',
  'dia',
  'day',
  'วัน',
  'ngày',
  'giorni',
  'giorno',
  'أيام',
  '天',
  'd',
  'tage',
  'tag',
]);
final _WordSet _hoursWords = _WordSet([
  'jam',
  'saat',
  'heure',
  'hora',
  'hour',
  'ชั่วโมง',
  'giờ',
  'ore',
  'ساعة',
  '小时',
  'h',
  'stunden',
  'stunde',
]);
final _WordSet _minutesWords = _WordSet([
  'menit',
  'dakika',
  'min',
  'minute',
  'minuto',
  'นาที',
  'دقائق',
  'm',
  'minuten',
]);
final _WordSet _secondsWords = _WordSet([
  'detik',
  'segundo',
  'second',
  'วินาที',
  'sec',
  's',
  'sekunden',
]);
final _WordSet _weeksWords = _WordSet([
  'week',
  'semana',
  'semaine',
  'woche',
  'settimana',
  'settimane',
  'tuần',
  'w',
]);
final _WordSet _monthsWords = _WordSet([
  'month',
  'mes',
  'mois',
  'monat',
  'mese',
  'tháng',
  'mês',
]);
final _WordSet _yearsWords = _WordSet([
  'year',
  'año',
  'an',
  'ans',
  'jahr',
  'anno',
  'anni',
  'năm',
  'ano',
]);

final Map<String, DateFormat> _dateFormatCache = {};
final Set<String> _unreadableShapes = {};

DateFormat? _tryGetDateFormat(String pattern, String locale) {
  final key = '$pattern|$locale';
  final cached = _dateFormatCache[key];
  if (cached != null) return cached;
  try {
    if (locale.isNotEmpty && !_initializedLocales.contains(locale)) {
      try {
        initializeDateFormatting(locale);
      } catch (_) {}
      _initializedLocales.add(locale);
    }
    final format = DateFormat(pattern, locale.isEmpty ? null : locale);
    if (_dateFormatCache.length > 500) {
      _dateFormatCache.clear();
    }
    _dateFormatCache[key] = format;
    return format;
  } catch (_) {
    return null;
  }
}

int _parseRelativeDate(String date, String lowerDate, DateTime cal) {
  final match = _digitsRegExp.firstMatch(date);
  if (match == null) return 0;
  final number = int.tryParse(match.group(0)!);
  if (number == null) return 0;
  final tokens = _wordRegExp
      .allMatches(lowerDate)
      .map((m) => m.group(0)!)
      .toList();

  if (_daysWords.matchesUnit(lowerDate, tokens)) {
    return cal.subtract(Duration(days: number)).millisecondsSinceEpoch;
  } else if (_hoursWords.matchesUnit(lowerDate, tokens)) {
    return cal.subtract(Duration(hours: number)).millisecondsSinceEpoch;
  } else if (_minutesWords.matchesUnit(lowerDate, tokens)) {
    return cal.subtract(Duration(minutes: number)).millisecondsSinceEpoch;
  } else if (_secondsWords.matchesUnit(lowerDate, tokens)) {
    return cal.subtract(Duration(seconds: number)).millisecondsSinceEpoch;
  } else if (_weeksWords.matchesUnit(lowerDate, tokens)) {
    return cal.subtract(Duration(days: number * 7)).millisecondsSinceEpoch;
  } else if (_monthsWords.matchesUnit(lowerDate, tokens)) {
    return cal.subtract(Duration(days: number * 30)).millisecondsSinceEpoch;
  } else if (_yearsWords.matchesUnit(lowerDate, tokens)) {
    return cal.subtract(Duration(days: number * 365)).millisecondsSinceEpoch;
  } else {
    return 0;
  }
}

/// The date [format] reads at the head of [text], refusing a field out of
/// range: a loose parse takes month 25 as two years on.
DateTime _dateIn(DateFormat format, String text) {
  for (var end = text.length; ; end--) {
    try {
      return format.parseStrict(text.substring(0, end));
    } on FormatException catch (e) {
      // Text after the date is allowed, as a time or a word often is.
      if (!e.message.startsWith('Characters remaining')) rethrow;
    }
  }
}

//Parse a chapter date to millisecondsSinceEpoch, '' when it cannot be read
String parseChapterDate(
  String date,
  String dateFormat,
  String dateFormatLocale,
  Function((String, String, bool)) newLocale, {
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  final trimmedDate = date.trim();
  if (trimmedDate.isEmpty) return '';

  // 1. Direct timestamp check (Unix epoch in seconds or milliseconds)
  if (_digitsOnlyRegExp.hasMatch(trimmedDate)) {
    final timestamp = int.tryParse(trimmedDate);
    if (timestamp != null) {
      if (trimmedDate.length == 10) {
        return (timestamp * 1000).toString();
      } else if (trimmedDate.length >= 12 && trimmedDate.length <= 14) {
        return timestamp.toString();
      }
    }
  }

  // 2. Direct ISO-8601 with time check (e.g. 2023-10-15T12:00:00Z)
  if (trimmedDate.contains('T')) {
    final isoDate = DateTime.tryParse(trimmedDate);
    if (isoDate != null) {
      return isoDate.millisecondsSinceEpoch.toString();
    }
  }

  final lowerDate = trimmedDate.toLowerCase();

  // 3. Fast relative dates
  if (_todayWords.startsWith(lowerDate)) {
    return DateTime(
      clock.year,
      clock.month,
      clock.day,
    ).millisecondsSinceEpoch.toString();
  }
  if (_yesterdayWords.startsWith(lowerDate)) {
    return DateTime(
      clock.year,
      clock.month,
      clock.day - 1,
    ).millisecondsSinceEpoch.toString();
  }
  if (_twoDaysAgoWords.startsWith(lowerDate)) {
    return DateTime(
      clock.year,
      clock.month,
      clock.day - 2,
    ).millisecondsSinceEpoch.toString();
  }
  if (_agoSuffixWords.endsWith(lowerDate) ||
      _agoPrefixWords.startsWith(lowerDate)) {
    final rel = _parseRelativeDate(trimmedDate, lowerDate, clock);
    if (rel > 0) return rel.toString();
  }

  // 4. Clean ordinal suffixes (1st, 2nd, 3rd, 4th, etc.)
  final cleanedDate = _ordinalRegExp.hasMatch(trimmedDate)
      ? trimmedDate.replaceAllMapped(_ordinalRegExp, (m) => m.group(1)!)
      : trimmedDate;

  // 5. If dateFormat is specified and non-empty, try it first
  if (dateFormat.isNotEmpty) {
    final formatter = _tryGetDateFormat(dateFormat, dateFormatLocale);
    if (formatter != null) {
      try {
        return _dateIn(
          formatter,
          cleanedDate,
        ).millisecondsSinceEpoch.toString();
      } catch (_) {}
    }
  }

  // 6. Fast fallback format detection
  String? tried(List<String> formats, String locale) {
    for (final format in formats) {
      final formatter = _tryGetDateFormat(format, locale);
      if (formatter == null) continue;
      try {
        final ms = _dateIn(
          formatter,
          cleanedDate,
        ).millisecondsSinceEpoch.toString();
        newLocale((format, locale, false));
        return ms;
      } catch (_) {}
    }
    return null;
  }

  final hasLetters = _hasLettersRegExp.hasMatch(cleanedDate);

  if (!hasLetters) {
    // Pure numeric date with separators (e.g. "12/10/2023", "2023-10-12")
    // Digits and separators are locale-independent. Test on 'en' only.
    if (tried(_numericDateFormats, 'en') case final ms?) return ms;
  } else {
    // Contains letters (month names). Test common extension locales first.
    final seenLocales = <String>{};

    for (final locale in [
      if (dateFormatLocale.isNotEmpty) dateFormatLocale,
      ..._commonLocales,
    ]) {
      if (!seenLocales.add(locale)) continue;
      if (tried(_textualDateFormats, locale) case final ms?) return ms;
    }

    // If common locales failed, test remaining locales as last resort:
    // thousands of tries, so once for each shape of text.
    final shape = cleanedDate.replaceAll(_digitsRegExp, '0');
    if (!_unreadableShapes.contains(shape)) {
      for (final locale in DateFormat.allLocalesWithSymbols()) {
        if (!seenLocales.add(locale)) continue;
        if (tried(_textualDateFormats, locale) case final ms?) return ms;
      }
      _unreadableShapes.add(shape);
    }
  }

  // 7. Fallback to relative date if relative keywords were somewhere inside the string
  final rel = _parseRelativeDate(trimmedDate, lowerDate, clock);
  if (rel > 0) return rel.toString();

  // 8. Fallback to ISO-8601 parsing
  final isoDate = DateTime.tryParse(trimmedDate);
  if (isoDate != null) {
    return isoDate.millisecondsSinceEpoch.toString();
  }

  // 9. All parsing attempts failed
  newLocale((dateFormat, dateFormatLocale, true));
  return '';
}

const List<String> _commonLocales = [
  'en',
  'en_US',
  'es',
  'fr',
  'pt',
  'pt_BR',
  'id',
  'it',
  'ru',
  'de',
  'tr',
  'vi',
  'ar',
  'ja',
  'ko',
  'zh',
  'th',
  'pl',
];

const List<String> _numericDateFormats = [
  'yyyy-MM-dd',
  'dd/MM/yyyy',
  'MM/dd/yyyy',
  'yyyy/MM/dd',
  'dd-MM-yyyy',
  'MM-dd-yyyy',
  'dd.MM.yyyy',
  'MM.dd.yyyy',
  'yyyy.MM.dd',
  'd/M/yyyy',
  'M/d/yyyy',
  'yyyy/M/d',
  'd-M-yyyy',
  'M-d-yyyy',
  'yyyy-M-d',
  'd.M.yyyy',
  'M.d.yyyy',
  'yyyy.M.d',
  'dd/mm/yyyy',
];

const List<String> _textualDateFormats = [
  'dd MMMM yyyy',
  'MMMM dd, yyyy',
  'yyyy MMMM dd',
  'dd MMM yyyy',
  'MMM dd yyyy',
  'yyyy MMM dd',
  'dd MMMM, yyyy',
  'yyyy, MMMM dd',
  'MMMM dd yyyy',
  'MMM dd, yyyy',
  'dd LLLL yyyy',
  'LLLL dd, yyyy',
  'yyyy LLLL dd',
  'LLLL dd yyyy',
  'MMMMM dd, yyyy',
  'MMM d, yyy',
  'MMM d, yyyy',
  'd MMMM yyyy',
  "dd 'de' MMMM 'de' yyyy",
  "d MMMM'،' yyyy",
  "yyyy'年'M'月'd",
  'd MMMM, yyyy',
  "dd 'de' MMMMM 'de' yyyy",
  'dd MMMMM, yyyy',
  'MMMM d, yyyy',
  'MMM dd,yyyy',
];
