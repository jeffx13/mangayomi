import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';

import 'dart:convert';

import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/services/http/m_client.dart';

import 'base_tracker.dart';
import 'expiring_oauth_tracker.dart';
import 'tracker_account.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/services/trackers/tracker_response.dart';
import 'package:mangayomi/utils/error_toast.dart';
part 'kitsu.g.dart';

/// The media a library entry points to, from its `relationships`.
int? kitsuMediaId(Map<String, dynamic> entry, String type) {
  final id = entry['relationships']?[type]?['data']?['id'];
  return id == null ? null : int.tryParse(id.toString());
}

/// A response's `included` media by id: Kitsu dedupes and reorders them, so
/// they do not line up with `data`.
Map<int, Map<String, dynamic>> kitsuIncludedById(Map<String, dynamic> body) => {
  for (final e in (body['included'] as List? ?? const []))
    ?int.tryParse(e['id'].toString()): e['attributes'] as Map<String, dynamic>,
};

@riverpod
class Kitsu extends _$Kitsu with ExpiringOAuthTracker implements BaseTracker {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  final String _clientId =
      'dd031b32d2f56c990b1425efe6c42ad847e7fe3ab46bf1299f05ecd856bdb7dd';
  final String _clientSecret =
      '54d7307928f63414defd96399fc31ba847961ceaecef3a5fd93144e960c0e151';
  final String _baseUrl = 'https://kitsu.app/api/edge/';
  final String _loginUrl = 'https://kitsu.app/api/oauth/token';
  final String _algoliaKeyUrl =
      'https://kitsu.app/api/edge/algolia-keys/media/';
  final String _algoliaUrl =
      'https://AWQO5J657S-dsn.algolia.net/1/indexes/production_media/query/';
  final String _algoliaAppId = 'AWQO5J657S';
  String _algoliaFilter(bool isManga) =>
      '&facetFilters=%5B%22kind%3A${isManga ? 'manga' : 'anime'}%22%5D'
      '&attributesToRetrieve=%5B%22synopsis%22%2C%22canonicalTitle%22%2C%22'
      '${isManga ? 'chapter' : 'episode'}Count%22%2C%22posterImage%22%2C%22'
      'startDate%22%2C%22subtype%22%2C%22endDate%22%2C%20%22id%22%5D';

  String _mediaUrl(String type, int id) => 'https://kitsu.app/$type/$id';

  @override
  void build({
    required int syncId,
    ItemType? itemType,
    required dynamic widgetRef,
  }) {}

  /// True when signed in, false when Kitsu rejected the credentials, null
  /// for any other failure.
  Future<bool?> login(String username, String password) async {
    try {
      final request = MultipartRequest('POST', Uri.parse(_loginUrl));
      request.fields.addAll({
        'username': username,
        'password': password,
        'grant_type': 'password',
        'client_id': _clientId,
        'client_secret': _clientSecret,
      });
      final response = await request.send();
      if (response.statusCode != 200) {
        return response.statusCode == 400 || response.statusCode == 401
            ? false
            : null;
      }
      final res = jsonDecode(
        await response.stream.bytesToString(),
      ) as Map<String, dynamic>;
      final aKOAuth = OAuth.fromJson(res)
        ..expiresIn = DateTime.now()
            .add(Duration(seconds: res['expires_in']))
            .millisecondsSinceEpoch;
      final currentUser = await _getCurrentUser(aKOAuth.accessToken!);
      widgetRef
          .read(tracksProvider(syncId: syncId).notifier)
          .login(
            TrackPreference(
              username: currentUser.$1.id,
              displayName: currentUser.$1.name,
              avatarUrl: currentUser.$1.avatarUrl,
              syncId: syncId,
              prefs: jsonEncode({"ratingSystem": currentUser.$2}),
              oAuth: jsonEncode(aKOAuth.toJson()),
            ),
          );

      return true;
    } catch (e, stackTrace) {
      recordError(e, stack: stackTrace, source: 'kitsu');
      return null;
    }
  }

