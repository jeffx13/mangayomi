import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/bangumi.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/title_match.dart';

final _han = RegExp(r'\p{Script=Han}', unicode: true);
final _latin = RegExp(r'^[\x20-\x7e‐-”]{5,}$');

/// The anime that [title] names, or null where none goes by exactly that.
/// Bangumi knows Chinese names, and the Japanese one AniList goes by.
Future<DiscoveryMedia?> findShow(String title) async {
  final name = withoutDub(title);
  final found = await searchAnime([name]);
  return showNamed(name, found.single) ??
      (_han.hasMatch(name) ? await _of(name, await _bangumiFor(name)) : null);
}

/// [findShow] of several in one go, without those that only Bangumi can tell
/// where it does not answer.
Future<Map<String, DiscoveryMedia?>> findShows(List<String> titles) async {
  final names = titles.map(withoutDub).toList();
  final found = await searchAnime(names);
  final shows = <String, DiscoveryMedia?>{};
  var silent = false;
  for (final (i, name) in names.indexed) {
    final show = showNamed(name, found[i]);
    if (show != null || !_han.hasMatch(name)) {
      shows[titles[i]] = show;
    } else if (!silent) {
      final List<BangumiSubject> there;
      try {
        there = await _bangumiFor(name);
      } on Exception {
        silent = true;
        continue;
      }
      shows[titles[i]] = await _of(name, there);
    }
  }
  return shows;
}

/// The one of [subjects] called [name], as AniList has it.
Future<DiscoveryMedia?> _of(String name, List<BangumiSubject> subjects) async {
  final known = _knownAs(name, subjects);
  if (known == null) return null;
  final names = _aniListNames(known, 2);
  for (final (i, hits) in (await searchAnime(names)).indexed) {
    if (showNamed(names[i], hits) case final show?) return show;
  }
  return null;
}

/// The anime a viewer may mean by [query]: those called just that, or what
/// Bangumi has for it, then everything else that was found.
Future<List<DiscoveryMedia>> searchShows(String query) async {
  final names = [
    query,
    if (_han.hasMatch(query))
      for (final show in (await _bangumiFor(query)).take(3))
        ..._aniListNames(show, 1),
  ];
  final found = await searchAnime(names);
  return {
    for (final show in [
      for (final (i, hits) in found.indexed) ?showNamed(names[i], hits),
      ...found.expand((hits) => hits),
    ])
      if (show.idMal != null) show.id: show,
  }.values.toList();
}

/// What Bangumi calls [name] in Chinese, where it goes by exactly that; [book]
/// for manga and novels.
Future<String?> chineseName(String name, {bool book = false}) async {
  final key = showKey(name);
  for (final show in await _bangumiFor(name, book: book)) {
    if ([show.name, ...show.others].any((n) => showKey(n) == key)) {
      return show.chinese;
    }
  }
  return null;
}

/// What AniList may have [show] under: its own name, and up to [others] in
/// Latin letters, which its search finds better.
List<String> _aniListNames(BangumiSubject show, int others) => [
  show.name,
  ...show.others.where(_latin.hasMatch).take(others),
];

/// The one of [hits] called [title]. A synonym is not enough across seasons: a
/// second season often carries the first one's name too.
DiscoveryMedia? showNamed(String title, List<DiscoveryMedia> hits) {
  final key = showKey(title);
  List<ShowKey> own(DiscoveryMedia m) => [
    for (final name in [?m.romaji, ?m.english, ?m.native]) showKey(name),
  ];
  for (final m in hits) {
    if (own(m).contains(key)) return m;
  }
  for (final m in hits) {
    if (m.synonyms.any((name) => showKey(name) == key) &&
        own(m).every(
          (k) =>
              (k.season == 1 || k.season == key.season) &&
              (k.part == 1 || k.part == key.part),
        )) {
      return m;
    }
  }
  return null;
}

/// The one of [shows] called [title], or the only one whose name goes on
/// after it: "我独自升级 第二季" is "我独自升级 第二季 -起于暗影-".
BangumiSubject? _knownAs(String title, List<BangumiSubject> shows) {
  final key = showKey(title);
  Iterable<ShowKey> names(BangumiSubject show) =>
      [show.name, ...show.others].map(showKey);
  for (final show in shows) {
    if (names(show).contains(key)) return show;
  }
  if (key.season == 1) return null;
  final longer = [
    for (final show in shows)
      if (names(show).any(
        (k) =>
            k.season == key.season &&
            k.part == key.part &&
            k.name.startsWith(key.name),
      ))
        show,
  ];
  return longer.length == 1 ? longer.single : null;
}

/// Bangumi's shows for [title], asked for as it writes seasons: "第3季" as
/// "第三季", and the first one without.
Future<List<BangumiSubject>> _bangumiFor(String title, {bool book = false}) {
  final keyword = title.replaceAllMapped(
    RegExp(r'\s*第\s*([0-9]+|[一二三四五六七八九十]+)\s*季'),
    (m) {
      final season = ordinalIn(m);
      final digits = season <= 10 ? '零一二三四五六七八九十'[season] : '$season';
      return season == 1 ? '' : ' 第$digits季';
    },
  );
  return searchBangumi(
    keyword.trim(),
    kinds: [book ? bangumiBook : bangumiAnime],
    limit: 8,
  );
}
