import 'dart:convert';

import 'package:collection/collection.dart';

import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/error_toast.dart';

Future<List<ImdbTitle>> fetchImdbTitles(String query) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    // Encoded, since a title containing & or # cut the query short.
    final res = await http.get(
      Uri.https('api.imdbapi.dev', '/search/titles', {'query': query}),
      headers: {
        "Accept": "application/json",
        "User-Agent": metadataApiUserAgent,
      },
    );
    final data = json.decode(res.body) as Map<String, dynamic>;
    return (data["titles"] as List?)
            ?.map((e) => ImdbTitle.fromJson(e))
            .toList() ??
        [];
  } catch (error, stackTrace) {
    recordError(error, stack: stackTrace, source: 'fetch_subtitles');
    rethrow;
  }
}

Future<List<ImdbEpisode>?> fetchImdbEpisodes(String imdbId) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final url = "https://api.imdbapi.dev/titles/$imdbId/episodes";
    final res = await http.get(
      Uri.parse(url),
      headers: {
        "Accept": "application/json",
        "User-Agent": metadataApiUserAgent,
      },
    );
    return parseImdbEpisodes(res.body);
  } catch (error, stackTrace) {
    recordError(error, stack: stackTrace, source: 'fetch_subtitles');
    rethrow;
  }
}

/// Null for a title without episode data: the caller offers the title's own.
List<ImdbEpisode>? parseImdbEpisodes(String body) {
  final Object? data;
  try {
    data = json.decode(body);
  } on FormatException {
    return null;
  }
  if (data is! Map<String, dynamic>) return null;
  return (data["episodes"] as List?)
      ?.map((e) => ImdbEpisode.fromJson(e))
      .toList();
}

Future<List<ImdbSubtitle>?> fetchImdbSubtitles(String imdbId) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    final url = "https://wyzie.mangayomi.workers.dev/search?id=$imdbId";
    final res = await http.get(
      Uri.parse(url),
      headers: {
        "Accept": "application/json",
        "User-Agent": metadataApiUserAgent,
      },
    );
    final data = json.decode(res.body) as List?;
    return data
        ?.map((e) => ImdbSubtitle.fromJson(e))
        .where((e) => e.url != null)
        .toList();
  } catch (error, stackTrace) {
    recordError(error, stack: stackTrace, source: 'fetch_subtitles');
    rethrow;
  }
}

/// Where [season] and [episode] stand in [episodes], null if they aren't there
/// or the number can't be told.
int? imdbEpisodeAt(List<ImdbEpisode> episodes, int season, double? episode) {
  if (episode == null || episode != episode.truncateToDouble()) return null;
  final at = episodes.indexWhere(
    (e) => e.season == '$season' && e.episode == '${episode.toInt()}',
  );
  return at < 0 ? null : at;
}

/// [subtitles] in the app's [language] first, then English, then the rest by
/// their language's name; within a language as they came.
List<ImdbSubtitle> subtitlesByLanguage(
  List<ImdbSubtitle> subtitles,
  String language,
) {
  // The service's own codes for Portuguese of Brazil and kinds of Chinese.
  const same = {'pb': 'pt', 'zt': 'zh', 'ze': 'zh'};
  int rank(ImdbSubtitle subtitle) {
    final code = (subtitle.language ?? '').toLowerCase().split(
      RegExp('[-_]'),
    )[0];
    final base = same[code] ?? code;
    return base == language ? 0 : (base == 'en' ? 1 : 2);
  }

  final sorted = [...subtitles];
  mergeSort<ImdbSubtitle>(
    sorted,
    compare: (a, b) {
      final by = rank(a).compareTo(rank(b));
      return by != 0 ? by : a.languageName.compareTo(b.languageName);
    },
  );
  return sorted;
}

class ImdbTitle {
  final String id;
  final String? type;
  final String primaryTitle;
  final String? originalTitle;
  final String? primaryImage;
  final int? startYear;
  final int? endYear;
  final double? aggregateRating;
  final int? voteCount;

  ImdbTitle({
    required this.id,
    this.type,
    required this.primaryTitle,
    this.originalTitle,
    this.primaryImage,
    this.startYear,
    this.endYear,
    this.aggregateRating,
    this.voteCount,
  });

  factory ImdbTitle.fromJson(Map<String, dynamic> json) {
    return ImdbTitle(
      id: json["id"],
      type: json["type"],
      primaryTitle: json["primaryTitle"] ?? "???",
      originalTitle: json["originalTitle"],
      primaryImage: json["primaryImage"]?["url"],
      startYear: json["startYear"],
      endYear: json["endYear"],
      aggregateRating: json["rating"]?["aggregateRating"] is int
          ? (json["rating"]?["aggregateRating"] as int).toDouble()
          : json["rating"]?["aggregateRating"],
      voteCount: json["rating"]?["voteCount"],
    );
  }
}

class ImdbEpisode {
  final String id;
  final String title;
  final String? primaryImage;
  final String season;
  final String episode;

  ImdbEpisode({
    required this.id,
    required this.title,
    this.primaryImage,
    required this.season,
    required this.episode,
  });

  factory ImdbEpisode.fromJson(Map<String, dynamic> json) {
    return ImdbEpisode(
      id: json["id"],
      title: json["title"] ?? "???",
      primaryImage: json["primaryImage"]?["url"],
      season: json["season"] ?? "?",
      episode: (json["episodeNumber"] as int?)?.toString() ?? "?",
    );
  }
}

class ImdbSubtitle {
  final String id;
  final String? url;
  final String? flagUrl;
  final String? format;
  final String? encoding;
  final String? displayLang;
  final String? language;
  final String? name;
  final bool isHearingImpaired;

  ImdbSubtitle({
    required this.id,
    this.url,
    this.flagUrl,
    this.format,
    this.encoding,
    this.displayLang,
    this.language,
    this.name,
    required this.isHearingImpaired,
  });

  String get languageName => displayLang ?? language ?? '';

  factory ImdbSubtitle.fromJson(Map<String, dynamic> json) {
    return ImdbSubtitle(
      id: json["id"],
      url: json["url"],
      flagUrl: json["flagUrl"],
      format: json["format"],
      encoding: json["encoding"],
      displayLang: json["display"],
      language: json["language"],
      name: json["media"],
      isHearingImpaired: json["isHearingImpaired"] ?? false,
    );
  }
}
