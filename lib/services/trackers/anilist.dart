import 'dart:io';

import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/repositories/track_repository.dart';

import 'dart:convert';

import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';

import 'anilist_values.dart';
import 'base_tracker.dart';
import 'tracker_account.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/services/trackers/tracker_response.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
part 'anilist.g.dart';

@riverpod
class Anilist extends _$Anilist implements BaseTracker {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  static final _isDesktop = Platform.isWindows || Platform.isLinux;
  final String _clientId = _isDesktop ? '13587' : '13588';
  static const String _baseApiUrl = "https://graphql.anilist.co/";
  final String _redirectUri = _isDesktop
      ? 'http://localhost:43824/success?code=1337'
      : 'mangayomi://success?code=1337';
  final String _clientSecret = _isDesktop
      ? 'tJA13cAR2tCCXrJCwwvmwEDbWRoIaahFiJTXToHd'
      : 'G2fFUiGtgFd60D0lCkhgGKvMmrCfDmZXADQIzWXr';

  @override
  void build({
    required int syncId,
    ItemType? itemType,
    required dynamic widgetRef,
  }) {}

  Future<bool?> login() async {
    final callbackUrlScheme = _isDesktop
        ? 'http://localhost:43824'
        : 'mangayomi';
    final loginUrl =
        'https://anilist.co/api/v2/oauth/authorize?client_id=$_clientId'
        '&redirect_uri=$_redirectUri&response_type=code';

    try {
      final uri = await ExternalBrowser.openOAuth(
        loginUrl,
        port: 43824,
        callbackUrlScheme: callbackUrlScheme,
      );
      final code = uri?.queryParameters['code'];
      if (code == null) return null;
      final response = await http.post(
        Uri.parse('https://anilist.co/api/v2/oauth/token'),
        body: {
          'grant_type': 'authorization_code',
          'client_id': _clientId,
          'client_secret': _clientSecret,
          'redirect_uri': _redirectUri,
          'code': code,
        },
      );
      final res = jsonDecode(response.body) as Map<String, dynamic>;
      final aLOAuth = OAuth.fromJson(res)
        ..expiresIn = DateTime.now()
            .add(Duration(seconds: res['expires_in']))
            .millisecondsSinceEpoch;
      final currenUser = await _getCurrentUser(aLOAuth.accessToken!);
      widgetRef
          .read(tracksProvider(syncId: syncId).notifier)
          .login(
            TrackPreference(
              syncId: syncId,
              username: currenUser.$1.id,
              displayName: currenUser.$1.name,
              avatarUrl: currenUser.$1.avatarUrl,
              prefs: jsonEncode({"scoreFormat": currenUser.$2}),
              oAuth: jsonEncode(aLOAuth.toJson()),
            ),
          );

      return true;
    } catch (e, stackTrace) {
      recordError(e, stack: stackTrace, source: 'anilist');
      return false;
    }
  }

  @override
  Future<Track> update(
    Track track,
    bool isManga, {
    Track? before,
    bool rated = false,
  }) async {
    await updateAll([(track: track, before: before)], isManga);
    return track;
  }

  /// [update] for several entries, in one request.
  Future<void> updateAll(
    List<({Track track, Track? before})> entries,
    bool isManga,
  ) async {
    if (entries.isEmpty) return;
    const save = 'SaveMediaListEntry';
    String nameOf(int i) => i == 0 ? save : 'e$i';
    final declared = <String>[], calls = <String>[];
    final vars = <String, Object?>{};
    for (final (i, (:track, :before)) in entries.indexed) {
      final isNew = track.libraryId == null;
      // AniList keeps what an update leaves out.
      bool changed(int? value, int? was) =>
          isNew ? (value ?? 0) > 0 : value != was;
      final given = [
        if (isNew)
          ('mediaId', 'Int!', track.mediaId)
        else
          ('id', 'Int!', track.libraryId),
        ('progress', 'Int!', track.lastChapterRead),
        ('status', 'MediaListStatus', anilistStatusOf(track.status, isManga)),
        if (changed(track.score, before?.score))
          ('scoreRaw', 'Int', track.score ?? 0),
        if (changed(track.startedReadingDate, before?.startedReadingDate))
          (
            'startedAt',
            'FuzzyDateInput',
            anilistFuzzyDate(track.startedReadingDate),
          ),
        if (changed(track.finishedReadingDate, before?.finishedReadingDate))
          (
            'completedAt',
            'FuzzyDateInput',
            anilistFuzzyDate(track.finishedReadingDate),
          ),
      ];
      final n = i == 0 ? '' : '$i';
      for (final (name, type, value) in given) {
        declared.add('\$$name$n: $type');
        vars['$name$n'] = value;
      }
      final args = [for (final (name, _, _) in given) '$name: \$$name$n'];
      calls.add('${nameOf(i)}: $save(${args.join(', ')}) { id }');
    }

    final data = await _executeGraphQL(
      'mutation(${declared.join(', ')}) { ${calls.join(' ')} }',
      vars,
      needs: [for (var i = 0; i < entries.length; i++) nameOf(i)],
    );
    for (final (i, (:track, before: _)) in entries.indexed) {
      track.libraryId = data[nameOf(i)]['id'] as int;
    }
  }

