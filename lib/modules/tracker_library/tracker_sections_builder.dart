import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_section.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/services/trackers/local_tracker.dart';
import 'package:mangayomi/utils/constant.dart';

/// An account's shelves move with what is read elsewhere.
const accountShelfAge = Duration(minutes: 10);

/// The shelves of the connected account of [trackerProvider], [searchQuery]'s
/// results first where there is one.
List<TrackLibrarySection> buildTrackerSections({
  required BuildContext context,
  required WidgetRef ref,
  required TrackerProviders trackerProvider,
  required ItemType itemType,
  String? searchQuery,
}) {
  final syncId = trackerProvider.syncId;
  final account = _Account(ref, syncId);
  final sections = switch (trackerProvider) {
    TrackerProviders.myAnimeList => _sectionsMAL(account, itemType),
    TrackerProviders.anilist => _sectionsAL(account, itemType),
    TrackerProviders.kitsu => _sectionsKitsu(account, itemType),
    TrackerProviders.simkl => _sectionsSimkl(account),
    TrackerProviders.trakt => _sectionsTrakt(account),
    TrackerProviders.local => _sectionsLocal(context, ref, syncId, itemType),
    TrackerProviders.bangumi => _sectionsBangumi(context, account, itemType),
  };
  for (final section in sections) {
    section.maxAge = accountShelfAge;
  }

  if (searchQuery != null && searchQuery.isNotEmpty) {
    sections.insert(
      0,
      TrackLibrarySection(
        name: "Search results",
        syncId: syncId,
        func: () => account.state(itemType).search(searchQuery),
        itemType: itemType,
        isSearch: true,
        cache: syncId != TrackerProviders.local.syncId,
      ),
    );
  }

  return sections;
}

/// The shelves of one account. Each asks for a [ItemType] and shows as one,
/// which differ where films are asked for as manga.
class _Account {
  _Account(this.ref, this.syncId);

  final WidgetRef ref;
  final int syncId;

  TrackState state(ItemType itemType) => ref.read(
    trackStateProvider(
      track: Track(syncId: syncId, status: TrackStatus.completed),
      itemType: itemType,
      widgetRef: ref,
    ).notifier,
  );

  TrackLibrarySection _shelf(
    String name,
    ItemType asks,
    ItemType? shows,
    Future<List<TrackSearch>?> Function(TrackState state) load,
  ) => TrackLibrarySection(
    name: name,
    syncId: syncId,
    func: () => load(state(asks)),
    itemType: shows ?? asks,
  );

  TrackLibrarySection mine(String name, ItemType asks, {ItemType? shows}) =>
      _shelf(name, asks, shows, (state) => state.fetchUserData());

  TrackLibrarySection planned(String name, ItemType asks) =>
      _shelf(name, asks, null, (state) => state.fetchPlanningData());

  TrackLibrarySection watchlist(
    String name,
    ItemType asks, {
    ItemType? shows,
  }) => _shelf(name, asks, shows, (state) => state.fetchWatchlistData());

  TrackLibrarySection ranked(
    String name,
    ItemType asks, {
    String? by,
    ItemType? shows,
  }) => _shelf(
    name,
    asks,
    shows,
    (state) => state.fetchGeneralData(rankingType: by),
  );
}

/// One shelf per status, in the order the tracking sheet lists them.
List<TrackLibrarySection> _sectionsLocal(
  BuildContext context,
  WidgetRef ref,
  int syncId,
  ItemType itemType,
) {
  final local = ref.read(
    localTrackerProvider(
      syncId: syncId,
      itemType: itemType,
      widgetRef: ref,
    ).notifier,
  );
  return [
    for (final status in localTrackStatuses(itemType != ItemType.anime))
      TrackLibrarySection(
        name: getTrackStatus(status, context),
        syncId: syncId,
        func: () async => local.byStatus(status),
        itemType: itemType,
        cache: false,
      ),
  ];
}

