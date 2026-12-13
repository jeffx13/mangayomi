import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mangayomi/services/external_browser.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/discovery/trakt_discovery.dart';
import 'package:mangayomi/utils/log/logger.dart';

import 'base_tracker.dart';
import 'expiring_oauth_tracker.dart';
import 'tracker_cover.dart';
import 'tracker_response.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/utils/error_toast.dart';
part 'trakt_tv.g.dart';

/// How many distinct episodes a /sync/history response lists.
int traktWatchedEpisodes(List history) => history
    .where((e) => e["type"] == "episode")
    .map((e) => e["episode"]?["ids"]?["trakt"])
    .whereType<int>()
    .toSet()
    .length;

/// The season/episode payload for absolute episodes `from + 1` through [to],
/// given each season's episode count (the whole run is season 1 when none).
/// Trakt keeps every play, so only episodes the account lacks are sent.
List<Map<String, dynamic>> traktSeasonPayload(
  int from,
  int to,
  List<(int, int)> seasons,
  String watchedAt,
) {
  final result = <Map<String, dynamic>>[];
  var before = 0;
  for (final (seasonNum, epCount) in seasons.isEmpty ? [(1, to)] : seasons) {
    final first = max(from, before);
    final last = min(to, before + epCount);
    if (last > first) {
      result.add({
        'number': seasonNum,
        'episodes': [
          for (var i = first + 1; i <= last; i++)
            {'watched_at': watchedAt, 'number': i - before},
        ],
      });
    }
    before += epCount;
    if (before >= to) break;
  }
  return result;
}

