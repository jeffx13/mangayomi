import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// An episode as AniZip has it.
class WebEpisode {
  const WebEpisode({
    required this.number,
    this.inSeason,
    this.absolute,
    this.titles = const {},
    this.image,
    this.airedAt,
  });

  /// Within the show it was asked about.
  final int number;

  /// Within a season that the show is a part of, and counted from the very
  /// first episode: sources number by these too.
  final int? inSeason;
  final int? absolute;

  /// By language.
  final Map<String, String> titles;
  final String? image;

  /// In milliseconds since the epoch.
  final int? airedAt;

  factory WebEpisode.fromJson(Map json) => WebEpisode(
    number: json['number'] as int,
    inSeason: json['inSeason'] as int?,
    absolute: json['absolute'] as int?,
    titles: (json['titles'] as Map? ?? const {}).cast<String, String>(),
    image: json['image'] as String?,
    airedAt: json['airedAt'] as int?,
  );

  Map<String, dynamic> toJson() => {
    'number': number,
    'inSeason': ?inSeason,
    'absolute': ?absolute,
    if (titles.isNotEmpty) 'titles': titles,
    'image': ?image,
    'airedAt': ?airedAt,
  };

  /// The title in the language of [locale] ("de", "zh_TW"), else in English;
  /// null where there is none that says more than the number.
  String? titleFor(String locale) {
    final language = locale.split(RegExp('[_-]')).first;
    final wanted = language != 'zh'
        ? [language]
        : locale.contains(RegExp('TW|HK|Hant'))
        ? ['zh-Hant', 'zh-Hans']
        : ['zh-Hans', 'zh-Hant'];
    for (final key in [...wanted, 'en', 'x-jat']) {
      final title = titles[key]?.trim() ?? '';
      if (title.isNotEmpty &&
          !isBareEpisodeName('', title) &&
          !_placeholder.hasMatch(title)) {
        return title;
      }
    }
    return null;
  }
}

/// What the web says of a title's show, kept on the device.
class ShowInfo {
  const ShowInfo({
    required this.name,
    required this.fetchedAt,
    this.malId,
    this.aniListId,
    this.showTitle,
    this.names = const [],
    this.episodes = const [],
  });

  /// The title it was asked for.
  final String name;
  final int? malId;
  final int? aniListId;

  /// What the show is called where it was found.
  final String? showTitle;

  /// Its other names, in any language.
  final List<String> names;
  final List<WebEpisode> episodes;
  final int fetchedAt;

  factory ShowInfo.fromJson(Map json) => ShowInfo(
    name: json['name'] as String,
    fetchedAt: json['fetchedAt'] as int,
    malId: json['malId'] as int?,
    aniListId: json['aniListId'] as int?,
    showTitle: json['showTitle'] as String?,
    names: (json['names'] as List? ?? const []).cast<String>(),
    episodes: [
      for (final e in json['episodes'] as List? ?? const [])
        WebEpisode.fromJson(e as Map),
    ],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'fetchedAt': fetchedAt,
    'malId': ?malId,
    'aniListId': ?aniListId,
    'showTitle': ?showTitle,
    if (names.isNotEmpty) 'names': names,
    'episodes': [for (final e in episodes) e.toJson()],
  };
}

/// What the web has for one of a title's episodes, and the [number] its source
/// counts it by.
typedef EpisodeDetail = ({WebEpisode web, int number});

/// A title's episodes found among a show's: by chapter id, and how far the
/// source's numbers are ahead of the show's own.
typedef EpisodeMatch = ({Map<int, EpisodeDetail> byChapter, int offset});

final _placeholder = RegExp(
  r'^(?:tba|tbd|complete movie)$',
  caseSensitive: false,
);
final _cjkNumber = RegExp(r'第\s*[〇零一二三四五六七八九十百千两兩0-9０-９]+\s*[章话話節节回集卷巻部季期]?');
final _notLetters = RegExp(r'[^\p{L}\p{M}]+', unicode: true);

// What goes with an episode's number and names nothing.
const _emptyWords = {
  'episode', 'ep', 'eps', 'e', 'season', 's', 'part', 'v', 'p', 'k', 'hd', //
  'fhd', 'sd', 'sub', 'subbed', 'dub', 'dubbed', 'raw', 'english', 'eng', //
  'end', 'final', 'fin', 'censored', 'uncensored', 'episodio', 'episódio', //
  'épisode', 'folge', 'tập', 'серия', '第', '集', '话', '話', '回', '节', //
  '節', '季', '期', '部', '화', '완', '完', '完结', '完結', '大结局', '中字',
  'movie', 'film', 'full', '正片', '全片', '完整版', //
};

/// Whether [name] says no more than which episode of [title] it is.
bool isBareEpisodeName(String title, String name) {
  var rest = name.toLowerCase();
  if (title.isNotEmpty) rest = rest.replaceAll(title.toLowerCase(), ' ');
  return rest
      .replaceAll(_cjkNumber, ' ')
      .split(_notLetters)
      .every((word) => word.isEmpty || _emptyWords.contains(word));
}

