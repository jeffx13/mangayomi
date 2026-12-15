import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/log/logger.dart';

class ChapterRecognition {
  /// A number this large in a name is an air date or an id (a variety show's
  /// `20261029期`), never a chapter number.
  static const largestChapterNumber = 100000;

  static final _unwanted = RegExp(
    r"\b(?:v|ver|vol|version|volume|season|staffel|saison|temporada|s|t)[^a-z]?[0-9]+",
  );
  static final _unwantedWhiteSpace = RegExp(r"\s(?=extra|special|omake)");
  static final _seasonKeyword = RegExp(
    r"\b(?:staffel|season|saison|temporada|s|t)\s*([0-9]+)",
  );
  static final _episodeKeyword = RegExp(
    r"\b(?:folge|episode|episodio|ep\.?)\s*([0-9]+(?:\.[0-9]+)?)",
  );
  static final _chapterKeyword = RegExp(
    r"(?<![a-z])(?:ch(?:ap(?:ter|itre)?)?|cap(?:[ií]tulo|itolo)?|kapitel)"
    r"(?![a-z])\.?\s*"
    r"([0-9]+)(\.[0-9]+)?(\.?[a-z]+)?",
  );
  // 12, 12.5, and 一百二十三 as Chinese web novels number their chapters.
  static const _numeral = r"([0-9]+(?:\.[0-9]+)?|[〇零一二三四五六七八九十百千万萬两兩]+)";
  // 第2卷, 第3巻, 第二季, 2권, 2부: a volume, numbered like a season. Its number
  // used to be taken as the chapter's, so every chapter of a volume got the
  // same one.
  static final _cjkVolume = RegExp(
    "第\\s*$_numeral\\s*(?:[卷巻]|部(?!分)|季(?!度))|^[卷巻]\\s*$_numeral|"
    "$_numeral\\s*(?:권|부(?![가-힣]))|시즌\\s*$_numeral",
  );
  // 第5章, 第五话, 第5話, 第5回, 第5节, 五章, 5화, 5장: the chapter itself.
  static final _cjkChapter = RegExp(
    "第\\s*$_numeral\\s*(?:[章话話节節]|回(?!合)|集(?![团團]))|"
    "^$_numeral\\s*章|$_numeral\\s*[화장]",
  );
  static final _fullWidth = RegExp("[０-９．]");
  // Vol. 2: part of a chapter's identity, but not of its position in the
  // list, where the newest chapters often have no volume yet.
  static final _volume = RegExp(r"\bvol(?:ume)?\.?\s*([0-9]+)");
  static final _bareNumber = RegExp(r"([0-9]+)(\.[0-9]+)?(\.?[a-z]+)?");

  // Dedup so a repeatedly-rebuilt chapter list doesn't spam the log file
  // with the same unrecognized name on every rebuild.
  static final Set<String> _loggedUnrecognized = {};

  /// Sort key for a single chapter with no list context. Always buckets by
  /// season when present: key = season * 100000 + episode.
  int parseChapterNumber(String mangaTitle, String chapterName) {
    final (season, ep) = rawSeasonAndNumber(mangaTitle, chapterName);
    return _withSeason(season, ep ?? 0).toInt();
  }

  /// Episode number within a season, for tracker updates (MAL/AniList/Kitsu)
  /// and AniSkip results. The tracker entry is already season-specific,
  /// so season is never applied.
  int parseEpisodeNumber(String mangaTitle, String chapterName) {
    final (_, ep) = rawSeasonAndNumber(mangaTitle, chapterName);
    return (ep ?? 0).toInt();
  }

  /// [rawSeasonAndNumber] for a stored chapter: the source's number, when it
  /// gave one, takes precedence over the one in its name.
  (int, double?) seasonAndNumberOf(String mangaTitle, Chapter chapter) =>
      chapter.number != null
      ? (0, chapter.number)
      : rawSeasonAndNumber(mangaTitle, chapter.name ?? '');