@riverpod
class TraktTv extends _$TraktTv
    with ExpiringOAuthTracker
    implements BaseTracker {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  static const _baseOAuthUrl = 'https://api.trakt.tv/oauth';
  static const _baseApiUrl = 'https://api.trakt.tv';
  static final _isDesktop = (Platform.isWindows || Platform.isLinux);
  static final _redirectUri = _isDesktop
      ? 'http://localhost:43824'
      : 'mangayomi://';
  static const _clientId = traktClientId;
  static const _clientSecret =
      'b512565ad92d4179290de257b6e435d03ee47b2e4371b3bd918081beb6121734';

  @override
  void build({
    required int syncId,
    required ItemType? itemType,
    required dynamic widgetRef,
  }) {}

  Future<bool?> login() async {
    final callbackUrlScheme = _isDesktop
        ? 'http://localhost:43824'
        : 'mangayomi';
    final loginUrl = _authUrl();

    try {
      final uri = await ExternalBrowser.openOAuth(
        "$loginUrl&redirect_uri=$_redirectUri",
        port: 43824,
        callbackUrlScheme: callbackUrlScheme,
      );
      final code = uri?.queryParameters['code'];
      if (code == null) return null;

      final oAuthData = await _getOAuth(code);
      final oAuth = buildExpiringOAuth(oAuthData, _clientId);
      final username = await _getUserName(oAuth.accessToken!);
      _saveOAuth(username, oAuth);

      return true;
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'trakt_tv');
      return false;
    }
  }

  @override
  Future<List<TrackSearch>> fetchGeneralData({
    bool isManga = true,
    String rankingType = "trending",
  }) async {
    /// isManga <> isMovie
    final type = isManga ? "movies" : "shows";
    final accessToken = await getAccessToken();
    final url = Uri.parse('$_baseApiUrl/$type/$rankingType').replace(
      queryParameters: {
        'extended': 'full,images',
        'clientId': _clientId,
        'limit': '15',
      },
    );
    final result = await _makeGetRequest(url, accessToken);
    final data = jsonDecode(result.body) as List?;
    return data?.map((e) {
          final type = isManga ? "movie" : "show";
          final typeName = type == 'movie' ? 'movies' : 'shows';
          return TrackSearch(
            mediaId: e['ids']?['trakt'] ?? e[type]?['ids']?['trakt'],
            summary: e['overview'] ?? e[type]?['overview'] ?? '',
            totalChapter:
                e['aired_episodes'] ?? e[type]?['aired_episodes'] ?? 1,
            coverUrl: traktCoverUrl(e, type),
            title: e['title'] ?? e[type]?['title'] ?? '',
            score: double.tryParse(
              (e["rating"] ?? e[type]?["rating"] as num?)
                      ?.toDouble()
                      .toStringAsFixed(2) ??
                  "",
            ),
            startDate: e["first_aired"] ?? e[type]?["first_aired"] ?? "",
            publishingType: type,
            publishingStatus: e["status"] ?? e[type]["status"],
            trackingUrl:
                "https://trakt.tv/$typeName/${e['ids']?['slug'] ?? e[type]?['ids']?['slug']}",
            syncId: syncId,
          );
        }).toList() ??
        [];
  }

  @override
  Future<List<TrackSearch>> fetchUserData({bool isManga = true}) async {
    // NOTE: In Trakt, isManga=true maps to "movies" and isManga=false to "shows".
    // This follows the existing convention in the Trakt tracker implementation.
    final type = isManga ? "movies" : "shows";
    final accessToken = await getAccessToken();

    // Fetch watched items only
    final watchedUrl = Uri.parse('$_baseApiUrl/sync/watched/$type')
        .replace(queryParameters: {"extended": "full,images"});
    final watchedResult = await _makeGetRequest(watchedUrl, accessToken);
    final watchedData = (jsonDecode(watchedResult.body) as List?) ?? [];

    return _parseTraktItems(watchedData);
  }

  // Watchlist backlog fetching
  Future<List<TrackSearch>> fetchWatchlistData({bool isManga = true}) async {
    // NOTE: isManga=true maps to "movies", isManga=false to "shows" (Trakt convention).
    final type = isManga ? "movies" : "shows";
    final accessToken = await getAccessToken();

    // Fetch watchlist items only
    final watchlistUrl = Uri.parse('$_baseApiUrl/sync/watchlist/$type')
        .replace(queryParameters: {"extended": "full,images"});
    final watchlistResult = await _makeGetRequest(watchlistUrl, accessToken);
    final watchlistData = (jsonDecode(watchlistResult.body) as List?) ?? [];

    return _parseTraktItems(watchlistData);
  }

  // Shared parser helper that identifies items by inspecting JSON keys ('movie' vs 'show')
  List<TrackSearch> _parseTraktItems(List items) {
    final Set<int> seenMediaIds = {};
    final List<TrackSearch> resultList = [];

    for (final e in items) {
      final itemType = e['movie'] != null ? "movie" : "show";
      final typeName = itemType == 'movie' ? 'movies' : 'shows';
      final mediaId = e[itemType]?['ids']?['trakt'] as int?;
      if (mediaId == null || seenMediaIds.contains(mediaId)) continue;
      seenMediaIds.add(mediaId);

      resultList.add(
        TrackSearch(
          mediaId: mediaId,
          summary: e[itemType]?['overview'] ?? '',
          totalChapter: e[itemType]?['aired_episodes'] ?? 1,
          coverUrl: traktCoverUrl(e, itemType),
          title: e[itemType]['title'] ?? '',
          score: double.tryParse(
            (e[itemType]?["rating"] as num?)?.toDouble().toStringAsFixed(2) ??
                "",
          ),
          startDate: e[itemType]?["first_aired"] ?? "",
          publishingType: itemType,
          publishingStatus: e[itemType]["status"],
          trackingUrl:
              "https://trakt.tv/$typeName/${e[itemType]?['ids']?['slug']}",
          syncId: syncId,
        ),
      );
    }
    return resultList;
  }

  @override
  Future<Track?> findLibItem(Track track, bool isManga) async {
    final accessToken = await getAccessToken();
    final isMovie =
        track.trackingUrl?.replaceAll("https://trakt.tv/", "").split("/")[0] ==
        "movies";
    final type = isMovie ? "movies" : "shows";

    // Check history first
    final historyResult = await _makeGetRequest(
      _historyUri(type, track.mediaId!),
      accessToken,
    );
    final historyData = jsonDecode(historyResult.body) as List?;

    if (historyData?.isNotEmpty ?? false) {
      final data = historyData!;
      if (isMovie) {
        track.lastChapterRead = 1;
        track.status = TrackStatus.completed;
      } else {
        track.lastChapterRead = traktWatchedEpisodes(data);
        if ((track.totalChapter ?? 0) > 0 &&
            (track.lastChapterRead ?? 0) >= (track.totalChapter ?? 0)) {
          track.status = TrackStatus.completed;
        } else {
          track.status = TrackStatus.watching;
        }
      }
      track.finishedReadingDate = DateTime.tryParse(
        data.firstOrNull?["watched_at"] ?? "",
      )?.millisecondsSinceEpoch;
      return track;
    }

    // Check watchlist if not in history
    try {
      final watchlistUrl = Uri.parse('$_baseApiUrl/sync/watchlist/$type')
          .replace(queryParameters: {"extended": "full"});
      final watchlistResult = await _makeGetRequest(watchlistUrl, accessToken);
      final watchlistData = jsonDecode(watchlistResult.body) as List?;

      final inWatchlist =
          watchlistData?.any((e) {
            final item = e[isMovie ? 'movie' : 'show'];
            return item?['ids']?['trakt'] == track.mediaId;
          }) ??
          false;

      if (inWatchlist) {
        track.status = TrackStatus.planToWatch;
        track.lastChapterRead = 0;
        return track;
      }
    } catch (_) {}

    // Not in history or watchlist - default to plan to watch without modifying remote
    track.status = TrackStatus.planToWatch;
    track.lastChapterRead = 0;
    return track;
  }

  Uri _historyUri(String type, int mediaId) =>
      Uri.parse('$_baseApiUrl/sync/history/$type/$mediaId').replace(
        queryParameters: {"extended": "full", "page": "1", "limit": "3000"},
      );

  @override
  Future<List<TrackSearch>> search(String query, bool isManga) async {
    final accessToken = await getAccessToken();
    final url = Uri.parse('$_baseApiUrl/search/movie,show').replace(
      queryParameters: {
        'query': query,
        'extended': 'full,images',
        'clientId': _clientId,
        'limit': '15',
      },
    );
    final result = await _makeGetRequest(url, accessToken);
    final data = jsonDecode(result.body) as List?;
    return data?.map((e) {
          final type = e['type'];
          final typeName = e['type'] == 'movie' ? 'movies' : 'shows';
          return TrackSearch(
            mediaId: e[type]?['ids']?['trakt'],
            summary: e[type]?['overview'] ?? '',
            totalChapter: e[type]?['aired_episodes'] ?? 1,
            coverUrl: traktCoverUrl(e, type),
            title: e[type]['title'] ?? '',
            score: double.tryParse(
              (e["rating"] ?? e[type]?["rating"] as num?)
                      ?.toDouble()
                      .toStringAsFixed(2) ??
                  "",
            ),
            startDate: e[type]?["first_aired"] ?? "",
            publishingType: type,
            publishingStatus: e[type]["status"],
            trackingUrl:
                "https://trakt.tv/$typeName/${e[type]?['ids']?['slug']}",
            syncId: syncId,
          );
        }).toList() ??
        [];
  }

  @override
  List<TrackStatus> statusList(bool isManga) => [
    TrackStatus.watching,
    TrackStatus.completed,
    TrackStatus.planToWatch,
  ];

  @override
  Future<Track> update(Track track, bool isManga) async {
    final accessToken = await getAccessToken();
    final isMovie =
        track.trackingUrl?.replaceAll("https://trakt.tv/", "").split("/")[0] ==
        "movies";

    // planToWatch goes to the watchlist.
    if (track.status == TrackStatus.planToWatch) {
      final watchlistUrl = Uri.parse("$_baseApiUrl/sync/watchlist")
          .replace(queryParameters: {'clientId': _clientId});
      final watchlistBody = isMovie
          ? {
              'movies': [
                {
                  'ids': {'trakt': track.mediaId},
                },
              ],
            }
          : {
              'shows': [
                {
                  'ids': {'trakt': track.mediaId},
                },
              ],
            };
      await _makePostRequest(watchlistUrl, accessToken, watchlistBody);
    } else {
      // watching and completed go to the history.
      // Completed with a known total counts every episode, otherwise the ones read.
      final lastRead = track.lastChapterRead ?? 0;
      final episodesCount =
          track.status == TrackStatus.completed && (track.totalChapter ?? 0) > 0
          ? track.totalChapter!
          : lastRead;

      // Trakt rejects an empty episode list, so there is nothing to send.
      if (!isMovie && episodesCount <= 0) return track;

      List<Map<String, dynamic>> seasonPayload = [];
      if (!isMovie) {
        final historyResult = await _makeGetRequest(
          _historyUri("shows", track.mediaId!),
          accessToken,
        );
        if (historyResult.statusCode != 200) {
          throw TrackerHttpException(
            'Trakt history: HTTP ${historyResult.statusCode}',
            historyResult.statusCode,
          );
        }
        final watched = traktWatchedEpisodes(
          jsonDecode(historyResult.body) as List,
        );
        if (episodesCount > watched) {
          seasonPayload = traktSeasonPayload(
            watched,
            episodesCount,
            await _getSeasonStructure(track.mediaId!, accessToken),
            DateTime.timestamp().toIso8601String(),
          );
        }
      }

      if (isMovie || seasonPayload.isNotEmpty) {
        final historyUrl = Uri.parse(
          "$_baseApiUrl/sync/history",
        ).replace(queryParameters: {'extended': 'full', 'clientId': _clientId});

        final historyBody = isMovie
            ? {
                'movies': [
                  {
                    'watched_at': DateTime.timestamp().toIso8601String(),
                    'ids': {'trakt': track.mediaId},
                  },
                ],
              }
            : {
                'shows': [
                  {
                    'ids': {'trakt': track.mediaId},
                    'seasons': seasonPayload,
                  },
                ],
              };
        await _makePostRequest(historyUrl, accessToken, historyBody);
      }
    }

    // 3. Sync rating if user set a score (1-10)
    if (track.score != null && track.score! > 0) {
      try {
        final ratingsUrl = Uri.parse("$_baseApiUrl/sync/ratings")
            .replace(queryParameters: {'clientId': _clientId});
        final ratingsBody = isMovie
            ? {
                'movies': [
                  {
                    'rating': track.score,
                    'ids': {'trakt': track.mediaId},
                  },
                ],
              }
            : {
                'shows': [
                  {
                    'rating': track.score,
                    'ids': {'trakt': track.mediaId},
                  },
                ],
              };
        await _makePostRequest(ratingsUrl, accessToken, ratingsBody);
      } catch (e) {
        AppLogger.log("Trakt sync rating error: $e");
      }
    }

    return track;
  }

  /// Returns a list of (seasonNumber, episodeCount) pairs, excluding season 0 (specials).
  /// e.g. [(1, 26), (2, 11), (3, 24)]
  Future<List<(int, int)>> _getSeasonStructure(
    int mediaId,
    String accessToken,
  ) async {
    try {
      final url = Uri.parse('$_baseApiUrl/shows/$mediaId/seasons')
          .replace(queryParameters: {'extended': 'episodes'});
      final result = await _makeGetRequest(url, accessToken);
      final data = jsonDecode(result.body) as List?;
      if (data == null) return [];

      return data
          .where((s) => (s['number'] as int? ?? 0) > 0) // season 0 is specials
          .map((s) {
            final seasonNum = s['number'] as int;
            final episodes = (s['episodes'] as List?)?.length ?? 0;
            return (seasonNum, episodes);
          })
          .where((s) => s.$2 > 0) // seasons without episodes
          .toList();
    } catch (e) {
      AppLogger.log("Trakt getSeasonStructure error: $e");
      return [];
    }
  }

  @override
  String get trackerName => "Trakt.tv";

  @override
  Future<OAuth?> refreshOAuth(OAuth oldOAuth) async {
    final cid = oldOAuth.clientId ?? _clientId;
    final params = {
      'refresh_token': oldOAuth.refreshToken,
      'client_id': cid,
      'client_secret': _clientSecret,
      'redirect_uri': _redirectUri,
      'grant_type': 'refresh_token',
    };
    final response = await http.post(
      Uri.parse('$_baseOAuthUrl/token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(params),
    );
    // Rejected: sign out; any other failure is temporary, and throws.
    if (response.statusCode == 400 || response.statusCode == 401) {
      return null;
    }
    if (response.statusCode != 200) {
      throw Exception('Token refresh: HTTP ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return buildExpiringOAuth(body, cid);
  }

  void _saveOAuth(String username, OAuth oAuth) {
    widgetRef
        .read(tracksProvider(syncId: syncId).notifier)
        .login(
          TrackPreference(
            syncId: syncId,
            username: username,
            prefs: "",
            oAuth: jsonEncode(oAuth.toJson()),
          ),
        );
  }

  Future<String> _getUserName(String accessToken) async {
    final response = await _makeGetRequest(
      Uri.parse('$_baseApiUrl/users/settings'),
      accessToken,
    );
    return "${jsonDecode(response.body)['user']['username']}";
  }

  String _authUrl() {
    return '$_baseOAuthUrl/authorize?client_id=$_clientId&response_type=code';
  }

  Future<dynamic> _getOAuth(String code) async {
    final params = {
      'code': code,
      'client_id': _clientId,
      'client_secret': _clientSecret,
      'redirect_uri': _redirectUri,
      'grant_type': 'authorization_code',
    };
    final response = await http.post(
      Uri.parse('$_baseOAuthUrl/token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(params),
    );
    return jsonDecode(response.body);
  }

  Future<Response> _makeGetRequest(Uri url, String accessToken) async {
    return await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'trakt-api-key': _clientId,
        'trakt-api-version': "2",
        'Content-Type': 'application/json',
      },
    );
  }

  Future<Response> _makePostRequest(
    Uri url,
    String accessToken,
    Object? body,
  ) async {
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'trakt-api-key': _clientId,
        'trakt-api-version': "2",
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
    ensureTrackerUpdateAccepted('Trakt', response);
    return response;
  }

  @override
  String displayScore(int score) {
    return score.toString();
  }

  @override
  (int, int) getScoreValue() {
    return (10, 1);
  }

  @override
  Future<bool> checkRefresh() async {
    try {
      await getAccessToken();
      AppLogger.log("Refreshed Trakt.tv token!");
      return true;
    } catch (e) {
      AppLogger.log(
        "Failed to refresh Trakt.tv token:",
        logLevel: LogLevel.error,
      );
      AppLogger.log(e.toString(), logLevel: LogLevel.error);
      return false;
    } finally {
      widgetRef
          .read(tracksProvider(syncId: syncId).notifier)
          .setRefreshing(false);
    }
  }
}
