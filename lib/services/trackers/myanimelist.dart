import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mangayomi/services/external_browser.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/log/logger.dart';

import 'base_tracker.dart';
import 'expiring_oauth_tracker.dart';
import 'tracker_account.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/services/trackers/tracker_response.dart';
import 'package:mangayomi/utils/error_toast.dart';
part 'myanimelist.g.dart';

/// MAL's search, which returns each hit with everything a card shows.
Uri malSearchUri(String baseApiUrl, String query, bool isManga) {
  final item = isManga ? "manga" : "anime";
  return Uri.parse('$baseApiUrl/$item').replace(
    queryParameters: {
      // MAL refuses a longer query.
      'q': String.fromCharCodes(query.trim().runes.take(64)),
      'nsfw': 'true',
      'limit': '20',
      'fields': _malFields(isManga),
    },
  );
}

String _malFields(bool isManga) =>
    'id,title,synopsis,${isManga ? "num_chapters" : "num_episodes"},'
    'main_picture,status,media_type,start_date,mean';

TrackSearch _malTrackSearch(
  Map<String, dynamic> node,
  bool isManga,
  int syncId,
) {
  final item = isManga ? "manga" : "anime";
  String clean(String? s) => (s ?? '').replaceAll('_', ' ');
  return TrackSearch(
    mediaId: node["id"],
    summary: node["synopsis"] ?? "",
    totalChapter: node[isManga ? "num_chapters" : "num_episodes"],
    coverUrl:
        node["main_picture"]?["large"] ?? node["main_picture"]?["medium"] ?? "",
    title: node["title"],
    score: (node["mean"] as num?)?.toDouble(),
    startDate: node["start_date"] ?? "",
    publishingType: clean(node["media_type"].toString()),
    publishingStatus: clean(node["status"].toString()),
    trackingUrl: "https://myanimelist.net/$item/${node["id"]}",
    syncId: syncId,
  );
}

/// The shelf entries of a MAL list response.
List<TrackSearch> malSearchResults(
  Map<String, dynamic> res,
  bool isManga,
  int syncId,
) => [
  for (final e in (res['data'] as List? ?? const []))
    _malTrackSearch(e["node"] as Map<String, dynamic>, isManga, syncId),
];