/// One shelf per status, then the site's best ranked.
List<TrackLibrarySection> _sectionsBangumi(
  BuildContext context,
  _Account account,
  ItemType itemType,
) {
  final isManga = itemType != ItemType.anime;
  return [
    for (final status in [
      isManga ? TrackStatus.reading : TrackStatus.watching,
      isManga ? TrackStatus.planToRead : TrackStatus.planToWatch,
      TrackStatus.completed,
      TrackStatus.onHold,
      TrackStatus.dropped,
    ])
      account._shelf(
        getTrackStatus(status, context),
        itemType,
        null,
        (state) => state.fetchListed(status),
      ),
    account.ranked(isManga ? 'Top Manga' : 'Top Anime', itemType),
  ];
}

List<TrackLibrarySection> _sectionsTrakt(_Account account) {
  const series = ItemType.anime, movies = ItemType.manga;
  const shows = ItemType.anime;
  return [
    account.mine('Continue watching series', series),
    account.watchlist('Watchlist series', series),
    account.mine('Continue watching movies', movies, shows: shows),
    account.watchlist('Watchlist movies', movies, shows: shows),
    account.ranked('Trending Series', series),
    account.ranked('Trending Movies', movies, shows: shows),
    account.ranked('Popular Series', series, by: 'popular'),
    account.ranked('Popular Movies', movies, by: 'popular', shows: shows),
    account.ranked('Top Series (All Time)', series, by: 'favorited/all'),
    account.ranked(
      'Top Movies (All Time)',
      movies,
      by: 'favorited/all',
      shows: shows,
    ),
  ];
}

List<TrackLibrarySection> _sectionsSimkl(_Account account) {
  const series = ItemType.anime, movies = ItemType.manga;
  const shows = ItemType.anime;
  return [
    account.mine('Continue watching movies', movies, shows: shows),
    account.mine('Continue watching series', series),
    account.ranked('Trending Movies', movies, shows: shows),
    account.ranked('Trending Series', series),
    account.ranked('Airing Series', series, by: 'airing'),
    account.ranked('Top Series (All Time)', series, by: 'best'),
  ];
}

List<TrackLibrarySection> _sectionsMAL(_Account account, ItemType itemType) {
  const anime = ItemType.anime, manga = ItemType.manga;
  return itemType == ItemType.anime
      ? [
          account.mine('Continue watching', anime),
          account.ranked('Airing Anime', anime),
          account.ranked('Popular Anime', anime, by: 'bypopularity'),
          account.ranked('Upcoming Anime', anime, by: 'upcoming'),
        ]
      : [
          account.mine('Continue reading', manga),
          account.ranked('Popular Manga', manga, by: 'bypopularity'),
          account.ranked('Top Manga', manga, by: 'manga'),
          account.ranked('Top Manhwa', manga, by: 'manhwa'),
          account.ranked('Top Manhua', manga, by: 'manhua'),
        ];
}

List<TrackLibrarySection> _sectionsKitsu(_Account account, ItemType itemType) {
  final (asks, doing, kind) = itemType == ItemType.anime
      ? (ItemType.anime, 'watching', 'Anime')
      : (ItemType.manga, 'reading', 'Manga');
  return [
    account.mine('Continue $doing', asks),
    account.ranked('Popular $kind', asks),
    account.ranked('Latest $kind', asks, by: '-updatedAt'),
    account.ranked('Best Rated $kind', asks, by: '-averageRating'),
  ];
}

List<TrackLibrarySection> _sectionsAL(_Account account, ItemType itemType) {
  final (asks, doing, todo, kind) = itemType == ItemType.anime
      ? (ItemType.anime, 'watching', 'watch', 'Anime')
      : (ItemType.manga, 'reading', 'read', 'Manga');
  return [
    account.mine('Continue $doing', asks),
    account.planned('Plan to $todo', asks),
    account.ranked('Upcoming $kind', asks),
    account.ranked('Popular $kind', asks, by: 'sort: POPULARITY_DESC'),
    account.ranked('Trending $kind', asks, by: 'sort: TRENDING_DESC'),
    account.ranked(
      'Latest $kind',
      asks,
      by: 'sort: [UPDATED_AT_DESC, POPULARITY_DESC], status: RELEASING',
    ),
  ];
}
