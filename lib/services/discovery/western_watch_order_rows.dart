import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/trakt_models.dart';
import 'package:mangayomi/services/discovery/western_watch_order_plan.dart';

/// At most [max] of [rows], around the one in the middle of what is shown:
/// every title first, then the seasons and episodes of those nearest it.
List<WesternWatchOrderItem> rootCenteredRows(
  List<WesternWatchOrderItem> rows,
  int max,
) {
  final groups = <List<WesternWatchOrderItem>>[];
  for (final row in rows) {
    if (row.depth == 0) {
      groups.add([row]);
    } else if (groups.isNotEmpty) {
      groups.last.add(row);
    }
  }
  final currentGroup = groups.indexWhere(
    (group) => group.first.role == WesternWatchOrderItemRole.current,
  );
  if (currentGroup == -1 || groups.isEmpty) return const [];

  final groupCount = groups.length < max ? groups.length : max;
  var start = currentGroup - (groupCount ~/ 2);
  if (start < 0) start = 0;
  if (start + groupCount > groups.length) {
    start = groups.length - groupCount;
  }
  final selected = groups.sublist(start, start + groupCount);
  final retained = <int, List<WesternWatchOrderItem>>{
    for (var index = 0; index < selected.length; index++)
      index: [selected[index].first],
  };
  var remaining = max - selected.length;
  final localCurrent = currentGroup - start;
  final allocationOrder = List.generate(selected.length, (index) => index)
    ..sort((a, b) {
      final byDistance = (a - localCurrent).abs().compareTo(
        (b - localCurrent).abs(),
      );
      return byDistance == 0 ? a.compareTo(b) : byDistance;
    });
  for (final index in allocationOrder) {
    if (remaining <= 0) break;
    final children = selected[index].skip(1).take(remaining);
    retained[index]!.addAll(children);
    remaining -= retained[index]!.length - 1;
  }
  return List.unmodifiable([
    for (var index = 0; index < selected.length; index++) ...retained[index]!,
  ]);
}

List<WesternWatchOrderItem> seasonRows(
  List<TraktSeason> seasons, {
  required ItemType itemType,
  required String anchorKey,
  int? sourceRank,
}) {
  final ordered = seasons.where((season) => season.number != 0).toList()
    ..sort((a, b) => a.number.compareTo(b.number));
  return List.unmodifiable([
    for (final season in ordered)
      WesternWatchOrderItem(
        key: '$anchorKey:season:${season.number}',
        title: season.title ?? '',
        kind: WesternWatchOrderItemKind.season,
        depth: 1,
        role: WesternWatchOrderItemRole.neutral,
        searchTarget: SearchTarget(
          query: season.show.title,
          itemType: itemType,
        ),
        ids: season.ids,
        image: season.show.posterUrl,
        sourceRank: sourceRank,
        year: season.firstAired?.year,
        seasonNumber: season.number,
        episodeCount: season.episodeCount,
      ),
  ]);
}

WesternWatchOrderItem titleRow(
  TraktRootMedia media,
  ItemType itemType, {
  int? sourceRank,
  String? keySuffix,
}) {
  return WesternWatchOrderItem(
    key: keySuffix == null ? media.stableKey : '${media.stableKey}:$keySuffix',
    title: media.title,
    kind: media.type == TraktMediaType.movie
        ? WesternWatchOrderItemKind.movie
        : WesternWatchOrderItemKind.show,
    depth: 0,
    role: WesternWatchOrderItemRole.neutral,
    searchTarget: SearchTarget(query: media.title, itemType: itemType),
    ids: media.ids,
    image: media.posterUrl,
    sourceRank: sourceRank,
    year: media.year,
  );
}