  @override
  Future<void> remove(Track track, bool isManga) async {
    final data = await _executeGraphQL(
      r'mutation($id: Int) { DeleteMediaListEntry(id: $id) { deleted } }',
      {'id': track.libraryId},
      needs: ['DeleteMediaListEntry'],
    );
    if (data['DeleteMediaListEntry']['deleted'] != true) {
      throw Exception('AniList: entry not removed');
    }
  }

  @override
  Future<List<TrackSearch>> search(String search, bool isManga) async {
    final type = isManga ? "MANGA" : "ANIME";
    // A novel is searched among the manga: only novels for one, none otherwise.
    final format = itemType == ItemType.novel ? "format_in" : "format_not_in";
    final query =
        '''
    query Search(\$query: String) {
      Page(perPage: 50) {
        media(search: \$query, type: $type, $format: [NOVEL]) {
          ${_mediaFields(isManga)}
        }
      }
    }
    ''';

    final vars = {"query": search};

    final data = await _executeGraphQL(query, vars);

    final entries = List<Map<String, dynamic>>.from(
      data['Page']['media'] as List,
    );
    return entries
        .map((jsonRes) => _mediaToTrackSearch(jsonRes, isManga))
        .toList();
  }

  static const _entryFields = '''
    id
    status
    scoreRaw: score(format: POINT_100)
    progress
    startedAt { year month day }
    completedAt { year month day }''';

  @override
  Future<Track?> findLibItem(Track track, bool isManga) async {
    final userId = int.parse(
      widgetRef.read(tracksProvider(syncId: syncId))!.username!,
    );
    final type = isManga ? "MANGA" : "ANIME";
    final typeVar = isManga ? "manga_id" : "anime_id";
    final contentUnit = isManga ? "chapters" : "episodes";

    final query =
        '''
    query(\$id: Int!, \$$typeVar: Int!) {
      Page {
        mediaList(userId: \$id, type: $type, mediaId: \$$typeVar) {
          $_entryFields
          media {
            id
            title { romaji english native }
            synonyms
            $contentUnit
          }
        }
      }
      Media(id: \$$typeVar) { $contentUnit }
    }
    ''';

    final vars = {"id": userId, typeVar: track.mediaId};

    final data = await _executeGraphQL(query, vars);
    final entries = List<Map<String, dynamic>>.from(
      data['Page']['mediaList'] as List,
    );
    if (entries.isEmpty) {
      track.totalChapter = data['Media']?[contentUnit] as int? ?? 0;
      return null;
    }

    return _asListed(track, entries.first, isManga);
  }

  /// [findLibItem] for up to 50 anime, in one question.
  Future<List<Track?>> findLibItems(List<Track> tracks) async {
    final data = await _executeGraphQL(
      '''
    query(\$id: Int!, \$ids: [Int]) {
      Page(perPage: 50) {
        mediaList(userId: \$id, type: ANIME, mediaId_in: \$ids) {
          $_entryFields
          media { id title { romaji english native } synonyms episodes }
        }
      }
      all: Page(perPage: 50) { media(id_in: \$ids) { id episodes } }
    }
    ''',
      {
        "id": int.parse(
          widgetRef.read(tracksProvider(syncId: syncId))!.username!,
        ),
        "ids": [for (final track in tracks) track.mediaId],
      },
      needs: ['Page', 'all'],
    );
    final held = {
      for (final entry
          in (data['Page']['mediaList'] as List).cast<Map<String, dynamic>>())
        entry['media']['id']: entry,
    };
    final episodes = {
      for (final media in (data['all']['media'] as List).cast<Map>())
        media['id']: media['episodes'] as int?,
    };
    return [
      for (final track in tracks)
        if (held[track.mediaId] case final entry?)
          _asListed(track, entry, false)
        else
          () {
            track.totalChapter = episodes[track.mediaId] ?? 0;
            return null;
          }(),
    ];
  }

