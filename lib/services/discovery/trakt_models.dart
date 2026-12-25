import 'package:mangayomi/services/discovery/trakt_json.dart';

enum TraktMediaType {
  movie('movie'),
  show('show'),
  season('season'),
  episode('episode');

  const TraktMediaType(this.apiName);

  final String apiName;
}

class TraktIds {
  const TraktIds({this.trakt, this.tmdb, this.tvdb, this.imdb, this.slug});

  factory TraktIds.fromJson(Object? value) {
    final json = traktObject(value);
    return TraktIds(
      trakt: traktInt(json?['trakt']),
      tmdb: traktInt(json?['tmdb']),
      tvdb: traktInt(json?['tvdb']),
      imdb: traktString(json?['imdb']),
      slug: traktString(json?['slug']),
    );
  }

  final int? trakt;
  final int? tmdb;
  final int? tvdb;
  final String? imdb;
  final String? slug;

  bool matches(TraktIds other) {
    if (trakt != null && other.trakt != null) return trakt == other.trakt;
    if (tmdb != null && other.tmdb != null) return tmdb == other.tmdb;
    if (tvdb != null && other.tvdb != null) return tvdb == other.tvdb;
    if (imdb != null && other.imdb != null) return imdb == other.imdb;
    return slug != null && other.slug != null && slug == other.slug;
  }
}

class TraktRootMedia {
  const TraktRootMedia({
    required this.type,
    required this.title,
    required this.ids,
    this.year,
    this.originalTitle,
    this.overview,
    this.rating,
    this.posterUrl,
    this.genres = const [],
  });

  final TraktMediaType type;
  final String title;
  final String? originalTitle;
  final int? year;
  final TraktIds ids;
  final String? overview;
  final double? rating;
  final String? posterUrl;
  final List<String> genres;

  String get stableKey {
    if (ids.trakt case final int trakt) {
      return 'trakt:${type.apiName}:$trakt';
    }
    if (ids.tmdb case final int tmdb) return 'tmdb:${type.apiName}:$tmdb';
    return 'trakt:${type.apiName}:${ids.slug ?? title}';
  }
}

class TraktRecommendation {
  const TraktRecommendation({required this.rank, required this.media});

  final int rank;
  final TraktRootMedia media;
}

class TraktSeason {
  const TraktSeason({
    required this.number,
    required this.ids,
    required this.show,
    this.title,
    this.overview,
    this.episodeCount,
    this.rating,
    this.firstAired,
  });

  final int number;
  final String? title;
  final String? overview;
  final int? episodeCount;
  final double? rating;
  final DateTime? firstAired;
  final TraktIds ids;
  final TraktRootMedia show;
}

class TraktListItem {
  const TraktListItem({
    required this.rank,
    required this.type,
    required this.title,
    required this.ids,
    this.year,
    this.media,
    this.parentShow,
    this.seasonNumber,
    this.episodeNumber,
  });

  /// The list owner's explicit order. It is not recomputed from release dates.
  final int rank;
  final TraktMediaType type;
  final String title;
  final int? year;
  final TraktIds ids;
  final TraktRootMedia? media;

  /// Present for season and episode rows, so they can be matched to a show.
  final TraktRootMedia? parentShow;
  final int? seasonNumber;
  final int? episodeNumber;

  bool represents(TraktRootMedia root) {
    if (type == root.type && ids.matches(root.ids)) return true;
    return root.type == TraktMediaType.show &&
        parentShow?.ids.matches(root.ids) == true;
  }
}

class TraktListCandidate {
  const TraktListCandidate({
    required this.listId,
    required this.name,
    required this.isOfficial,
    required this.score,
    this.ownerSlug,
    this.author,
    this.description,
    this.sourceUrl,
    this.likes = 0,
    this.itemCount = 0,
    this.items = const [],
  });

  final String listId;
  final String name;
  final String? ownerSlug;
  final String? author;
  final String? description;
  final String? sourceUrl;
  final bool isOfficial;
  final int likes;
  final int itemCount;
  final double score;

  /// Populated by TraktDiscovery.findWatchOrderLists. Keeping it on the
  /// candidate lets a selector open the chosen list without another request.
  final List<TraktListItem> items;

  String get stableKey => isOfficial
      ? 'trakt:list:official:$listId'
      : 'trakt:list:personal:${ownerSlug ?? 'unknown'}:$listId';

  TraktListCandidate withItems(List<TraktListItem> value) {
    return TraktListCandidate(
      listId: listId,
      name: name,
      ownerSlug: ownerSlug,
      author: author,
      description: description,
      sourceUrl: sourceUrl,
      isOfficial: isOfficial,
      likes: likes,
      itemCount: itemCount,
      score: score,
      items: List.unmodifiable(value),
    );
  }
}

int compareTraktListCandidates(
  TraktListCandidate first,
  TraktListCandidate second,
) {
  if (first.isOfficial != second.isOfficial) {
    return first.isOfficial ? -1 : 1;
  }
  final scoreComparison = second.score.compareTo(first.score);
  if (scoreComparison != 0) return scoreComparison;
  final likesComparison = second.likes.compareTo(first.likes);
  if (likesComparison != 0) return likesComparison;
  return first.listId.compareTo(second.listId);
}