WesternWatchOrderItem explicitSeasonRow(
  TraktListItem item, {
  required TraktRootMedia parent,
  required ItemType itemType,
}) {
  final number = item.seasonNumber!;
  return WesternWatchOrderItem(
    key: '${parent.stableKey}:season:$number:${item.ids.trakt ?? item.rank}',
    title: item.title,
    kind: WesternWatchOrderItemKind.season,
    depth: 1,
    role: WesternWatchOrderItemRole.neutral,
    searchTarget: SearchTarget(query: parent.title, itemType: itemType),
    ids: item.ids,
    image: parent.posterUrl,
    sourceRank: item.rank,
    year: item.year,
    seasonNumber: number,
  );
}

WesternWatchOrderItem syntheticSeasonRow(
  TraktRootMedia parent,
  int seasonNumber, {
  required ItemType itemType,
  required int sourceRank,
  String? keySuffix,
}) {
  return WesternWatchOrderItem(
    key:
        '${parent.stableKey}:season:$seasonNumber:group${keySuffix == null ? '' : ':$keySuffix'}',
    title: '',
    kind: WesternWatchOrderItemKind.season,
    depth: 1,
    role: WesternWatchOrderItemRole.neutral,
    searchTarget: SearchTarget(query: parent.title, itemType: itemType),
    ids: const TraktIds(),
    image: parent.posterUrl,
    sourceRank: sourceRank,
    seasonNumber: seasonNumber,
  );
}

WesternWatchOrderItem episodeRow(
  TraktListItem item, {
  required TraktRootMedia parent,
  required ItemType itemType,
}) {
  return WesternWatchOrderItem(
    key:
        '${parent.stableKey}:season:${item.seasonNumber}:episode:${item.episodeNumber}:${item.ids.trakt ?? item.rank}',
    title: item.title,
    kind: WesternWatchOrderItemKind.episode,
    depth: 2,
    role: WesternWatchOrderItemRole.neutral,
    searchTarget: SearchTarget(query: parent.title, itemType: itemType),
    ids: item.ids,
    image: parent.posterUrl,
    sourceRank: item.rank,
    year: item.year,
    seasonNumber: item.seasonNumber,
    episodeNumber: item.episodeNumber,
  );
}

List<WesternWatchOrderItem> assignTopLevelRoles(
  List<WesternWatchOrderItem> rows,
  TraktRootMedia root,
) {
  bool matchesRoot(WesternWatchOrderItem row) =>
      row.depth == 0 &&
      _typeMatches(row.kind, root.type) &&
      _idsMatch(row.ids, root.ids);

  var currentIndex = rows.indexWhere(
    (row) => matchesRoot(row) && !row.key.contains(':group:'),
  );
  if (currentIndex == -1) currentIndex = rows.indexWhere(matchesRoot);
  if (currentIndex == -1) return List.unmodifiable(rows);

  return List.unmodifiable([
    for (var index = 0; index < rows.length; index++)
      if (rows[index].depth != 0)
        rows[index].withRole(WesternWatchOrderItemRole.neutral)
      else if (matchesRoot(rows[index]) && index != currentIndex)
        rows[index].withRole(WesternWatchOrderItemRole.neutral)
      else if (index < currentIndex)
        rows[index].withRole(WesternWatchOrderItemRole.previous)
      else if (index == currentIndex)
        rows[index].withRole(WesternWatchOrderItemRole.current)
      else
        rows[index].withRole(WesternWatchOrderItemRole.next),
  ]);
}

bool _typeMatches(WesternWatchOrderItemKind kind, TraktMediaType type) {
  return (kind == WesternWatchOrderItemKind.movie &&
          type == TraktMediaType.movie) ||
      (kind == WesternWatchOrderItemKind.show && type == TraktMediaType.show);
}

bool _idsMatch(TraktIds first, TraktIds second) {
  return (first.trakt != null && first.trakt == second.trakt) ||
      (first.tmdb != null && first.tmdb == second.tmdb) ||
      (first.tvdb != null && first.tvdb == second.tvdb) ||
      (first.imdb != null && first.imdb == second.imdb) ||
      (first.slug != null && first.slug == second.slug);
}