/// "12. The title" for an episode whose source only numbers it, else null.
String? webEpisodeName(
  String title,
  Chapter chapter,
  EpisodeDetail? detail,
  String locale,
) {
  if (detail == null || !isBareEpisodeName(title, chapter.name ?? '')) {
    return null;
  }
  final name = detail.web.titleFor(locale);
  return name == null ? null : '${detail.number}. $name';
}

/// [said], Bangumi's name for an episode its source only numbers, where
/// [detail] has none.
String? bangumiEpisodeName(
  String title,
  Chapter chapter,
  EpisodeDetail? detail,
  String? said,
  String locale,
) =>
    said == null ||
        detail?.web.titleFor(locale) != null ||
        isBareEpisodeName('', said) ||
        !isBareEpisodeName(title, chapter.name ?? '')
    ? null
    : said;

/// The season a source says [chapter] is of (0 where it says none) and its
/// number; null for a special, a half or one without a number.
({int season, int number})? countedEpisode(String title, Chapter chapter) {
  if ((chapter.isExtra ?? false) ||
      ChapterRecognition.namesSpecial(
        title,
        (chapter.name ?? '').toLowerCase(),
      )) {
    return null;
  }
  final (season, number) = ChapterRecognition().seasonAndNumberOf(
    title,
    chapter,
  );
  return number != null && number >= 0 && number == number.roundToDouble()
      ? (season: season, number: number.toInt())
      : null;
}

/// By chapter id, the number each episode goes by; none where numbers start
/// over with each season and so tell no episode apart.
Map<int, int> episodeNumbers(String title, Iterable<Chapter> chapters) {
  final numbers = <int, int>{};
  final seasons = <int>{};
  for (final chapter in chapters) {
    // A trailer carries the number of the episode it shows off.
    if (chapter.isTrailer ?? false) continue;
    if (countedEpisode(title, chapter) case (:final season, :final number)) {
      seasons.add(season);
      numbers[chapter.id!] = number;
    }
  }
  return seasons.length == 1 ? numbers : const {};
}

/// Null where the numbers leave doubt: several seasons, or two ways to count.
/// Specials and halves are never matched.
EpisodeMatch? matchEpisodes(
  String title,
  Iterable<Chapter> chapters,
  ShowInfo info, {
  required DateTime now,
}) {
  if (info.episodes.isEmpty) return null;
  final rows = <(Chapter, int)>[];
  final seasons = <int>{};
  final releases = <String>{};
  final twice = <int>{};
  for (final chapter in chapters) {
    final episode = countedEpisode(title, chapter);
    if (episode == null) continue;
    final (:season, number: n) = episode;
    final name = (chapter.name ?? '').toLowerCase();
    if (season > 0) seasons.add(season);
    final release = '$n|${chapter.scanlator}|${ChapterOrder.editionsOf(name)}';
    if (!releases.add(release)) twice.add(n);
    rows.add((chapter, n));
  }
  if (seasons.length > 1 || twice.length > 1) return null;
  if (seasons.isNotEmpty &&
      [
        title,
        ?info.showTitle,
      ].every((name) => showKey(name).season != seasons.first)) {
    return null;
  }

  final numbers = {for (final (_, n) in rows) n};
  // A prologue counted as 0 only where the rest still count the whole show.
  if (numbers.remove(0) &&
      !(numbers.length == info.episodes.length &&
          numbers.contains(info.episodes.length))) {
    return null;
  }

  Map<int, WebEpisode>? countedBy(int? Function(WebEpisode) numberOf) {
    final map = <int, WebEpisode>{};
    for (final episode in info.episodes) {
      final n = numberOf(episode);
      if (n == null) continue;
      if (map.containsKey(n)) return null;
      map[n] = episode;
    }
    return map.isEmpty ? null : map;
  }

  final latest = now.add(const Duration(days: 2)).millisecondsSinceEpoch;
  bool fits(Map<int, WebEpisode> map) {
    final matched = numbers.where(map.containsKey).toList();
    if (numbers.isNotEmpty && matched.isEmpty) return false;
    final beyond = numbers.length - matched.length;
    final last = map.keys.reduce((a, b) => a > b ? a : b);
    // One past the end is a bonus some sources number along.
    if (beyond > 1 || beyond == 1 && !numbers.contains(last + 1)) {
      return false;
    }
    return matched.where((n) => (map[n]!.airedAt ?? 0) > latest).length <= 1;
  }

  final fitting = [
    for (final map in [
      countedBy((e) => e.number),
      countedBy((e) => e.inSeason),
      countedBy((e) => e.absolute),
    ])
      if (map != null && fits(map)) map,
  ];
  if (fitting.isEmpty) return null;
  final sorted = numbers.toList()..sort();
  String said(Map<int, WebEpisode> map) =>
      [for (final n in sorted) map[n]?.number].join(',');
  if (fitting.map(said).toSet().length > 1) return null;

  final map = fitting.first;
  final known = sorted.where(map.containsKey).firstOrNull;
  return (
    byChapter: {
      for (final (chapter, n) in rows)
        if (map[n] case final web? when !twice.contains(n))
          chapter.id!: (web: web, number: n),
    },
    offset: known == null ? 0 : known - map[known]!.number,
  );
}
