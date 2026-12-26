import 'dart:math';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/discovery/bangumi.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/season_chain.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/trackers/seasons.dart';

/// [lineUp] for [manga], asking for the show of the entry [mediaId] on the
/// tracker [syncId]; empty for a tracker that does not list a show season by
/// season.
Future<List<ListedSeason>> lineUpTitle(
  Manga manga, {
  required int syncId,
  required int mediaId,
}) async {
  final mal = syncId == TrackerProviders.myAnimeList.syncId;
  final bangumi = syncId == TrackerProviders.bangumi.syncId;
  if (manga.itemType != ItemType.anime || !linesUp(syncId)) return const [];
  final seasons = TitleSeasons.of(manga);
  // A source that names its seasons has each of them linked by itself.
  if (seasons.all.isNotEmpty) return const [];
  await bangumiStore.load();
  final listed = lineUp(
    bangumi
        ? await _bangumiChainOf(mediaId, manga.name ?? '')
        : await _chainOf(mediaId, mal: mal),
    name: manga.name ?? '',
    here: seasons.here,
    began: bangumiStore.peek(manga)?[1]?.day,
    byHand: {
      for (final season in manga.listedSeasons)
        if (season.byHand)
          ?(bangumi ? season.bangumiId : season.aniListId): season.begins,
    },
  );
  return bangumi ? [for (final season in listed) season.asBangumi()] : listed;
}

/// Whether the tracker [syncId] lists a show's seasons as entries that can be
/// lined up.
bool linesUp(int? syncId) =>
    syncId == TrackerProviders.anilist.syncId ||
    syncId == TrackerProviders.myAnimeList.syncId ||
    syncId == TrackerProviders.bangumi.syncId;

final _han = RegExp(r'\p{Script=Han}', unicode: true);

/// Bangumi's chain, as [lineUp] reads one: named as [title] is written.
Future<List<DiscoveryMedia>> _bangumiChainOf(int id, String title) async {
  final now = DateTime.now();
  final chinese = _han.hasMatch(title);
  final kept = _bangumiChains[(id, chinese)];
  if (kept != null && now.difference(kept.$1) < const Duration(hours: 1)) {
    return kept.$2;
  }
  final chain = [
    for (final entry in await bangumiSeasonChain(id))
      DiscoveryMedia(
        id: entry.id,
        native: chinese && entry.chinese.isNotEmpty
            ? entry.chinese
            : entry.name,
        synonyms: [entry.name, entry.chinese],
        format: switch (entry.platform) {
          '剧场版' => 'MOVIE',
          'OVA' => 'OVA',
          _ => 'TV',
        },
        episodes: entry.episodes > 0 ? entry.episodes : null,
        status: entry.episodes > 0 ? 'FINISHED' : 'RELEASING',
        startYear: entry.day?.year,
        startMonth: entry.day?.month,
        startDay: entry.day?.day,
      ),
  ];
  _bangumiChains[(id, chinese)] = (now, chain);
  return chain;
}

final _bangumiChains = <(int, bool), (DateTime, List<DiscoveryMedia>)>{};

/// The entry of [season], of what [lineUpTitle] just asked.
DiscoveryMedia? askedEntry(ListedSeason season) => season.bangumiId != null
    ? _bangumiChains.values
          .expand((answer) => answer.$2)
          .firstWhereOrNull((media) => media.id == season.bangumiId)
    : _chains.values
          .expand((answer) => answer.$2)
          .firstWhereOrNull(
            (media) =>
                media.id == season.aniListId ||
                season.malId != null && media.idMal == season.malId,
          );

/// Answers of the last hour: a title is asked about as its page and its
/// tracking open.
final _chains = <(int, bool), (DateTime, List<DiscoveryMedia>)>{};

Future<List<DiscoveryMedia>> _chainOf(int id, {required bool mal}) async {
  final now = DateTime.now();
  if (_chains[(id, mal)] case (final asked, final chain)
      when now.difference(asked) < const Duration(hours: 1)) {
    return chain;
  }
  final chain = await fetchSeasonChain(id, mal: mal);
  _chains[(id, mal)] = (now, chain);
  return chain;
}

