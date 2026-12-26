import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/eval/http_response_extensions.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/cf_proxy_store.dart';
import 'package:mangayomi/services/http/cloudflare_challenge.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/services/http/webview_server.dart';
import 'package:mangayomi/utils/constant.dart';

import '../../models/manga.dart';
import '../interface.dart';
import 'models.dart';

/// Some Mihon sources return memo data without repeating the requested slug.
/// The memo enriches that address; storing it alone loses the work on refresh.
String resolveMihonDetailUrl(String requestedUrl, String? returnedUrl) {
  const memoMarker = '|mangayomi-memo|';
  final returned = returnedUrl?.trim() ?? '';
  if (returned.isEmpty) return requestedUrl;
  if (returned.startsWith(memoMarker)) {
    final base = requestedUrl.split(memoMarker).first;
    return base.isEmpty ? requestedUrl : '$base$returned';
  }
  return returned;
}

class MihonExtensionService implements ExtensionService {
  late String androidProxyServer;
  @override
  late Source source;
  late final InterceptedClient client = MClient.init();

  MihonExtensionService(this.source, this.androidProxyServer);

  @override
  void dispose() {}

  @override
  Map<String, String> getHeaders() {
    return source.headers != null && source.headers!.isNotEmpty
        ? (jsonDecode(source.headers!) as Map?)?.toMapStringString ?? {}
        : {};
  }

  @override
  bool get supportsLatest {
    return source.supportLatest ?? false;
  }

  @override
  String get sourceBaseUrl {
    return source.baseUrl!;
  }

  /// One page of the list the server's [method] gives.
  Future<MPages> _pages(
    String method,
    int page, {
    String search = '',
    List<dynamic>? filters,
  }) async {
    final name = source.itemType == ItemType.anime ? "Anime" : "Manga";
    final res = await _dalvik({
      "method": "$method$name",
      "page": max(1, page),
      "search": search,
      if (filters != null) "filterList": _convertFilters(filters),
      "preferences": getSourcePreferences(),
      "data": source.sourceCode,
      "lang": source.lang,
      "sourceId": source.id?.toString(),
    });
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final pages = MangaPages.fromJson(data, source.itemType);
    return MPages(
      list: pages.list
          .map(
            (e) => MManga(
              name: e.title,
              link: e.url,
              artist: e.artist,
              author: e.author,
              description: e.description,
              genre: e.genre,
              status: e.status,
              imageUrl: e.thumbnailUrl,
              chapters: [],
            ),
          )
          .toList(),
      hasNextPage: pages.hasNextPage,
    );
  }

  @override
  Future<MPages> getPopular(int page) => _pages("getPopular", page);

  @override
  Future<MPages> getLatestUpdates(int page) => _pages("getLatest", page);

  @override
  Future<MPages> search(String query, int page, List<dynamic> filters) =>
      _pages("getSearch", page, search: query, filters: filters);

  @override
  Future<MManga> getDetail(String url) async {
    final name = source.itemType == ItemType.anime ? "Anime" : "Manga";
    final res = await _dalvik({
      "method": "getDetails$name",
      if (source.itemType == ItemType.manga) "mangaData": {"url": url},
      if (source.itemType == ItemType.anime) "animeData": {"url": url},
      "preferences": getSourcePreferences(),
      "data": source.sourceCode,
      "lang": source.lang,
      "sourceId": source.id?.toString(),
    });
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final chapters = await getChapterList(url);
    return MManga(
      name: data['title'],
      link: resolveMihonDetailUrl(url, data['url'] as String?),
      artist: data['artist'],
      author: data['author'],
      description: data['description'],
      genre:
          (data['genre'] as String?)
              ?.split(',')
              .map((e) => e.toString())
              .toList() ??
          [],
      status: switch (data['status'] as int?) {
        1 => Status.ongoing,
        2 => Status.completed,
        4 => Status.publishingFinished,
        5 => Status.canceled,
        6 => Status.onHiatus,
        _ => Status.unknown,
      },
      imageUrl: data['thumbnail_url'],
      chapters: chapters,
    );
  }

  Future<List<MChapter>> getChapterList(String url) async {
    final res = await _dalvik({
      "method": source.itemType == ItemType.anime
          ? "getEpisodeList"
          : "getChapterList",
      if (source.itemType == ItemType.manga) "mangaData": {"url": url},
      if (source.itemType == ItemType.anime) "animeData": {"url": url},
      "preferences": getSourcePreferences(),
      "data": source.sourceCode,
      "lang": source.lang,
      "sourceId": source.id?.toString(),
    });
    final data = jsonDecode(res.body) as List;
    return data
        .map(
          (e) => MChapter(
            name: e['name'],
            url: e['url'],
            dateUpload: switch (e['date_upload']) {
              final int ms when ms > 0 => ms.toString(),
              _ => null,
            },
            scanlator: e['scanlator'],
          ),
        )
        .toList();
  }