  Track _asListed(Track track, Map<String, dynamic> jsonRes, bool isManga) {
    final contentUnit = isManga ? "chapters" : "episodes";
    return track
      ..libraryId = jsonRes['id'] as int
      ..syncId = syncId
      ..mediaId = jsonRes['media']['id'] as int
      ..trackingUrl = _mediaUrl(isManga, jsonRes['media']['id'] as int)
      ..status = trackStatusOfAnilist(jsonRes['status'], isManga)
      ..title = DiscoveryMedia.fromJson(jsonRes['media']).title
      ..score = jsonRes['scoreRaw'] as int?
      ..lastChapterRead = jsonRes['progress'] as int? ?? 0
      ..startedReadingDate = parseAnilistDate(jsonRes, 'startedAt')
      ..finishedReadingDate = parseAnilistDate(jsonRes, 'completedAt')
      ..totalChapter = jsonRes['media'][contentUnit] as int? ?? 0;
  }

  @override
  Future<List<TrackSearch>> fetchGeneralData({
    bool isManga = true,
    String rankingType =
        "status: NOT_YET_RELEASED, sort: [POPULARITY_DESC, TRENDING_DESC]",
  }) async {
    final type = isManga ? "MANGA" : "ANIME";
    final query =
        '''
    query {
      Page(perPage: 50) {
        media(type: $type, format_not_in: [NOVEL], $rankingType) {
          ${_mediaFields(isManga)}
        }
      }
    }
    ''';

    final Map<String, dynamic> vars = {};

    final data = await _executeGraphQL(query, vars);

    final entries = List<Map<String, dynamic>>.from(
      data['Page']['media'] as List,
    );
    return entries
        .map((jsonRes) => _mediaToTrackSearch(jsonRes, isManga))
        .toList();
  }

  String _mediaUrl(bool isManga, int id) =>
      'https://anilist.co/${isManga ? 'manga' : 'anime'}/$id';

  static String _mediaFields(bool isManga) =>
      '''
id
idMal
title { romaji english native }
synonyms
coverImage { large }
format
status
${isManga ? 'chapters' : 'episodes nextAiringEpisode { episode }'}
description
startDate { year }
averageScore
''';

  /// What [_mediaFields] brought, as a search result.
  TrackSearch _mediaToTrackSearch(Map<String, dynamic> json, bool isManga) {
    final media = DiscoveryMedia.fromJson(json);
    final next = json['nextAiringEpisode']?['episode'] as int?;
    return TrackSearch(
      libraryId: media.id,
      syncId: syncId,
      trackingUrl: _mediaUrl(isManga, media.id),
      mediaId: media.id,
      summary: media.description?.htmlToPlainText() ?? '',
      totalChapter: (isManga ? media.chapters : media.episodes) ?? 0,
      coverUrl: media.coverImage ?? '',
      title: media.title,
      originalTitle: media.native,
      names: [?media.english, ?media.romaji, ?media.native, ...media.synonyms],
      startDate: '${media.startYear ?? ''}',
      format: media.format,
      malId: media.idMal,
      publishingStatus: media.status,
      aired: next == null ? null : next - 1,
      score: anilistAverageOutOfTen(media.averageScore),
    );
  }

  @override
  Future<List<TrackSearch>> fetchUserData({bool isManga = true}) async {
    return _fetchMediaList(status: "CURRENT", isManga: isManga);
  }

  Future<List<TrackSearch>> fetchPlanningData({bool isManga = true}) async {
    return _fetchMediaList(status: "PLANNING", isManga: isManga);
  }

  Future<List<TrackSearch>> _fetchMediaList({
    required String status,
    bool isManga = true,
  }) async {
    final userId = int.parse(
      widgetRef.read(tracksProvider(syncId: syncId))!.username!,
    );
    final type = isManga ? "MANGA" : "ANIME";

    final query =
        '''
    query(\$id: Int!, \$page: Int!) {
      Page(page: \$page, perPage: 50) {
        pageInfo { hasNextPage }
        mediaList(userId: \$id, type: $type, status: $status, sort: UPDATED_TIME_DESC) {
          id
          status
          scoreRaw: score(format: POINT_100)
          progress
          startedAt { year month day }
          completedAt { year month day }
          media {
            ${_mediaFields(isManga)}
          }
        }
      }
    }
    ''';

    final entries = <Map<String, dynamic>>[];
    for (var page = 1, more = true; more; page++) {
      final data = await _executeGraphQL(query, {"id": userId, "page": page});
      entries.addAll(
        List<Map<String, dynamic>>.from(data['Page']['mediaList'] as List),
      );
      more = data['Page']['pageInfo']['hasNextPage'] == true;
    }
    return [
      for (final json in entries)
        _mediaToTrackSearch(json['media'], isManga)
          ..libraryId = json['id'] as int
          ..status = trackStatusOfAnilist(json['status'], isManga).name
          ..lastChapterRead = json['progress'] as int? ?? 0
          ..startedReadingDate = parseAnilistDate(json, 'startedAt')
          ..finishedReadingDate = parseAnilistDate(json, 'completedAt'),
    ];
  }

