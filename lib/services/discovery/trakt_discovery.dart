import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/discovery/trakt_json.dart';
import 'package:mangayomi/services/discovery/trakt_list_ranking.dart';
import 'package:mangayomi/services/discovery/trakt_models.dart';
import 'package:mangayomi/utils/app_identity.dart';

const String _traktBaseUrl = 'https://api.trakt.tv';
const String traktClientId =
    '5520c7e24da0d8d73ec80315b61b9849483583b013cb7f296c6db723eb9886a1';
const String _traktUserAgent = '$appName Trakt Discovery';

typedef TraktHttpGet = Future<http.Response> Function(
  Uri uri, {
  Map<String, String>? headers,
});

class TraktDiscoveryException implements Exception {
  const TraktDiscoveryException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode == null
      ? 'TraktDiscoveryException: $message'
      : 'TraktDiscoveryException: $message (HTTP $statusCode)';
}

/// Public Trakt metadata only. No account or OAuth state is used here.
class TraktDiscovery {
  TraktDiscovery({
    TraktHttpGet? get,
    this.requestTimeout = const Duration(seconds: 12),
    this.maxRecommendations = 25,
    this.maxSeasons = 100,
  }) : _get = get ?? http.get;

  final TraktHttpGet _get;
  final Duration requestTimeout;
  final int maxRecommendations;
  static const maxListCandidates = 9;
  static const maxListItems = 200;
  final int maxSeasons;

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'trakt-api-key': traktClientId,
    'trakt-api-version': '2',
    'User-Agent': _traktUserAgent,
  };

  Future<TraktRootMedia?> resolveByTmdbId({
    required int tmdbId,
    required TraktMediaType type,
  }) async {
    _requireRootType(type);
    final rows = await _getList('/search/tmdb/$tmdbId', {
      'type': type.apiName,
      'extended': 'full,images',
    });
    for (final row in rows) {
      final media = traktMediaOfRow(row, type);
      if (media?.ids.tmdb == tmdbId) return media;
    }
    return null;
  }

  Future<TraktRootMedia?> resolveByTraktId({
    required int traktId,
    required TraktMediaType type,
  }) async {
    _requireRootType(type);
    final rows = await _getList('/search/trakt/$traktId', {
      'type': type.apiName,
      'extended': 'full,images',
    });
    for (final row in rows) {
      final media = traktMediaOfRow(row, type);
      if (media?.ids.trakt == traktId) return media;
    }
    return null;
  }

  Future<TraktRootMedia?> resolveByTitle({
    required String title,
    required TraktMediaType type,
    int? year,
  }) async {
    _requireRootType(type);
    final rows = await _getList('/search/${type.apiName}', {
      'query': _escapeSearchQuery(title),
      'fields': 'title,original_title,aliases,translations',
      'extended': 'full,images',
      'limit': '10',
      if (year != null) 'years': '$year',
    });
    final candidates = rows
        .map((row) => traktMediaOfRow(row, type))
        .whereType<TraktRootMedia>()
        .where((media) => year == null || media.year == year)
        .toList();
    if (candidates.isEmpty) return null;

    final best = bestTitleMatch(title, [
      for (final media in candidates)
        [
          media.title,
          if (media.originalTitle case final String original) original,
        ],
    ]);
    return best == null ? null : candidates[best];
  }

  Future<List<TraktRecommendation>> fetchRecommendations(
    TraktRootMedia root, {
    int limit = 20,
  }) async {
    _requireRootType(root.type);
    final id = _rootIdentifier(root);
    final capped = _cap(limit, maxRecommendations);
    if (capped == 0) return const [];
    final plural = root.type == TraktMediaType.movie ? 'movies' : 'shows';
    final rows = await _getList('/$plural/$id/related', {
      'extended': 'full,images',
      'limit': '$capped',
    });

    final results = <TraktRecommendation>[];
    for (final row in rows) {
      final media = traktMediaOf(traktPayload(row, root.type), root.type);
      if (media == null || media.ids.matches(root.ids)) continue;
      results.add(TraktRecommendation(rank: results.length + 1, media: media));
      if (results.length == capped) break;
    }
    return List.unmodifiable(results);
  }

  /// Only lists that contain [root], from narrow searches rather than popular
  /// lists.
  Future<List<TraktListCandidate>> findWatchOrderLists(
    TraktRootMedia root, {
    int limit = 5,
  }) async {
    _requireRootType(root.type);
    final resultLimit = _cap(limit, maxListCandidates);
    if (resultLimit == 0) return const [];

    final perSearch = _cap(maxListCandidates, 10);
    final byKey = <String, TraktListCandidate>{};
    const phrases = ['watch order', 'chronology', 'collection'];
    final searches = await Future.wait([
      for (final phrase in phrases)
        _getList('/search/list', {
          'query': '${_escapeSearchQuery(root.title)} $phrase',
          'fields': 'name,description',
          'extended': 'full',
          'limit': '$perSearch',
        }),
    ]);
    for (final (i, phrase) in phrases.indexed) {
      for (final row in searches[i]) {
        final candidate = traktListCandidate(row, root, phrase);
        if (candidate == null) continue;
        final previous = byKey[candidate.stableKey];
        if (previous == null || candidate.score > previous.score) {
          byKey[candidate.stableKey] = candidate;
        }
      }
    }

    final candidates = byKey.values.toList()..sort(compareTraktListCandidates);
    final accepted = <TraktListCandidate>[];
    final checked = candidates
        .take(_cap(resultLimit + 2, maxListCandidates))
        .toList();
    final loaded = await Future.wait([
      for (final candidate in checked)
        fetchListItems(candidate).then<(List<TraktListItem>, Object?)>(
          (items) => (items, null),
          onError: (Object error) => (const <TraktListItem>[], error),
        ),
    ]);
    for (final (i, candidate) in checked.indexed) {
      final (items, error) = loaded[i];
      // Search may still name a deleted or private list; other errors surface.
      if (error is TraktDiscoveryException &&
          (error.statusCode == 403 || error.statusCode == 404)) {
        continue;
      }
      if (error != null) throw error;
      if (items.length < 2) continue;
      if (!items.any((item) => item.represents(root))) continue;
      accepted.add(candidate.withItems(items));
      if (accepted.length == resultLimit) break;
    }
    return List.unmodifiable(accepted);
  }

  Future<List<TraktListItem>> fetchListItems(
    TraktListCandidate candidate,
  ) async {
    final path = candidate.isOfficial
        ? '/lists/${candidate.listId}/items'
        : '/users/${candidate.ownerSlug}/lists/${candidate.listId}/items';
    final rows = await _getList(path, {
      'type': 'movie,show,season,episode',
      'extended': 'full,images',
      'page': '1',
      'limit': '$maxListItems',
      'sort_by': 'rank',
      'sort_how': 'asc',
    });

    final items = <TraktListItem>[];
    for (
      var index = 0;
      index < rows.length && items.length < maxListItems;
      index++
    ) {
      final item = traktListItem(rows[index], fallbackRank: index + 1);
      if (item != null) items.add(item);
    }
    return List.unmodifiable(items);
  }

  Future<List<TraktSeason>> fetchSeasons(
    TraktRootMedia show, {
    int? limit,
  }) async {
    if (show.type != TraktMediaType.show) {
      throw ArgumentError.value(show.type, 'show.type', 'must be show');
    }
    final capped = _cap(limit ?? maxSeasons, maxSeasons);
    if (capped == 0) return const [];
    final rows = await _getList('/shows/${_rootIdentifier(show)}/seasons', {
      'extended': 'full',
      'limit': '$capped',
    });
    final seasons = <TraktSeason>[];
    for (final row in rows) {
      final season = traktSeason(row, show);
      if (season == null || season.number == 0) continue;
      seasons.add(season);
      if (seasons.length == capped) break;
    }
    seasons.sort((a, b) => a.number.compareTo(b.number));
    return List.unmodifiable(seasons);
  }

  Future<List<Map<String, dynamic>>> _getList(
    String path,
    Map<String, String> query,
  ) async {
    final uri = Uri.parse('$_traktBaseUrl$path')
        .replace(queryParameters: query.isEmpty ? null : query);
    http.Response response;
    try {
      response = await _get(uri, headers: _headers).timeout(requestTimeout);
    } on TimeoutException {
      throw TraktDiscoveryException(
        'Request timed out after ${requestTimeout.inSeconds} seconds',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw TraktDiscoveryException(
        'Trakt request failed',
        statusCode: response.statusCode,
      );
    }
    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const TraktDiscoveryException('Trakt returned invalid JSON');
    }
    if (decoded is! List) {
      throw const TraktDiscoveryException('Trakt returned an unexpected body');
    }
    return decoded.whereType<Map<String, dynamic>>().toList();
  }
}

String _rootIdentifier(TraktRootMedia root) {
  final value = root.ids.trakt ?? root.ids.slug;
  if (value == null) {
    throw ArgumentError.value(root.ids, 'root.ids', 'needs a Trakt id or slug');
  }
  return '$value';
}

void _requireRootType(TraktMediaType type) {
  if (type != TraktMediaType.movie && type != TraktMediaType.show) {
    throw ArgumentError.value(type, 'type', 'must be movie or show');
  }
}

int _cap(int requested, int maximum) {
  if (requested <= 0 || maximum <= 0) return 0;
  return requested < maximum ? requested : maximum;
}

String _escapeSearchQuery(String value) {
  const reserved = <String>{
    '+',
    '-',
    '&',
    '|',
    '!',
    '(',
    ')',
    '{',
    '}',
    '[',
    ']',
    '^',
    '"',
    '~',
    '*',
    '?',
    ':',
    '/',
    '\\',
  };
  final escaped = StringBuffer();
  for (final rune in value.runes) {
    final character = String.fromCharCode(rune);
    if (reserved.contains(character)) escaped.write(r'\');
    escaped.write(character);
  }
  return escaped.toString();
}
