import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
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

/// An episode by its season and its number there.
typedef TraktEpisode = (int season, int number);

/// The distinct episodes a /sync/history response lists, in their order.
/// Specials are left out, as they are of the season layout and the aired total.
List<TraktEpisode> traktWatchedEpisodes(List history) => {
  for (final e in history)
    if (e
        case {
          'type': 'episode',
          'episode': {'season': final int season, 'number': final int number},
        }
        when season != 0)
      (season, number),
}.sorted((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);

/// Every episode a /shows/{id}/seasons response lists, in its order, specials
/// left out.
List<TraktEpisode> traktEpisodes(List seasons) => [
  for (final season in seasons)
    if (season case {'number': final int number, 'episodes': final List all}
        when number > 0)
      for (final episode in all)
        if (episode case {'number': final int at}) (number, at),
];

/// Those of the first [count] episodes of a show, of which [all] is the list,
/// that come after as many as are [watched] and are not among them.
Iterable<TraktEpisode> traktUnwatched(
  int count,
  List<TraktEpisode> watched,
  List<TraktEpisode> all,
) => (all.isEmpty ? [for (var i = 1; i <= count; i++) (1, i)] : all)
    .take(count)
    .skip(watched.length)
    .where((episode) => !watched.contains(episode));

/// [episodes] as Trakt takes them, watched at [watchedAt]; without it they are
/// only named, to be taken back.
List<Map<String, dynamic>> traktSeasonPayload(
  Iterable<TraktEpisode> episodes, [
  String? watchedAt,
]) => [
  for (final MapEntry(key: season, value: list) in groupBy(
    episodes,
    (e) => e.$1,
  ).entries)
    {
      'number': season,
      'episodes': [
        for (final (_, number) in list)
          {'watched_at': ?watchedAt, 'number': number},
      ],
    },
];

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
    // "Manga" is films to Trakt, anime is shows.
    final type = isManga ? "movies" : "shows";
    final accessToken = await getAccessToken();

    final watchedUrl = Uri.parse('$_baseApiUrl/sync/watched/$type')
        .replace(queryParameters: {"extended": "full,images"});
    final watchedResult = await _makeGetRequest(watchedUrl, accessToken);
    final watchedData = (jsonDecode(watchedResult.body) as List?) ?? [];

    return _parseTraktItems(watchedData);
  }

  Future<List<TrackSearch>> fetchWatchlistData({bool isManga = true}) async {
    final type = isManga ? "movies" : "shows";
    final accessToken = await getAccessToken();

    final watchlistUrl = Uri.parse('$_baseApiUrl/sync/watchlist/$type')
        .replace(queryParameters: {"extended": "full,images"});
    final watchlistResult = await _makeGetRequest(watchlistUrl, accessToken);
    final watchlistData = (jsonDecode(watchlistResult.body) as List?) ?? [];

    return _parseTraktItems(watchlistData);
  }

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
    final isMovie = _isMovie(track);
    final type = isMovie ? "movies" : "shows";
    if (!isMovie) {
      track.totalChapter = await _showLength(track.mediaId!, accessToken);
    }

    final data = await _history(type, track.mediaId!, accessToken);
    if (data.isNotEmpty) {
      if (isMovie) {
        track.lastChapterRead = 1;
        track.status = TrackStatus.completed;
      } else {
        track.lastChapterRead = traktWatchedEpisodes(data).length;
        if ((track.totalChapter ?? 0) > 0 &&
            (track.lastChapterRead ?? 0) >= (track.totalChapter ?? 0)) {
          track.status = TrackStatus.completed;
        } else {
          track.status = TrackStatus.watching;
        }
      }
      // Trakt keeps no finish date: the last play stands for one once finished.
      track.finishedReadingDate = track.status == TrackStatus.completed
          ? DateTime.tryParse(data.firstOrNull?["watched_at"] ?? "")
                ?.millisecondsSinceEpoch
          : 0;
      return track;
    }

    // A look-up that fails throws: it is not the same as not being there.
    final watchlist = await _makeGetRequest(
      Uri.parse('$_baseApiUrl/sync/watchlist/$type')
          .replace(queryParameters: {"extended": "full"}),
      accessToken,
    );
    final waiting = (jsonDecode(watchlist.body) as List).any(
      (e) => e[isMovie ? 'movie' : 'show']?['ids']?['trakt'] == track.mediaId,
    );
    if (!waiting) return null;
    track.status = TrackStatus.planToWatch;
    track.lastChapterRead = 0;
    return track;
  }

  /// The episodes of a show that is over, and 0 (unknown) while more may come:
  /// with the aired ones as its total, catching up completed it for good.
  Future<int> _showLength(int mediaId, String accessToken) async {
    final result = await _makeGetRequest(
      Uri.parse('$_baseApiUrl/shows/$mediaId?extended=full'),
      accessToken,
    );
    final show = jsonDecode(result.body) as Map<String, dynamic>;
    return const ['ended', 'canceled'].contains(show['status'])
        ? show['aired_episodes'] as int? ?? 0
        : 0;
  }

  bool _isMovie(Track track) =>
      track.trackingUrl?.startsWith('https://trakt.tv/movies/') ?? false;

  /// The account's plays of a movie or of a show's episodes, newest first.
  Future<List> _history(String type, int mediaId, String accessToken) async {
    final result = await _makeGetRequest(
      Uri.parse('$_baseApiUrl/sync/history/$type/$mediaId').replace(
        queryParameters: {"extended": "full", "page": "1", "limit": "3000"},
      ),
      accessToken,
    );
    return jsonDecode(result.body) as List? ?? const [];
  }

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
  Future<Track> update(
    Track track,
    bool isManga, {
    Track? before,
    bool rated = false,
  }) async {
    final accessToken = await getAccessToken();
    final isMovie = _isMovie(track);
    Future<void> send(String list, [Map<String, Object> more = const {}]) =>
        _makePostRequest(
          Uri.parse('$_baseApiUrl/sync/$list')
              .replace(queryParameters: {'clientId': _clientId}),
          accessToken,
          {
            isMovie ? 'movies' : 'shows': [
              {
                'ids': {'trakt': track.mediaId},
                ...more,
              },
            ],
          },
        );
    final now = DateTime.timestamp().toIso8601String();
    final total = track.totalChapter ?? 0;
    final count = track.status == TrackStatus.completed && total > 0
        ? total
        : track.lastChapterRead ?? 0;
    // Set back on the card: Trakt keeps the plays until they are taken out.
    final lowered = !isMovie && count < (before?.lastChapterRead ?? 0);
    final planned = track.status == TrackStatus.planToWatch;

    if (lowered || !isMovie && !planned && count > 0) {
      final watched = traktWatchedEpisodes(
        await _history('shows', track.mediaId!, accessToken),
      );
      // An empty list is rejected, and another play of an episode counted.
      if (lowered && count < watched.length) {
        await send('history/remove', {
          'seasons': traktSeasonPayload(watched.skip(count)),
        });
      } else if (!lowered && count > watched.length) {
        final seasons = await _makeGetRequest(
          Uri.parse('$_baseApiUrl/shows/${track.mediaId}/seasons')
              .replace(queryParameters: {'extended': 'episodes'}),
          accessToken,
        );
        final missing = traktUnwatched(
          count,
          watched,
          traktEpisodes(jsonDecode(seasons.body) as List),
        );
        if (missing.isNotEmpty) {
          await send('history', {'seasons': traktSeasonPayload(missing, now)});
        }
      }
    }

    if (planned) {
      await send('watchlist');
    } else if (isMovie) {
      // Trakt would count another play of a movie it has already.
      final plays = await _history('movies', track.mediaId!, accessToken);
      if (plays.isEmpty) await send('history', {'watched_at': now});
    }

    final score = track.score ?? 0;
    // The history doesn't tell the rating there.
    if (rated || before == null && score > 0) {
      await send(score > 0 ? 'ratings' : 'ratings/remove', {
        if (score > 0) 'rating': score,
      });
    }
    return track;
  }

  @override
  Future<void> remove(Track track, bool isManga) async {
    final accessToken = await getAccessToken();
    for (final list in const ['history', 'watchlist', 'ratings']) {
      await _makePostRequest(
        Uri.parse('$_baseApiUrl/sync/$list/remove'),
        accessToken,
        {
          _isMovie(track) ? 'movies' : 'shows': [
            {
              'ids': {'trakt': track.mediaId},
            },
          ],
        },
      );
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
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'trakt-api-key': _clientId,
        'trakt-api-version': "2",
        'Content-Type': 'application/json',
      },
    );
    ensureTrackerAnswered(trackerName, response);
    return response;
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
    }
  }
}