  /// The answer's data; one that lacks any of [needs] is a refusal in AniList's
  /// words, as one without any data is.
  Future<Map<String, dynamic>> _executeGraphQL(
    String document,
    Map<String, dynamic> variables, {
    List<String> needs = const [],
  }) async {
    // Not asked while AniList is known to be refusing, as for discovery.
    final known = ServiceAvailability.outage(DiscoveryService.anilist);
    if (known != null) throw known;

    final token = await _getAccessToken();
    final response = await askAnilist(
      () => http.post(
        Uri.parse(_baseApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'query': document, 'variables': variables}),
      ),
    );
    if (response.statusCode == 429) {
      // Not marked down: a rate limit passes by itself.
      throw Exception('AniList rate limited (429): please wait a moment.');
    }

    Map<String, dynamic>? decoded;
    try {
      final parsed = jsonDecode(response.body);
      if (parsed is Map<String, dynamic>) decoded = parsed;
    } catch (_) {
      decoded = null;
    }

    // A refusal has no `data`, and would otherwise die as a null cast.
    final refusal = anilistRefusal(response.statusCode, decoded);
    if (refusal != null) {
      throw ServiceAvailability.markDown(DiscoveryService.anilist, refusal);
    }

    final data = decoded?['data'];
    if (data is! Map<String, dynamic> ||
        needs.any((name) => data[name] == null)) {
      final message = anilistErrorMessage(decoded);
      final signedOut =
          response.statusCode == 401 ||
          (message?.toLowerCase().contains('invalid token') ?? false);
      if (signedOut) await _signOutRejectedToken();
      throw TrackerHttpException(
        message == null
            ? 'AniList returned no data: HTTP ${response.statusCode}'
            : 'AniList: $message',
        // Its 400 for a token it rejects is no refusal of what was sent.
        signedOut ? 401 : response.statusCode,
      );
    }
    ServiceAvailability.markUp(DiscoveryService.anilist);
    return data;
  }

  /// Both id and name: queries parse the id, chiaki.site wants the name.
  Future<(TrackerAccount, String)> _getCurrentUser(String accessToken) async {
    const query = '''
    query User {
      Viewer {
        id
        name
        avatar {
          large
        }
        mediaListOptions {
          scoreFormat
        }
      }
    }
    ''';

    final body = {"query": query};

    final response = await askAnilist(
      () => http.post(
        Uri.parse(_baseApiUrl),
        headers: {
          "Content-Type": "application/json",
          'Authorization': 'Bearer $accessToken',
        },
        body: json.encode(body),
      ),
    );
    final data = json.decode(response.body);

    final viewer = data['data']['Viewer'] as Map<String, dynamic>;
    return (
      anilistAccount(viewer),
      viewer['mediaListOptions']['scoreFormat'].toString(),
    );
  }

  Future<void> _signOutRejectedToken() async {
    final out = widgetRef
        .read(tracksProvider(syncId: syncId).notifier)
        .logout();
    botToast(localizedMessage((l10n) => l10n.tracker_token_expired("AniList")));
    await out;
  }

  Future<String> _getAccessToken() async {
    final track = widgetRef.read(tracksProvider(syncId: syncId));
    final mALOAuth = OAuth.fromJson(
      jsonDecode(track!.oAuth!) as Map<String, dynamic>,
    );
    final expiresIn = DateTime.fromMillisecondsSinceEpoch(mALOAuth.expiresIn!);
    if (DateTime.now().isAfter(expiresIn)) {
      await _signOutRejectedToken();
      throw Exception(
        localizedMessage((l10n) => l10n.tracker_token_expired("AniList")),
      );
    }
    return mALOAuth.accessToken!;
  }

  @override
  List<TrackStatus> statusList(bool isManga) => [
    isManga ? TrackStatus.reading : TrackStatus.watching,
    TrackStatus.completed,
    TrackStatus.onHold,
    TrackStatus.dropped,
    isManga ? TrackStatus.planToRead : TrackStatus.planToWatch,
    isManga ? TrackStatus.reReading : TrackStatus.reWatching,
  ];

  String get _scoreFormat => jsonDecode(
    trackRepository.getPreferenceById(syncId)!.prefs!,
  )['scoreFormat'];

  @override
  String displayScore(int score) => anilistScoreText(score, _scoreFormat);

  @override
  (int, int) getScoreValue() => anilistScoreRange(_scoreFormat);

  @override
  Future<bool> checkRefresh() async => true;
}