  @override
  Future<List<PageUrl>> getPageList(String url) async {
    final res = await _dalvik({
      "method": "getPageList",
      "chapterData": {"url": url},
      "preferences": getSourcePreferences(),
      "data": source.sourceCode,
      "lang": source.lang,
      "sourceId": source.id?.toString(),
    });
    final data = jsonDecode(res.body) as List;
    return data
        .map(
          (e) => PageUrl(
            e['imageUrl'] as String? ?? '',
            headers: (e['headers'] as Map?)?.toMapStringString,
          ),
        )
        .toList();
  }

  @override
  Future<List<Danmaku>> getDanmaku(String url) async => const [];

  @override
  Future<List<Video>> getVideoList(String url) async {
    final res = await _dalvik({
      "method": "getVideoList",
      "episodeData": {"url": url},
      "preferences": getSourcePreferences(),
      "data": source.sourceCode,
      "lang": source.lang,
      "sourceId": source.id?.toString(),
    });
    final data = jsonDecode(res.body) as List;
    final videos = <Video>[];
    for (final e in data) {
      if (e is! Map) continue;
      final videoUrl = (e['videoUrl'] as String?)?.trim() ?? '';
      final rawUrl = (e['url'] as String?)?.trim() ?? '';
      final effectiveUrl = (videoUrl.isNotEmpty && videoUrl != 'null')
          ? videoUrl
          : rawUrl;
      if (effectiveUrl.isEmpty || effectiveUrl == 'null') continue;
      final originalUrl = (rawUrl.isNotEmpty && rawUrl != 'null')
          ? rawUrl
          : effectiveUrl;
      final rawQuality = (e['quality'] as String?)?.trim() ?? '';
      final rawTitle = (e['videoTitle'] as String?)?.trim() ?? '';
      final quality = rawQuality.isNotEmpty
          ? rawQuality
          : (rawTitle.isNotEmpty ? rawTitle : 'Default');

      final tempHeaders =
          e['headers']?['namesAndValues\$okhttp'] as List<dynamic>?;
      final Map<String, String> headers = {};
      if (tempHeaders != null) {
        for (var i = 0; i + 1 < tempHeaders.length; i += 2) {
          headers[tempHeaders[i].toString()] = tempHeaders[i + 1].toString();
        }
      } else if (e['headers'] is Map) {
        (e['headers'] as Map).forEach((k, v) {
          if (k != null && v != null && k != 'namesAndValues\$okhttp') {
            headers[k.toString()] = v.toString();
          }
        });
      }
      videos.add(
        Video(
          effectiveUrl,
          quality,
          originalUrl,
          headers: headers,
          audios:
              (e['audioTracks'] as List?)
                  ?.map(
                    (e) => Track(
                      file: e['file'] ?? e['url'],
                      label: e['label'] ?? e['lang'],
                    ),
                  )
                  .toList() ??
              [],
          subtitles:
              (e['subtitleTracks'] as List?)
                  ?.map(
                    (e) => Track(
                      file: e['file'] ?? e['url'],
                      label: e['label'] ?? e['lang'],
                    ),
                  )
                  .toList() ??
              [],
        ),
      );
    }
    return videos;
  }

  @override
  Future<String> getHtmlContent(String name, String url) async {
    return "";
  }

  @override
  Future<String> cleanHtmlContent(String html) async {
    return html;
  }

  @override
  FilterList getFilterList() {
    return source.getFilterList() ?? FilterList([]);
  }

  @override
  List<SourcePreference> getSourcePreferences() {
    if (source.preferenceList == null) {
      return [];
    }
    final data = jsonDecode(source.preferenceList!) as List;
    return data.map((e) => SourcePreference.fromJson(e)).toList();
  }