/// Which episodes of the title [name] each entry of a show has: [chain] in the
/// order it aired, [here] the title's own numbers through all its seasons.
/// [began] is the day the show of just that name did, where one is known, and
/// [byHand] has the first episodes set for some, by id. Empty where one entry
/// has them all, or they do not go together.
List<ListedSeason> lineUp(
  List<DiscoveryMedia> chain, {
  required String name,
  required Set<int> here,
  DateTime? began,
  Map<int, int> byHand = const {},
}) {
  if (here.isEmpty) return const [];
  final counted = _counted(chain);
  final last = here.reduce(max);
  final starts = {
    if (began != null) counted.indexWhere((entry) => _beganOn(entry, began)),
    if (showNamed(name, counted) case final named?) counted.indexOf(named),
    0,
  }.where((start) => start >= 0 && start < counted.length);
  final ways = [
    for (final start in starts) _placed(counted.skip(start), last, byHand),
  ];
  // One that goes on may have more by now than it was said to.
  final way =
      ways.firstWhereOrNull((way) => way.over >= last) ??
      ways.firstWhereOrNull(
        (way) => way.placed.lastOrNull?.$1.status == 'RELEASING',
      );
  if (way == null) return const [];
  final listed = [
    for (final (i, (entry, begins)) in way.placed.indexed)
      if (here.any(
        (n) =>
            n >= begins &&
            (i + 1 == way.placed.length || n < way.placed[i + 1].$2),
      ))
        _listed(entry, begins, counted, name, byHand.containsKey(entry.id)),
  ];
  return listed.length > 1 || listed.any((season) => season.byHand)
      ? listed
      : const [];
}

/// The entries one after the other, each with its first episode, as far as
/// [last], and the last episode they have in all.
({List<(DiscoveryMedia, int)> placed, int over}) _placed(
  Iterable<DiscoveryMedia> entries,
  int last,
  Map<int, int> byHand,
) {
  final placed = <(DiscoveryMedia, int)>[];
  var next = 1;
  for (final entry in entries) {
    next = byHand[entry.id] ?? next;
    if (next > last) break;
    placed.add((entry, next));
    // Of a length nobody knows, it has all the rest.
    next = entry.episodes == null ? last + 1 : next + entry.episodes!;
  }
  return (placed: placed, over: next - 1);
}

/// Databases differ by a few days.
bool _beganOn(DiscoveryMedia entry, DateTime day) =>
    entry.startYear != null &&
    entry.startMonth != null &&
    DateTime.utc(
          entry.startYear!,
          entry.startMonth!,
          entry.startDay ?? 1,
        ).difference(DateTime.utc(day.year, day.month, day.day)).inDays.abs() <=
        10;

/// Sources number along what came weekly: no films or songs, no series put out
/// anew, and specials only after the last season.
List<DiscoveryMedia> _counted(List<DiscoveryMedia> chain) {
  final series = [
    for (final entry in chain)
      if (!const {'MOVIE', 'MUSIC', 'OVA'}.contains(entry.format) &&
          !_names(entry).any(_anew.hasMatch))
        entry,
  ];
  final last = series.lastIndexWhere((entry) => entry.format != 'SPECIAL');
  return [
    for (final (i, entry) in series.indexed)
      if (entry.format != 'SPECIAL' || i > last) entry,
  ];
}

final _anew = RegExp(
  r'重[制製]版|remaster|\bremake\b|\brecap\b|总集篇|總集篇|総集編',
  caseSensitive: false,
);

Iterable<String> _names(DiscoveryMedia entry) => [
  ?entry.native,
  ?entry.romaji,
  ?entry.english,
  ...entry.synonyms,
];

final _cjk = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);

ListedSeason _listed(
  DiscoveryMedia entry,
  int begins,
  List<DiscoveryMedia> counted,
  String title,
  bool byHand,
) {
  // As the title itself is written, and all of them in one way.
  final own = _cjk.hasMatch(title) && counted.every((e) => e.native != null)
      ? (DiscoveryMedia e) => e.native!
      : counted.every((e) => e.english != null)
      ? (DiscoveryMedia e) => e.english!
      : (DiscoveryMedia e) => e.romaji ?? e.title;
  final (name, season) = _besides(own(counted.first), own(entry));
  int? numberIn(DiscoveryMedia entry) => [
    for (final way in <String? Function(DiscoveryMedia)>[
      (e) => e.native,
      (e) => e.english,
      (e) => e.romaji,
    ])
      if ((way(counted.first), way(entry)) case (final show?, final whole?))
        ?_besides(show, whole).$2,
  ].firstOrNull;
  return ListedSeason(
    aniListId: entry.id,
    malId: entry.idMal,
    name: name,
    season:
        season ??
        numberIn(entry) ??
        // The first is one where the next is a second.
        (identical(entry, counted.first) &&
                counted.length > 1 &&
                numberIn(counted[1]) == 2
            ? 1
            : null),
    begins: begins,
    episodes: entry.episodes,
    byHand: byHand,
  );
}

/// What [whole] adds to the name of the [show], and the number that is all of
/// it: "第四季" and 4.
(String, int?) _besides(String show, String whole) {
  if (!whole.toLowerCase().startsWith(show.toLowerCase())) return (whole, null);
  final rest = whole.substring(show.length).replaceFirst(_joint, '').trim();
  if (rest.isEmpty) return (whole, null);
  final key = showKey(rest);
  return (
    rest,
    key.name.isEmpty && key.part == 1
        ? key.season
        : key.part == 1
        ? int.tryParse(rest)
        : null,
  );
}

final _joint = RegExp(r'^(?:[^\p{L}\p{N}]|之)+', unicode: true);
