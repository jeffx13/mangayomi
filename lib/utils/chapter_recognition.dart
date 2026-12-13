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
  // 第2卷, 第3巻, 2권: a volume, numbered like a season. Its number used to be
  // taken as the chapter's, so every chapter of a volume got the same one.
  static final _cjkVolume = RegExp(r"第\s*([0-9]+)\s*[卷巻部]|([0-9]+)\s*권");
  // 第5章, 第5话, 第5話, 第5回, 第5节, 5화, 5장: the chapter itself.
  static final _cjkChapter = RegExp(
    r"第\s*([0-9]+(?:\.[0-9]+)?)\s*[章话話回节節集]|([0-9]+(?:\.[0-9]+)?)\s*[화장]",
  );
  // Vol. 2: part of a chapter's identity, but not of its position in the
  // list, where the newest chapters often have no volume yet.
  static final _volume = RegExp(r"\bvol(?:ume)?\.?\s*([0-9]+)");
  // lookbehind for "ch." then zero or more spaces.
  static final _chNotation = RegExp(
    r"(?<=ch\.) *([0-9]+)(\.[0-9]+)?(\.?[a-z]+)?",
  );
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

  /// The key that answers "are these two the same chapter".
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

  /// Raw (season, episode) pair, unbucketed — season is 0 if none matched.
  /// Episode keeps its fractional part (e.g. 12.5) so callers needing exact
  /// chapter identity (dedup, stable sort of split chapters) don't collide
  /// at the same truncated integer. Episode is null when the name has no
  /// detectable number at all (e.g. "Special", "Prologue") — distinct from
  /// a genuine chapter 0, so callers can avoid treating every such chapter
  /// as a duplicate of every other one.
  (int, double?) rawSeasonAndNumber(String mangaTitle, String chapterName) {
    final name = chapterName
        .toLowerCase()
        .replaceAll(mangaTitle.toLowerCase(), '')
        .trim()
        .replaceAll(',', '.')
        .replaceAll('-', '.')
        .replaceAll(_unwantedWhiteSpace, '');

    final volume = _cjkVolume.firstMatch(name);
    final volumeNumber = int.tryParse(
      volume?.group(1) ?? volume?.group(2) ?? '',
    );
    final season =
        int.tryParse(_seasonKeyword.firstMatch(name)?.group(1) ?? '') ??
        volumeNumber ??
        0;

    final epMatch = _episodeKeyword.firstMatch(name);
    if (epMatch != null) {
      return (season, double.parse(epMatch.group(1)!));
    }
    // A CJK chapter marker names the chapter when no other number comes
    // first: "Chapter 125 – 第5章" is chapter 125, the 5th of its volume.
    final unvolumed = name.replaceAll(_cjkVolume, '');
    final cjk = _cjkChapter.firstMatch(unvolumed);
    if (cjk != null && _bareNumber.firstMatch(unvolumed)!.start >= cjk.start) {
      return (season, double.parse(cjk.group(1) ?? cjk.group(2)!));
    }

    final stripped = unvolumed.replaceAll(_unwanted, '');
    final ep = _extractNumber(stripped);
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

  // Combines season + episode into a sortable number.
  double _withSeason(int season, double ep) =>
      season > 0 ? season * 100000 + ep : ep;

  double? _extractNumber(String name) {
    final chMatch = _chNotation.firstMatch(name);
    if (chMatch != null) return _fromMatch(chMatch);

    final numMatch = _bareNumber.firstMatch(name);
    if (numMatch != null) return _fromMatch(numMatch);

    return null;
  }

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