  List<dynamic> _convertFilters(List<dynamic> filters) {
    return filters.expand((e) sync* {
      if (e is TextFilter) {
        yield {"name": e.name, "stateString": e.state, "type": "TextFilter"};
      } else if (e is GroupFilter) {
        yield {
          "name": e.name,
          "stateList": e.state.expand((e) sync* {
            if (e is CheckBoxFilter) {
              yield {
                "name": e.name,
                "stateBoolean": e.state,
                "type": "CheckBoxFilter",
              };
            } else if (e is TriStateFilter) {
              yield {
                "name": e.name,
                "stateInt": e.state,
                "type": "TriStateFilter",
              };
            }
          }).toList(),
          "type": "GroupFilter",
        };
      } else if (e is SelectFilter) {
        yield {"name": e.name, "stateInt": e.state, "type": "SelectFilter"};
      } else if (e is SortFilter) {
        yield {
          "name": e.name,
          "stateSort": {"ascending": e.state.ascending, "index": e.state.index},
          "type": "SortFilter",
        };
      }
    }).toList();
  }

  Map<String, String> getCookie() {
    final rawUa = settingsRepository.current.userAgent?.trim();
    final base = source.baseUrl ?? '';
    final cookies = base.isEmpty
        ? const <String, String>{}
        : MClient.getCookiesPref(base);
    final cfProxyUrl = CfProxyStore.url.trim();
    return {
      ...cookies,
      'user-agent': agentFor(
        cookies[HttpHeaders.cookieHeader],
        set: (rawUa != null && rawUa.isNotEmpty) ? rawUa : defaultUserAgent,
        earnedBy: base.isEmpty ? null : MClient.cookieAgent(base),
      ),
      // The id below is a Dart hashCode the server cannot reproduce, so an extension
      // with several sources would always resolve to the same one.
      'source-base-url': ?source.baseUrl,
      // A server that can solve the challenge itself owns the request and its cookies.
      if (cfProxyUrl.isNotEmpty) 'cf-proxy-url': cfProxyUrl,
      // Where the server reaches this app's WebViews, and the secret it must
      // present: extension WebViews then run here as real WebViews.
      if (!Platform.isLinux && cfPort > 0) ...{
        'x-mangayomi-webview-port': cfPort.toString(),
        'x-mangayomi-webview-token': webviewBridgeToken,
      },
    };
  }

  /// Extension server requests skip [MClient]'s retry; legacy servers answer only a
  /// status, so the proxy retry is no proof that Cloudflare was the cause.
  Future<Response> _dalvik(Map<String, dynamic> body) async {
    var res = await _postDalvik(body);
    if (_isForbiddenResponse(res)) {
      final proxyUrl = CfProxyStore.url.trim();
      if (proxyUrl.isNotEmpty &&
          await solveWithCfProxy(proxyUrl, source.baseUrl!)) {
        // solveWithCfProxy persisted the clearance cookies + user-agent, and
        // getCookie() reads them back, so the retry carries them.
        res = await _postDalvik(body);
      } else if (!Platform.isLinux && cfPort > 0 && source.baseUrl != null) {
        try {
          final resolveRes = await client.post(
            Uri.parse('http://127.0.0.1:$cfPort/resolve_cf'),
            headers: webviewServerHeaders,
            body: jsonEncode({'url': source.baseUrl!}),
          );
          if (resolveRes.statusCode == 200) {
            final data = jsonDecode(resolveRes.body) as Map<String, dynamic>;
            if (data['result'] == true) {
              res = await _postDalvik(body);
            }
          }
        } catch (_) {}
      }
    }
    hasError(res);
    return res;
  }

  Future<Response> _postDalvik(Map<String, dynamic> body) async {
    if (!Platform.isLinux && cfPort == 0) {
      await webviewServer();
    }
    return client.post(
      Uri.parse("$androidProxyServer/dalvik"),
      body: jsonEncode(body),
      headers: getCookie(),
    );
  }

  bool _isForbiddenResponse(Response response) {
    try {
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> &&
          decoded['error'] != null &&
          decoded['code'] == 403;
    } catch (_) {
      // Not JSON: hasError() reports the malformed-response case itself.
      return false;
    }
  }
}

void hasError(Response response) {
  Map<String, dynamic>? decoded;
  try {
    final parsed = jsonDecode(response.body);
    if (parsed is Map<String, dynamic>) decoded = parsed;
  } catch (_) {
    // An empty or broken answer is the server's: say that, not what jsonDecode would.
    if (response.body.trim().isEmpty) {
      throw localizedMessage(
        (l10n) => l10n.extension_server_silent(response.statusCode),
      );
    }
    final what = localizedMessage(
      (l10n) => l10n.extension_server_unreadable(response.statusCode),
    );
    throw "$what: ${response.body}";
  }

  final errorMessage = decoded?['error'];
  final code = decoded?['code'];
  if (errorMessage != null && code != null) {
    throw "$errorMessage \n\n\nstatusCode: $code";
  }
}
