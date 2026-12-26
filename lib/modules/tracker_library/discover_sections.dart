import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_section.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/mangaupdates_discovery.dart';
import 'package:mangayomi/services/trackers/anilist_values.dart';

/// How long a shelf of AniList's public lists is kept.
const discoverShelfAge = Duration(hours: 6);

/// The shelves shown with no tracker connected.
List<TrackLibrarySection> buildDiscoverSections({
  required ItemType itemType,
  required bool adult,
  required FutureOr<void> Function(BuildContext context, TrackSearch track)
  find,
}) {
  final syncId = TrackerProviders.anilist.syncId;
  final anime = itemType == ItemType.anime;
  final kind = switch (itemType) {
    ItemType.anime => 'Anime',
    ItemType.manga => 'Manga',
    ItemType.novel => 'Novels',
  };
  TrackLibrarySection shelf(
    String name,
    String key,
    int syncId,
    Future<List<DiscoveryMedia>> Function() fetch,
  ) => TrackLibrarySection(
    name: name,
    syncId: syncId,
    itemType: itemType,
    cacheKey: '${discoverCachePrefix(itemType)}$key-$adult',
    maxAge: discoverShelfAge,
    onTap: find,
    marksLibrary: true,
    func: () async => [
      for (final media in await fetch())
        TrackSearch(
          syncId: syncId,
          mediaId: media.id,
          // The name sources most often go by.
          title: media.searchTitle,
          coverUrl: media.coverImage ?? '',
          // A link made from here completes at this.
          totalChapter: anime ? media.episodes : media.chapters,
          score: anilistAverageOutOfTen(media.averageScore),
          // AniList's shelves ask for these when a title is opened.
          summary: media.description ?? '',
          startDate: '${media.startYear ?? ''}',
          genres: media.genres,
          trackingUrl: '',
        ),
    ],
  );
  return [
    for (final (list, name) in [
      (DiscoverShelf.trending, 'Trending $kind'),
      (DiscoverShelf.popular, 'Popular $kind'),
      // Novels have their other two from MangaUpdates.
      if (itemType != ItemType.novel) ...[
        (DiscoverShelf.thisSeason, 'This season'),
        (DiscoverShelf.upcoming, 'Upcoming $kind'),
      ],
    ])
      shelf(
        name,
        list.name,
        syncId,
        () => fetchDiscoverShelf(itemType, list, adult: adult),
      ),
    if (itemType == ItemType.novel)
      for (final (list, name) in [
        (NovelShelf.bestRated, 'Best rated'),
        (NovelShelf.mostRead, 'Most read'),
      ])
        shelf(
          name,
          list.name,
          mangaUpdatesSyncId,
          () => fetchNovelShelf(list, adult: adult),
        ),
  ];
}

/// Apart from AniList's account, whose own shelves are cleared as it changes.
String discoverCachePrefix(ItemType itemType) => 'discover-${itemType.name}-';
