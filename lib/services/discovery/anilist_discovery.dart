import 'dart:async';

import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/anilist_client.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/kitsu_discovery.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/title_match.dart';

/// Every media query returns these, so [DiscoveryMedia.fromJson] reads all.
const String _mediaFields = '''
    id
    idMal
    title { romaji english native }
    coverImage { large color }
    bannerImage
    description(asHtml: false)
    format
    status
    type
    episodes
    chapters
    averageScore
    genres
    season
    seasonYear
    startDate { year month }''';

/// AniList answers a search with the heavier [_mediaFields] with a 500, the
/// description above all.
const String _searchFields = '''
    id
    idMal
    title { romaji english native }
    coverImage { large color }
    format
    episodes
    chapters
    averageScore
    season
    seasonYear''';

String _mediaTypeOf(ItemType itemType) =>
    itemType == ItemType.anime ? "ANIME" : "MANGA";

/// Novels are MANGA of format NOVEL on AniList.
Future<List<DiscoveryMedia>> fetchDiscoveryPage({
  required ItemType itemType,
  List<String>? sort,
  String? search,
  int page = 1,
  int perPage = 25,
}) async {
  final variables = {
    "page": page,
    "perPage": perPage,
    "type": _mediaTypeOf(itemType),
    "sort": sort,
    "search": search,
  };
  // AniList answers 500 to `format_in: null`, so the argument is left out.
  final formatFilter = switch (itemType) {
    ItemType.novel => ", format_in: [NOVEL]",
    ItemType.manga => ", format_not_in: [NOVEL]",
    ItemType.anime => "",
  };
  final query =
      '''
    query(\$page: Int, \$perPage: Int, \$type: MediaType, \$sort: [MediaSort], \$search: String) {
      Page(page: \$page, perPage: \$perPage) {
        media(type: \$type, sort: \$sort, search: \$search$formatFilter) {
$_searchFields
        }
      }
    }''';
  final data = await anilistQuery(query, variables);
  final list = data?["Page"]?["media"] as List?;
  return list
          ?.map((e) => DiscoveryMedia.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [];
}

/// What AniList says of the media [id].
Future<DiscoveryMedia?> fetchMedia(int id) async {
  final data = await anilistQuery(
    '''
    query(\$id: Int) {
      Media(id: \$id) {
$_mediaFields
      }
    }''',
    {'id': id},
  );
  final media = data?['Media'] as Map<String, dynamic>?;
  return media == null ? null : DiscoveryMedia.fromJson(media);
}

/// What the media [id] is called in English and where it comes from.
Future<({String? english, String? native})> fetchTitles(int id) async {
  final data = await anilistQuery(
    r'''
    query($id: Int) {
      Media(id: $id) { title { english native } }
    }''',
    {'id': id},
  );
  final title = data?['Media']?['title'];
  return (
    english: title?['english'] as String?,
    native: title?['native'] as String?,
  );
}

/// The MyAnimeList id of the media [id], where AniList knows one.
Future<int?> fetchMalId(int id) async {
  final data = await anilistQuery(
    r'''
    query($id: Int) {
      Media(id: $id) { idMal }
    }''',
    {'id': id},
  );
  return data?['Media']?['idMal'] as int?;
}

/// An episode to come and when, in milliseconds since the epoch.
typedef AiringTime = ({int episode, int at});

/// A show and the episodes it has yet to air, [total] of them in all; [over]
/// once no more will.
typedef AiringShow = ({
  int id,
  int? malId,
  String title,
  int? total,
  bool over,
  List<AiringTime> ahead,
});

/// What AniList knows of the shows [ids], up to 50 at once, by that id; [mal]
/// where they are MyAnimeList's.
Future<Map<int, AiringShow>> fetchAirings(
  List<int> ids, {
  bool mal = false,
}) async {
  if (ids.isEmpty) return const {};
  final data = await anilistQuery(
    '''
    query(\$ids: [Int]) {
      Page(perPage: 50) {
        media(type: ANIME, ${mal ? 'idMal_in' : 'id_in'}: \$ids) {
          id
          idMal
          title { romaji english native }
          status
          episodes
          airingSchedule(notYetAired: true, perPage: 12) {
            nodes { episode airingAt }
          }
        }
      }
    }''',
    {'ids': ids},
  );
  final shows = <int, AiringShow>{};
  for (final json in data?['Page']?['media'] as List? ?? const []) {
    final media = DiscoveryMedia.fromJson(json as Map<String, dynamic>);
    final key = mal ? media.idMal : media.id;
    if (key == null) continue;
    shows[key] = (
      id: media.id,
      malId: media.idMal,
      title: media.title,
      total: media.episodes,
      over: const {'FINISHED', 'CANCELLED'}.contains(media.status),
      ahead: [
        for (final node
            in json['airingSchedule']?['nodes'] as List? ?? const [])
          (
            episode: node['episode'] as int,
            at: (node['airingAt'] as int) * 1000,
          ),
      ],
    );
  }
  return shows;
}

/// A list AniList shows everyone.
enum DiscoverShelf { trending, popular, thisSeason, upcoming }

/// A season is a quarter of the year: anime airing in it, manga started in it.
Future<List<DiscoveryMedia>> fetchDiscoverShelf(
  ItemType itemType,
  DiscoverShelf shelf, {
  bool adult = false,
  DateTime? now,
}) async {
  final today = now ?? DateTime.now();
  final quarter = (today.month - 1) ~/ 3;
  final anime = itemType == ItemType.anime;
  // Literals: an argument that is present but null makes AniList fail.
  final arguments = [
    'type: ${_mediaTypeOf(itemType)}',
    if (itemType == ItemType.manga) 'format_not_in: [NOVEL]',
    if (itemType == ItemType.novel) 'format_in: [NOVEL]',
    if (!adult) 'isAdult: false',
    ...switch (shelf) {
      DiscoverShelf.trending => const ['sort: TRENDING_DESC'],
      DiscoverShelf.popular => const ['sort: POPULARITY_DESC'],
      DiscoverShelf.thisSeason => [
        if (anime) ...[
          'season: ${const ['WINTER', 'SPRING', 'SUMMER', 'FALL'][quarter]}',
          'seasonYear: ${today.year}',
        ] else
          // A fuzzy date: the day 0 comes before the month's first.
          'startDate_greater: ${today.year * 10000 + (quarter * 3 + 1) * 100}',
        'sort: POPULARITY_DESC',
      ],
      DiscoverShelf.upcoming => const [
        'status: NOT_YET_RELEASED',
        'sort: POPULARITY_DESC',
      ],
    },
  ];
  final data = await anilistQuery('''
    query {
      Page(perPage: 30) {
        media(${arguments.join(', ')}) {
          id
          title { romaji english native }
          coverImage { large }
          averageScore
          episodes
          chapters
        }
      }
    }''', const {});
  return [
    for (final media in data?['Page']?['media'] as List? ?? const [])
      DiscoveryMedia.fromJson(media as Map<String, dynamic>),
  ];
}

/// The anime AniList finds for each of [names], asked for in one request, with
/// the other names it has for them.
Future<List<List<DiscoveryMedia>>> searchAnime(List<String> names) async {
  final variables = {for (final (i, name) in names.indexed) 'q$i': name};
  final pages = [
    for (final q in variables.keys)
      '''
      $q: Page(perPage: 8) {
        media(type: ANIME, sort: SEARCH_MATCH, search: \$$q) {
$_searchFields
    synonyms
        }
      }''',
  ];
  final data = await anilistQuery(
    'query(${variables.keys.map((q) => '\$$q: String').join(', ')}) {\n'
    '${pages.join('\n')}\n}',
    variables,
  );
  return [
    for (final q in variables.keys)
      [
        for (final media in data?[q]?['media'] as List? ?? const [])
          DiscoveryMedia.fromJson(media as Map<String, dynamic>),
      ],
  ];
}

/// The id of [title] and whose it is: Kitsu answers when AniList will not, and
/// their ids are not interchangeable.
Future<(DiscoveryService, int)?> searchMediaRef(
  ItemType itemType,
  String title,
) async {
  try {
    final results = await fetchDiscoveryPage(
      itemType: itemType,
      search: title,
      sort: const ["SEARCH_MATCH"],
      perPage: _searchHits,
    );
    final id = _bestHit(title, results);
    if (id != null) return (DiscoveryService.anilist, id);
  } on DiscoveryUnavailable {
    final id = await kitsuSearchMediaId(itemType, title);
    if (id != null) return (DiscoveryService.kitsu, id);
    rethrow;
  }
  return null;
}

/// The AniList id for [title], or null. Kept for callers that can only work
/// against AniList, such as recommendations.
Future<int?> searchMediaId(ItemType itemType, String title) async {
  final results = await fetchDiscoveryPage(
    itemType: itemType,
    search: title,
    sort: const ["SEARCH_MATCH"],
    perPage: _searchHits,
  );
  return _bestHit(title, results);
}

const int _searchHits = 5;

/// The id of the hit whose own titles match [title], or null when none does:
/// the first hit alone can be a different series.
int? _bestHit(String title, List<DiscoveryMedia> hits) {
  final best = bestTitleMatch(title, [
    for (final m in hits) [?m.romaji, ?m.english, ?m.native],
  ]);
  return best == null ? null : hits[best].id;
}

/// "More like this" for a given AniList media id.
Future<List<DiscoveryMedia>> fetchRecommendations(
  int mediaId, {
  int perPage = 25,
}) async {
  const query =
      '''
    query(\$id: Int, \$perPage: Int) {
      Media(id: \$id) {
        recommendations(sort: RATING_DESC, perPage: \$perPage) {
          nodes { mediaRecommendation {
$_mediaFields
          } }
        }
      }
    }''';
  final data = await anilistQuery(query, {"id": mediaId, "perPage": perPage});
  final nodes = data?["Media"]?["recommendations"]?["nodes"] as List?;
  return nodes
          ?.map((n) => (n as Map<String, dynamic>)["mediaRecommendation"])
          .whereType<Map<String, dynamic>>()
          .map((m) => DiscoveryMedia.fromJson(m))
          .toList() ??
      const [];
}

/// A media plus its relations in one call, for building a watch order. AniList
/// gives no linear order, so the caller filters/orders the graph.
Future<(DiscoveryMedia?, List<DiscoveryRelation>)> fetchMediaWithRelations(
  int mediaId, {
  DiscoveryService source = DiscoveryService.anilist,
  ItemType itemType = ItemType.anime,
}) async {
  if (source == DiscoveryService.kitsu) {
    return kitsuMediaWithRelations(itemType, mediaId);
  }
  final query =
      '''
    query(\$id: Int) {
      Media(id: \$id) {
$_mediaFields
        relations { edges { relationType node {
$_mediaFields
        } } }
      }
    }''';
  final data = await anilistQuery(query, {"id": mediaId});
  final media = data?["Media"] as Map<String, dynamic>?;
  if (media == null) return (null, const <DiscoveryRelation>[]);
  final edges = media["relations"]?["edges"] as List?;
  final relations =
      edges
          ?.map((e) => DiscoveryRelation.fromEdge(e as Map<String, dynamic>))
          .toList() ??
      <DiscoveryRelation>[];
  return (DiscoveryMedia.fromJson(media), relations);
}
