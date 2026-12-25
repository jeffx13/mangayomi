import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/title_match.dart';

/// A title as a metadata service tells of it.
class DiscoveryMedia {
  final int id;

  /// Which service produced [id]. Kitsu ids are not AniList ids, so a follow-up
  /// call has to go back to whoever answered the first one.
  final DiscoveryService source;
  final int? idMal;
  final String? romaji;
  final String? english;
  final String? native;
  final List<String> synonyms;
  final String? coverImage;
  final String? coverColor;
  final String? bannerImage;
  final String? description;
  final String? format;
  final String? status;
  final int? episodes;
  final int? chapters;
  final int? averageScore;
  final List<String> genres;
  final String? season;
  final int? seasonYear;
  final String? type;
  final int? startYear;
  final int? startMonth;
  final int? startDay;

  DiscoveryMedia({
    required this.id,
    this.source = DiscoveryService.anilist,
    this.idMal,
    this.romaji,
    this.english,
    this.native,
    this.synonyms = const [],
    this.coverImage,
    this.coverColor,
    this.bannerImage,
    this.description,
    this.format,
    this.status,
    this.episodes,
    this.chapters,
    this.averageScore,
    this.genres = const [],
    this.season,
    this.seasonYear,
    this.type,
    this.startYear,
    this.startMonth,
    this.startDay,
  });

  /// Its ids, as the trackers go by them.
  List<CatalogId> get catalogIds => switch (source) {
    DiscoveryService.kitsu => [(TrackerProviders.kitsu.syncId, id)],
    DiscoveryService.anilist => [
      (TrackerProviders.anilist.syncId, id),
      if (idMal case final mal?) (TrackerProviders.myAnimeList.syncId, mal),
    ],
    // No tracker goes by MangaUpdates' ids.
    DiscoveryService.mangaUpdates => const [],
  };

  /// English where it has such a name, else romanised, else its own.
  String get title =>
      english ?? englishNameIn(synonyms) ?? romaji ?? native ?? "Unknown";

  /// Search term to bridge to installed sources (extensions match by title, so
  /// Romaji is usually the safest key, with English as a fallback).
  String get searchTitle => romaji ?? english ?? native ?? "";

  /// AniList type is ANIME or MANGA (novels are MANGA with format NOVEL).
  bool get isAnime => type == "ANIME";

  /// Chronological key for release-order sorting; undated entries sort last.
  int get startSortKey => startYear == null
      ? 1 << 30
      : (startYear! * 13 + (startMonth ?? 0)) * 32 + (startDay ?? 0);

  factory DiscoveryMedia.fromJson(Map<String, dynamic> json) {
    final t = json["title"] as Map<String, dynamic>?;
    final cover = json["coverImage"] as Map<String, dynamic>?;
    final start = json["startDate"] as Map<String, dynamic>?;
    return DiscoveryMedia(
      id: json["id"] as int,
      idMal: json["idMal"] as int?,
      romaji: t?["romaji"] as String?,
      english: t?["english"] as String?,
      native: t?["native"] as String?,
      synonyms: [...?(json["synonyms"] as List?)?.whereType<String>()],
      coverImage: cover?["large"] as String?,
      coverColor: cover?["color"] as String?,
      bannerImage: json["bannerImage"] as String?,
      description: json["description"] as String?,
      format: json["format"] as String?,
      status: json["status"] as String?,
      episodes: json["episodes"] as int?,
      chapters: json["chapters"] as int?,
      averageScore: json["averageScore"] as int?,
      genres: (json["genres"] as List?)?.cast<String>() ?? const [],
      season: json["season"] as String?,
      seasonYear: json["seasonYear"] as int?,
      type: json["type"] as String?,
      startYear: start?["year"] as int?,
      startMonth: start?["month"] as int?,
      startDay: start?["day"] as int?,
    );
  }
}

class DiscoveryRelation {
  /// PREQUEL, SEQUEL, SIDE_STORY, PARENT, SPIN_OFF, ALTERNATIVE, ADAPTATION, etc.
  final String relationType;
  final DiscoveryMedia media;

  DiscoveryRelation({required this.relationType, required this.media});

  factory DiscoveryRelation.fromEdge(Map<String, dynamic> edge) =>
      DiscoveryRelation(
        relationType: edge["relationType"] as String? ?? "",
        media: DiscoveryMedia.fromJson(edge["node"] as Map<String, dynamic>),
      );
}