  @override
  Future<Track> update(
    Track track,
    bool isManga, {
    Track? before,
    bool rated = false,
  }) async {
    final isNew = track.libraryId == null;
    final String? userId = isNew ? _getUserId() : null;
    final type = isManga ? 'manga' : 'anime';
    final url = Uri.parse(
      '${_baseUrl}library-entries${isNew ? "" : "/${track.libraryId}"}',
    );
    final headers = {
      "Content-Type": "application/vnd.api+json",
      'Authorization': 'Bearer ${await getAccessToken()}',
    };
    bool changed(int? value, int? was) =>
        isNew ? (value ?? 0) > 0 : value != was;
    final payload = jsonEncode({
      "data": {
        "type": "libraryEntries",
        if (!isNew) "id": track.libraryId,
        "attributes": {
          "status": toKitsuStatus(track.status, isManga),
          "progress": track.lastChapterRead,
          if (changed(track.score, before?.score))
            "ratingTwenty": _toKitsuScore(track.score ?? 0),
          if (changed(track.startedReadingDate, before?.startedReadingDate))
            "startedAt": _convertDate(track.startedReadingDate ?? 0),
          if (changed(track.finishedReadingDate, before?.finishedReadingDate))
            "finishedAt": _convertDate(track.finishedReadingDate ?? 0),
        },
        if (isNew)
          "relationships": {
            'user': {
              'data': {'id': userId, 'type': 'users'},
            },
            'media': {
              'data': {'id': track.mediaId, 'type': type},
            },
          },
      },
    });
    if (isNew) {
      final response = await http.post(url, headers: headers, body: payload);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw TrackerHttpException(
          'Kitsu add: HTTP ${response.statusCode}',
          response.statusCode,
        );
      }
      final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
      track.libraryId = int.parse(jsonData['data']['id']);
    } else {
      final response = await http.patch(url, headers: headers, body: payload);
      if (response.statusCode != 200) {
        throw TrackerHttpException(
          'Kitsu update: HTTP ${response.statusCode}',
          response.statusCode,
        );
      }
    }
    return track;
  }

  @override
  Future<void> remove(Track track, bool isManga) async {
    final response = await http.delete(
      Uri.parse('${_baseUrl}library-entries/${track.libraryId}'),
      headers: {
        "Content-Type": "application/vnd.api+json",
        'Authorization': 'Bearer ${await getAccessToken()}',
      },
    );
    if (response.statusCode != 404) {
      ensureTrackerUpdateAccepted(trackerName, response);
    }
  }

  @override
  Future<List<TrackSearch>> search(String search, bool isManga) async {
    final accessToken = await getAccessToken();

    final url = Uri.parse(_algoliaKeyUrl);
    final algoliaKeyResponse = await _makeGetRequest(url, accessToken);
    final key = json.decode(algoliaKeyResponse.body)["media"]["key"];
    final response = await http.post(
      Uri.parse(_algoliaUrl),
      headers: {
        "Content-Type": "application/json",
        "X-Algolia-Application-Id": _algoliaAppId,
        "X-Algolia-API-Key": key,
      },
      body: json.encode({
        'params':
            'query=${Uri.encodeComponent(search)}${_algoliaFilter(isManga)}',
      }),
    );
    ensureTrackerAnswered(trackerName, response);
    final data = json.decode(utf8.decode(response.bodyBytes));

    // A novel is searched among the manga: only novels for one, none otherwise.
    final wantsNovel = itemType == ItemType.novel;
    final entries = List<Map<String, dynamic>>.from(data['hits'])
        .where((element) => (element["subtype"] == "novel") == wantsNovel)
        .toList();
    final totalChapter = isManga ? "chapterCount" : "episodeCount";
    return entries
        .map(
          (jsonRes) => TrackSearch(
            libraryId: jsonRes['id'],
            syncId: syncId,
            trackingUrl: _mediaUrl(isManga ? 'manga' : 'anime', jsonRes['id']),
            mediaId: jsonRes['id'],
            summary: jsonRes['synopsis'] ?? "",
            totalChapter: (jsonRes[totalChapter] ?? 0),
            coverUrl: jsonRes['posterImage']?['original'] ?? "",
            title: jsonRes['canonicalTitle'],
            startDate: "",
            publishingType: (jsonRes["subtype"] ?? ""),
            score: kitsuRatingOutOfTen(jsonRes['averageRating']),
          ),
        )
        .toList();
  }

  @override
  Future<List<TrackSearch>> fetchGeneralData({
    bool isManga = true,
    String rankingType = "popularityRank",
  }) async {
    final response = await http.get(
      Uri.parse("$_baseUrl${isManga ? "manga" : "anime"}?sort=$rankingType"),
    );
    ensureTrackerAnswered(trackerName, response);
    final data = json.decode(utf8.decode(response.bodyBytes));

    final entries = List<Map<String, dynamic>>.from(data['data'])
        .where((element) => element["attributes"]["subtype"] != "novel")
        .toList();
    final totalChapter = isManga ? "chapterCount" : "episodeCount";
    return entries.map((jsonRes) {
      final mediaId = jsonRes['id'] is String
          ? int.parse(jsonRes['id'])
          : jsonRes['id'];
      final attributes = jsonRes['attributes'];
      return TrackSearch(
        libraryId: mediaId,
        syncId: syncId,
        trackingUrl: _mediaUrl(isManga ? 'manga' : 'anime', mediaId),
        mediaId: mediaId,
        summary: attributes['synopsis'] ?? "",
        totalChapter: (attributes[totalChapter] ?? 0),
        coverUrl: attributes['posterImage']?['original'] ?? "",
        title: attributes['canonicalTitle'],
        startDate: "",
        score: kitsuRatingOutOfTen(attributes['averageRating']),
        publishingType: (attributes['subtype'] ?? ""),
      );
    }).toList();
  }

  @override
  Future<List<TrackSearch>> fetchUserData({bool isManga = true}) async {
    final type = isManga ? "manga" : "anime";
    final userId = _getUserId();
    final accessToken = await getAccessToken();
    final totalChapter = type == 'manga' ? "chapterCount" : "episodeCount";
    final List<TrackSearch> result = [];
    Uri? next = Uri.parse("${_baseUrl}library-entries").replace(
      queryParameters: {
        'filter[user_id]': userId,
        'filter[kind]': type,
        'filter[status]': "current",
        'page[limit]': "100",
        'sort': "-progressed_at",
        'include': type,
      },
    );
    while (next != null) {
      final response = await _makeGetRequest(next, accessToken);
      final data = json.decode(utf8.decode(response.bodyBytes));
      final includedById = kitsuIncludedById(data);
      for (final obj in data['data'] as List) {
        final attributes = obj["attributes"];
        final mediaId = kitsuMediaId(obj, type);
        final included = includedById[mediaId];
        if (mediaId == null || included == null) continue;
        result.add(
          TrackSearch(
            libraryId: int.parse(obj["id"]),
            mediaId: mediaId,
            syncId: syncId,
            trackingUrl: _mediaUrl(type, mediaId),
            summary: included['synopsis'] ?? "",
            totalChapter: included[totalChapter] ?? 0,
            coverUrl: included['posterImage']?['original'] ?? "",
            title: included['canonicalTitle'],
            startDate: "",
            publishingType: (included["subtype"] ?? ""),
            score: kitsuRatingOutOfTen(included['averageRating']),
            status: getKitsuTrackStatus(attributes["status"], type).name,
            lastChapterRead: attributes["progress"],
            startedReadingDate: _parseDate(attributes["startedAt"]),
            finishedReadingDate: _parseDate(attributes["finishedAt"]),
          ),
        );
      }
      final link = data['links']?['next'];
      next = link is String ? Uri.tryParse(link) : null;
    }
    return result;
  }

  @override
  Future<Track?> findLibItem(Track track, bool isManga) async {
    final type = isManga ? "manga" : "anime";
    final userId = _getUserId();
    final accessToken = await getAccessToken();

    final url = Uri.parse(
      '${_baseUrl}library-entries?filter[${type}_id]=${track.mediaId}&filter[user_id]=$userId&include=$type',
    );
    final response = await _makeGetRequest(url, accessToken);
    final entry = parseTrackResponse(response, track, type);
    if (entry == null) {
      final media = await _makeGetRequest(
        Uri.parse('$_baseUrl$type/${track.mediaId}'),
        accessToken,
      );
      final count = isManga ? 'chapterCount' : 'episodeCount';
      final data = jsonDecode(utf8.decode(media.bodyBytes))['data'];
      track.totalChapter = data?['attributes']?[count] as int? ?? 0;
    }
    return entry;
  }

  Future<Response> _makeGetRequest(Uri url, String accessToken) async {
    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        'Authorization': 'Bearer $accessToken',
      },
    );
    ensureTrackerAnswered(trackerName, response);
    return response;
  }

  Track? parseTrackResponse(Response response, Track track, String type) {
    final jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

    final List<dynamic> data = jsonResponse['data'];

    if (data.isEmpty) return null;

    final obj = data[0];
    final attributes = obj["attributes"];
    final mediaId = kitsuMediaId(obj, type);
    final included = kitsuIncludedById(jsonResponse)[mediaId];
    // An entry that can't be read is not the same as none.
    if (mediaId == null || included == null) {
      throw const FormatException('Kitsu: entry without its media');
    }
    final totalChapter = type == 'manga' ? "chapterCount" : "episodeCount";
    return track
      ..mediaId = mediaId
      ..libraryId = int.parse(obj["id"])
      ..syncId = syncId
      ..trackingUrl = _mediaUrl(type, mediaId)
      ..totalChapter = included[totalChapter] ?? 0
      ..status = getKitsuTrackStatus(attributes["status"], type)
      ..score = ((attributes["ratingTwenty"] ?? 0) / 2).toInt()
      ..title = included["canonicalTitle"]
      ..lastChapterRead = attributes["progress"]
      ..startedReadingDate = _parseDate(attributes["startedAt"])
      ..finishedReadingDate = _parseDate(attributes["finishedAt"]);
  }

  /// The id is what requests need, so the name is returned beside it.
  Future<(TrackerAccount, String)> _getCurrentUser(String accessToken) async {
    final url = Uri.parse('${_baseUrl}users?filter[self]=true');
    Response response = await _makeGetRequest(url, accessToken);
    final data =
        json.decode(utf8.decode(response.bodyBytes))['data'][0]
            as Map<String, dynamic>;
    return (
      kitsuAccount(data),
      (data['attributes'] as Map<String, dynamic>)['ratingSystem'].toString(),
    );
  }

  @override
  String get trackerName => "Kitsu";

  @override
  Future<OAuth?> refreshOAuth(OAuth expired) async {
    final response = await http.post(
      Uri.parse(_loginUrl),
      body: {
        'grant_type': 'refresh_token',
        'refresh_token': expired.refreshToken ?? '',
        'client_id': _clientId,
        'client_secret': _clientSecret,
      },
    );
    if (response.statusCode == 400 || response.statusCode == 401) return null;
    if (response.statusCode != 200) {
      throw Exception('Token refresh: HTTP ${response.statusCode}');
    }
    return buildExpiringOAuth(
      jsonDecode(response.body) as Map<String, dynamic>,
      _clientId,
    );
  }

  String _getUserId() {
    final track = widgetRef.read(tracksProvider(syncId: syncId));
    return track!.username!;
  }

  TrackStatus getKitsuTrackStatus(String status, String type) {
    return switch (status) {
      "current" => type == "manga" ? TrackStatus.reading : TrackStatus.watching,
      "completed" => TrackStatus.completed,
      "on_hold" => TrackStatus.onHold,
      "dropped" => TrackStatus.dropped,
      _ => type == "manga" ? TrackStatus.planToRead : TrackStatus.planToWatch,
    };
  }

  @override
  List<TrackStatus> statusList(bool isManga) => [
    isManga ? TrackStatus.reading : TrackStatus.watching,
    TrackStatus.completed,
    TrackStatus.onHold,
    TrackStatus.dropped,
    isManga ? TrackStatus.planToRead : TrackStatus.planToWatch,
  ];

  String? toKitsuStatus(TrackStatus status, bool isManga) {
    return switch (status) {
      TrackStatus.reading when isManga => "current",
      TrackStatus.watching when !isManga => "current",
      TrackStatus.completed => "completed",
      TrackStatus.onHold => "on_hold",
      TrackStatus.dropped => "dropped",
      _ => "planned",
    };
  }

  String? _convertDate(int dateValue) {
    if (dateValue == 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(dateValue)
        .toUtc()
        .toIso8601String();
  }

  int _parseDate(String? date) {
    if (date == null) return 0;
    return DateTime.parse(date).millisecondsSinceEpoch;
  }

  String? _toKitsuScore(int score) {
    return score > 0 ? (score * 2).toString() : null;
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
      return true;
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'kitsu');
      return false;
    }
  }
}

/// Kitsu's 0-100 average rating (a string or a number) on a 0-10 scale.
double? kitsuRatingOutOfTen(Object? rating) {
  final value = rating is String ? double.tryParse(rating) : rating;
  return value is num ? value / 10 : null;
}