@riverpod
class MyAnimeList extends _$MyAnimeList
    with ExpiringOAuthTracker
    implements BaseTracker {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  static const _baseOAuthUrl = 'https://myanimelist.net/v1/oauth2';
  static const _baseApiUrl = 'https://api.myanimelist.net/v2';
  String codeVerifier = "";
  static final _isDesktop = (Platform.isWindows || Platform.isLinux);
  static const _desktopClientId = '39e9be346b4e7dbcc59a98357e2f8472';
  static const _mobileClientId = '0c9100ccd443ddb441a319a881180f7f';
  final _clientId = _isDesktop ? _desktopClientId : _mobileClientId;

  String getFallbackClientId(String usedId) {
    return usedId == _desktopClientId ? _mobileClientId : _desktopClientId;
  }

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
        loginUrl,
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
      recordError(error, stack: stackTrace, source: 'myanimelist');
      return false;
    }
  }

  @override
  String get trackerName => "MyAnimeList";

  @override
  Future<OAuth?> refreshOAuth(OAuth oldOAuth) async {
    String primaryClientId = oldOAuth.clientId ?? _clientId;

    Future<OAuth?> tryRefresh(String cid) async {
      final response = await http.post(
        Uri.parse('$_baseOAuthUrl/token'),
        body: {
          'client_id': cid,
          'grant_type': 'refresh_token',
          'refresh_token': oldOAuth.refreshToken,
        },
      );
      // Rejected: retry with the other client, then sign out; any other failure
      // is temporary, and throws.
      if (response.statusCode == 400 || response.statusCode == 401) {
        return null;
      }
      if (response.statusCode != 200) {
        throw Exception('Token refresh: HTTP ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return buildExpiringOAuth(body, cid);
    }

    return await tryRefresh(primaryClientId) ??
        await tryRefresh(getFallbackClientId(primaryClientId));
  }

  void _saveOAuth(TrackerAccount user, OAuth oAuth) {
    widgetRef
        .read(tracksProvider(syncId: syncId).notifier)
        .login(
          TrackPreference(
            syncId: syncId,
            username: user.id,
            displayName: user.name,
            avatarUrl: user.avatarUrl,
            prefs: "",
            oAuth: jsonEncode(oAuth.toJson()),
          ),
        );
  }

  @override
  Future<List<TrackSearch>> search(String query, isManga) async {
    final accessToken = await getAccessToken();
    final result = await _makeGetRequest(
      malSearchUri(_baseApiUrl, query, isManga),
      accessToken,
    );
    final res = jsonDecode(result.body) as Map<String, dynamic>;
    // A novel is searched among the manga: only novels for one, none otherwise.
    final wantsNovel = itemType == ItemType.novel;
    return malSearchResults(
      res,
      isManga,
      syncId,
    ).where((e) => e.publishingType!.contains("novel") == wantsNovel).toList();
  }

  /// The average score of an entry, out of ten.
  Future<double?> meanOf(int id, bool isManga) async {
    final response = await _makeGetRequest(
      Uri.parse('$_baseApiUrl/${isManga ? 'manga' : 'anime'}/$id?fields=mean'),
      await getAccessToken(),
    );
    return (jsonDecode(response.body)['mean'] as num?)?.toDouble();
  }

  @override
  Future<List<TrackSearch>> fetchGeneralData({
    bool isManga = true,
    String rankingType = "airing",
  }) async {
    final accessToken = await getAccessToken();
    final item = isManga ? "manga" : "anime";
    final url = Uri.parse('$_baseApiUrl/$item/ranking').replace(
      queryParameters: {
        'ranking_type': rankingType,
        'limit': '15',
        'fields': _malFields(isManga),
      },
    );
    final result = await _makeGetRequest(url, accessToken);
    return malSearchResults(
      jsonDecode(result.body) as Map<String, dynamic>,
      isManga,
      syncId,
    );
  }

  @override
  Future<List<TrackSearch>> fetchUserData({bool isManga = true}) async {
    final accessToken = await getAccessToken();
    final item = isManga ? "mangalist" : "animelist";
    final currentStatus = isManga ? "reading" : "watching";
    final url = Uri.parse('$_baseApiUrl/users/@me/$item').replace(
      queryParameters: {
        'status': currentStatus,
        'nsfw': 'true',
        'sort': 'list_updated_at',
        'limit': '1000',
        'fields': '${_malFields(isManga)},list_status',
      },
    );
    final result = await _makeGetRequest(url, accessToken);
    final res = jsonDecode(result.body) as Map<String, dynamic>;
    final read = isManga ? "num_chapters_read" : "num_episodes_watched";
    return [
      for (final {'node': Map<String, dynamic> node, 'list_status': Map status}
          in res['data'] as List? ?? const [])
        _malTrackSearch(node, isManga, syncId)
          ..startedReadingDate = _parseDate(status["start_date"])
          ..finishedReadingDate = _parseDate(status["finish_date"])
          ..lastChapterRead = status[read]
          ..status = fromMyAnimeListStatus(status["status"], isManga).name,
    ];
  }

  String _convertToIsoDate(int? epochTime) {
    String date = "";
    try {
      date = DateFormat(
        "yyyy-MM-dd",
        "en_US",
      ).format(DateTime.fromMillisecondsSinceEpoch(epochTime!));
    } catch (_) {}
    return date;
  }

  String _codeVerifier() {
    final random = Random.secure();
    final values = List<int>.generate(200, (i) => random.nextInt(256));
    codeVerifier = base64UrlEncode(values).substring(0, 128);
    return codeVerifier;
  }

  String _authUrl() {
    _codeVerifier();
    return '$_baseOAuthUrl/authorize?client_id=$_clientId&code_challenge=$codeVerifier&response_type=code';
  }

  @override
  List<TrackStatus> statusList(bool isManga) => [
    isManga ? TrackStatus.reading : TrackStatus.watching,
    TrackStatus.completed,
    TrackStatus.onHold,
    TrackStatus.dropped,
    isManga ? TrackStatus.planToRead : TrackStatus.planToWatch,
    if (isManga) TrackStatus.reReading,
  ];

  String? toMyAnimeListStatus(TrackStatus status, bool isManga) {
    return switch (status) {
      TrackStatus.reading when isManga => "reading",
      TrackStatus.watching when !isManga => "watching",
      // MAL keeps a rewatch as completed, flagged is_rewatching.
      TrackStatus.reWatching when !isManga => "completed",
      TrackStatus.completed => "completed",
      TrackStatus.onHold => "on_hold",
      TrackStatus.dropped => "dropped",
      TrackStatus.planToRead when isManga => "plan_to_read",
      TrackStatus.planToWatch when !isManga => "plan_to_watch",
      _ => isManga ? "reading" : "plan_to_watch",
    };
  }

  TrackStatus fromMyAnimeListStatus(String status, bool isManga) {
    return switch (status) {
      "reading" when isManga => TrackStatus.reading,
      "watching" when !isManga => TrackStatus.watching,
      "completed" => TrackStatus.completed,
      "on_hold" => TrackStatus.onHold,
      "dropped" => TrackStatus.dropped,
      "plan_to_read" when isManga => TrackStatus.planToRead,
      "plan_to_watch" when !isManga => TrackStatus.planToWatch,
      _ => isManga ? TrackStatus.reading : TrackStatus.planToWatch,
    };
  }

  Future<dynamic> _getOAuth(String code) async {
    final params = {
      'client_id': _clientId,
      'code': code,
      'code_verifier': codeVerifier,
      'grant_type': 'authorization_code',
    };
    final response = await http.post(
      Uri.parse('$_baseOAuthUrl/token'),
      body: params,
    );
    return jsonDecode(response.body);
  }

  Future<TrackerAccount> _getUserName(String accessToken) async {
    final response = await _makeGetRequest(
      Uri.parse('$_baseApiUrl/users/@me'),
      accessToken,
    );
    return malAccount(jsonDecode(response.body) as Map<String, dynamic>);
  }

  @override
  Future<Track?> findLibItem(Track track, bool isManga) async {
    final type = isManga ? "manga" : "anime";
    final contentUnit = isManga ? 'num_chapters' : 'num_episodes';
    final accessToken = await getAccessToken();
    final uri = Uri.parse('$_baseApiUrl/$type/${track.mediaId}').replace(
      queryParameters: {
        'fields': '$contentUnit,my_list_status{start_date,finish_date}',
      },
    );
    final response = await _makeGetRequest(uri, accessToken);
    final mJson = jsonDecode(response.body);
    track.totalChapter = mJson[contentUnit] ?? 0;
    track.trackingUrl = 'https://myanimelist.net/$type/${track.mediaId}';
    // Looking it up never adds it: it may have been removed on the site.
    if (mJson['my_list_status'] == null) return null;
    return _parseItem(mJson["my_list_status"], track, isManga);
  }

  Track _parseItem(Map<String, dynamic> mJson, Track track, bool isManga) {
    bool isRepeating =
        mJson[isManga ? "is_rereading" : "is_rewatching"] ?? false;
    track.status = isRepeating
        ? (isManga ? TrackStatus.reReading : TrackStatus.reWatching)
        : fromMyAnimeListStatus(mJson["status"], isManga);
    track.lastChapterRead = int.parse(
      mJson[isManga ? "num_chapters_read" : "num_episodes_watched"].toString(),
    );
    track.score = int.parse(mJson["score"].toString());
    track.startedReadingDate = _parseDate(mJson["start_date"]);
    track.finishedReadingDate = _parseDate(mJson["finish_date"]);
    return track;
  }

  /// None for a date with only a year or a month, which MAL allows.
  int? _parseDate(String? isoDate) =>
      DateTime.tryParse(isoDate ?? '')?.millisecondsSinceEpoch;

  @override
  Future<Track> update(
    Track track,
    bool isManga, {
    Track? before,
    bool rated = false,
  }) async {
    final accessToken = await getAccessToken();
    final formBody = {
      'status':
          (toMyAnimeListStatus(track.status, isManga) ??
                  (isManga ? 'reading' : 'watching'))
              .toString(),
      isManga ? 'is_rereading' : 'is_rewatching':
          (track.status ==
                  (isManga ? TrackStatus.reReading : TrackStatus.reWatching))
              .toString(),
      if ((track.score ?? 0) != (before?.score ?? 0))
        'score': '${track.score ?? 0}',
      isManga ? 'num_chapters_read' : 'num_watched_episodes': track
          .lastChapterRead
          .toString(),
      if ((track.startedReadingDate ?? 0) > 0 &&
          track.startedReadingDate != before?.startedReadingDate)
        'start_date': _convertToIsoDate(track.startedReadingDate),
      if ((track.finishedReadingDate ?? 0) > 0 &&
          track.finishedReadingDate != before?.finishedReadingDate)
        'finish_date': _convertToIsoDate(track.finishedReadingDate),
    };
    final request = Request(
      'PUT',
      Uri.parse(
        '$_baseApiUrl/${isManga ? "manga" : "anime"}'
        '/${track.mediaId}/my_list_status',
      ),
    );
    request.bodyFields = formBody;
    request.headers.addAll({'Authorization': 'Bearer $accessToken'});
    final response = await http.send(request);
    final bodyStr = await response.stream.bytesToString();
    if (response.statusCode != 200) {
      AppLogger.log(
        "MAL update failed (${response.statusCode}): $bodyStr",
        logLevel: LogLevel.error,
      );
      throw TrackerHttpException(
        "MAL update: HTTP ${response.statusCode}",
        response.statusCode,
      );
    }
    final mJson = jsonDecode(bodyStr);
    return _parseItem(mJson, track, isManga);
  }

  @override
  Future<void> remove(Track track, bool isManga) async {
    final response = await http.delete(
      Uri.parse(
        '$_baseApiUrl/${isManga ? "manga" : "anime"}'
        '/${track.mediaId}/my_list_status',
      ),
      headers: {'Authorization': 'Bearer ${await getAccessToken()}'},
    );
    // 404 is an entry that was not there.
    if (response.statusCode != 404) {
      ensureTrackerUpdateAccepted(trackerName, response);
    }
  }

  Future<Response> _makeGetRequest(Uri url, String accessToken) async {
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    ensureTrackerAnswered(trackerName, response);
    return response;
  }

  @override
  String displayScore(int score) {
    throw UnimplementedError();
  }

  @override
  (int, int) getScoreValue() {
    throw UnimplementedError();
  }

  @override
  Future<bool> checkRefresh() async {
    try {
      await getAccessToken();
      AppLogger.log("Refreshed MAL token!");
      return true;
    } catch (e) {
      AppLogger.log("Failed to refresh MAL token:", logLevel: LogLevel.error);
      AppLogger.log(e.toString(), logLevel: LogLevel.error);
      return false;
    }
  }
}