  /// [parseEpisodeNumber] for a stored chapter, the source's number first.
  int episodeNumberOf(String mangaTitle, Chapter chapter) =>
      (seasonAndNumberOf(mangaTitle, chapter).$2 ?? 0).toInt();

  /// The key two copies of a chapter share, such as two groups' releases.
  /// It is not enough to call two rows one chapter: a novel's "Side Story 1"
  /// has Chapter 1's key. [sameChapterKey] tells those apart.
  ///
  /// Season is part of the answer. Without it, episode 1 of season 2 is the
  /// same chapter as episode 1 of season 1, and whichever arrives second is
  /// dropped before it reaches the library. A show with two seasons then
  /// displays one of them.
  ///
  /// Null when the name carries no number at all, because "Special" and
  /// "Prologue" are not all the same chapter either. Callers skip the
  /// composite check in that case rather than folding them together. Also
  /// null for a date, which a variety show's main episode and that day's
  /// extras share. Callers pass no key at all for a chapter that has a
  /// [Chapter.number]: that number is its position in the list, which
  /// changes when rows are added.
  ///
  /// [scanlator] is omitted by callers deciding whether read state carries
  /// over, since the same episode from a different group is still that
  /// episode.
  String? chapterIdentityKey(
    String mangaTitle,
    String chapterName, [
    String? scanlator,
  ]) {
    final (season, ep) = rawSeasonAndNumber(mangaTitle, chapterName);
    if (ep == null || ep <= 0 || ep >= largestChapterNumber) return null;
    // Compare as numbers: Vol.01 is Vol.1.
    final volume = int.tryParse(
      _volume
              .firstMatch(
                chapterName.toLowerCase().replaceAll(
                  mangaTitle.toLowerCase(),
                  '',
                ),
              )
              ?.group(1) ??
          '',
    );
    return '$season::$ep::${scanlator ?? ''}${volume == null ? '' : '::v$volume'}';
  }

  /// [chapterIdentityKey] with the name in it, for rows of one source: what
  /// it lists under different names, even with one number, is not one chapter.
  String? sameChapterKey(
    String mangaTitle,
    String chapterName, [
    String? scanlator,
  ]) {
    final key = chapterIdentityKey(mangaTitle, chapterName, scanlator);
    return key == null ? null : '$key::${plainName(chapterName)}';
  }

  static final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// [name] without its case, spaces and punctuation.
  static String plainName(String name) =>
      name.toLowerCase().replaceAll(_notWord, '');

