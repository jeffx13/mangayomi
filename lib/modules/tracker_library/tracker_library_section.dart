import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track_search.dart';

class TrackLibrarySection {
  /// Stable across languages: it is part of the cache key. [trackerShelfTitle]
  /// gives the heading.
  String name;
  Future<List<TrackSearch>?> Function() func;
  ItemType itemType;
  int syncId;
  bool isSearch;

  /// Whether what [func] answered is kept and shown again next time. Off for
  /// what is read from the device, which is current already.
  bool cache;

  /// What it is kept under, where the tracker, item type and name would name
  /// another shelf too.
  String? cacheKey;

  /// How long what was kept is shown before it is asked for again; forever
  /// when null, until the page is refreshed.
  Duration? maxAge;

  /// What a tap on one of its titles does, in place of showing it.
  FutureOr<void> Function(BuildContext context, TrackSearch track)? onTap;

  /// Whether a title the library holds, by its link or its name, is marked and
  /// opens there.
  bool marksLibrary;

  TrackLibrarySection({
    required this.name,
    required this.func,
    required this.syncId,
    this.itemType = ItemType.manga,
    this.isSearch = false,
    this.cache = true,
    this.cacheKey,
    this.maxAge,
    this.onTap,
    this.marksLibrary = false,
  });
}

/// The heading for the shelf called [name]; a shelf whose name is already
/// in the user's language (a status) is shown as it is.
String trackerShelfTitle(AppLocalizations l10n, String name) => switch (name) {
  'Search results' => l10n.shelf_search_results,
  'Continue watching series' => l10n.shelf_continue_watching_series,
  'Continue watching movies' => l10n.shelf_continue_watching_movies,
  'Watchlist series' => l10n.shelf_watchlist_series,
  'Watchlist movies' => l10n.shelf_watchlist_movies,
  'Trending Series' => l10n.shelf_trending_series,
  'Trending Movies' => l10n.shelf_trending_movies,
  'Popular Series' => l10n.shelf_popular_series,
  'Popular Movies' => l10n.shelf_popular_movies,
  'Top Series (All Time)' => l10n.shelf_top_series,
  'Top Movies (All Time)' => l10n.shelf_top_movies,
  'Airing Series' => l10n.shelf_airing_series,
  'Continue watching' => l10n.continue_watching,
  'Airing Anime' => l10n.shelf_airing_anime,
  'Popular Anime' => l10n.shelf_popular_anime,
  'Upcoming Anime' => l10n.shelf_upcoming_anime,
  'Latest Anime' => l10n.shelf_latest_anime,
  'Best Rated Anime' => l10n.shelf_best_rated_anime,
  'Trending Anime' => l10n.shelf_trending_anime,
  'Plan to watch' => l10n.plan_to_watch,
  'Continue reading' => l10n.shelf_continue_reading,
  'Plan to read' => l10n.plan_to_read,
  'Popular Manga' => l10n.shelf_popular_manga,
  'Top Manga' => l10n.shelf_top_manga,
  'Top Manhwa' => l10n.shelf_top_manhwa,
  'Top Manhua' => l10n.shelf_top_manhua,
  'Upcoming Manga' => l10n.shelf_upcoming_manga,
  'Trending Manga' => l10n.shelf_trending_manga,
  'This season' => l10n.shelf_this_season,
  'Latest Manga' => l10n.shelf_latest_manga,
  'Best Rated Manga' => l10n.shelf_best_rated_manga,
  'Trending Novels' => l10n.shelf_trending_novels,
  'Popular Novels' => l10n.shelf_popular_novels,
  'Best rated' => l10n.shelf_best_rated,
  'Most read' => l10n.shelf_most_read,
  _ => name,
};