  /// Raw (season, episode) pair, unbucketed — season is 0 if none matched.
  /// Episode keeps its fractional part (e.g. 12.5) so callers needing exact
  /// chapter identity (dedup, stable sort of split chapters) don't collide
  /// at the same truncated integer. Episode is null when the name has no
  /// detectable number at all (e.g. "Special", "Prologue") — distinct from
  /// a genuine chapter 0, so callers can avoid treating every such chapter
  /// as a duplicate of every other one.
  (int, double?) rawSeasonAndNumber(String mangaTitle, String chapterName) {
    final name = chapterName
        .replaceAllMapped(
          _fullWidth,
          (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0xFEE0),
        )
        .toLowerCase()
        .replaceAll(mangaTitle.toLowerCase(), '')
        .trim()
        .replaceAll(',', '.')
        .replaceAll('-', '.')
        .replaceAll(_unwantedWhiteSpace, '');

    final volumeNumber = _marked(_cjkVolume.firstMatch(name))?.toInt();
    final season =
        int.tryParse(_seasonKeyword.firstMatch(name)?.group(1) ?? '') ??
        volumeNumber ??
        0;

    // "Chapter 499: Episode 95" is chapter 499: the first word that takes a
    // number names the chapter, what follows is its title.
    final epMatch = _episodeKeyword.firstMatch(name);
    final chapterMatch = _chapterKeyword.firstMatch(name);
    if (epMatch != null &&
        (chapterMatch == null || epMatch.start < chapterMatch.start)) {
      return (season, double.parse(epMatch.group(1)!));
    }
    if (chapterMatch != null) return (season, _fromMatch(chapterMatch));
    // A CJK chapter marker names the chapter when no other number comes
    // first: "125 – 第5章" is chapter 125, the 5th of its volume.
    final unvolumed = name.replaceAll(_cjkVolume, '').trim();
    final cjk = _cjkChapter.firstMatch(unvolumed);
    final bare = _bareNumber.firstMatch(unvolumed);
    if (cjk != null && (bare == null || bare.start >= cjk.start)) {
      return (season, _marked(cjk)!);
    }

    final ep = switch (_bareNumber.firstMatch(
      unvolumed.replaceAll(_unwanted, ''),
    )) {
      null => null,
      final match => _fromMatch(match),
    };
    // A name that is only a volume (第2巻) is numbered by it, as before.
    if (ep == null && volumeNumber != null) {
      return (0, volumeNumber.toDouble());
    }
    if (ep == null && _loggedUnrecognized.add('$mangaTitle|$chapterName')) {
      AppLogger.log(
        'ChapterRecognition: no number detected in "$chapterName" (manga: "$mangaTitle")',
        logLevel: LogLevel.warning,
      );
    }
    return (season, ep);
  }

  /// The number [match] found beside a CJK marker.
  double? _marked(RegExpMatch? match) {
    if (match == null) return null;
    final numeral = [for (var i = 1; i <= match.groupCount; i++) match.group(i)]
        .nonNulls
        .first;
    return double.tryParse(numeral) ?? chineseNumber(numeral).toDouble();
  }

  static const _chineseDigits = '〇一二三四五六七八九';
  static const _chineseUnits = {'十': 10, '百': 100, '千': 1000};

  /// 一百二十三 as 123; without a unit its digits are read one by one, as some
  /// novels write them (一二三 is 123 too).
  static int chineseNumber(String numeral) {
    var number = 0, section = 0, digit = 0;
    final plain = !numeral.contains(RegExp('[十百千万萬]'));
    for (final c in numeral.split('')) {
      if (_chineseUnits[c] case final unit?) {
        section += (digit == 0 ? 1 : digit) * unit;
        digit = 0;
      } else if (c == '万' || c == '萬') {
        number = (section + digit) * 10000;
        section = digit = 0;
      } else {
        final value = switch (c) {
          '零' => 0,
          '两' || '兩' => 2,
          _ => _chineseDigits.indexOf(c),
        };
        digit = plain ? digit * 10 + value : value;
      }
    }
    return number + section + digit;
  }

  // Combines season + episode into a sortable number.
  double _withSeason(int season, double ep) =>
      season > 0 ? season * 100000 + ep : ep;

  double _fromMatch(Match match) {
    final base = double.parse(match.group(1)!);
    return base + _decimalAddition(match.group(2), match.group(3));
  }

  double _decimalAddition(String? decimal, String? alpha) {
    if (decimal != null && decimal.isNotEmpty) return double.parse(decimal);
    if (alpha != null && alpha.isNotEmpty) {
      if (alpha.contains("extra")) {
        return 0.99;
      }
      if (alpha.contains("omake")) {
        return 0.98;
      }
      if (alpha.contains("special")) {
        return 0.97;
      }
      final trimmedAlpha = alpha.replaceFirst('.', '');
      if (trimmedAlpha.length == 1) {
        return _parseAlphaPostFix(trimmedAlpha[0]);
      }
    }

    return 0.0;
  }

  double _parseAlphaPostFix(String alpha) {
    final number = alpha.codeUnitAt(0) - ('a'.codeUnitAt(0) - 1);
    if (number >= 10) return 0.0;
    return number / 10.0;
  }
}
