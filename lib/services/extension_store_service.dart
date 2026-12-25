import 'dart:convert';

import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/services/extension_index/aidoku_index.dart';
import 'package:mangayomi/services/extension_index/index_bytes.dart';
import 'package:mangayomi/services/extension_index/listing.dart';
import 'package:mangayomi/services/extension_index/mihon_index.dart';
import 'package:mangayomi/services/extension_index/source_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/error_toast.dart';

export 'package:mangayomi/services/extension_index/listing.dart'
    show ExtensionStoreFetchResult;

class ExtensionStoreService {
  /// Reads the index at [indexUrl], in any of the formats. Throws rather than read
  /// as empty, which would withdraw every source of the repository.
  static Future<ExtensionStoreFetchResult> fetchStore(
    String indexUrl,
    InterceptedClient client,
  ) async {
    final bytes = await fetchIndexBytes(client, indexUrl);
    Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      json = null;
    }
    return switch (json) {
      final List<dynamic> list => _parseList(indexUrl, list, client),
      final Map<String, dynamic> map => _parseObject(indexUrl, map, client),
      _ => parseProtobufStore(indexUrl, bytes, client),
    };
  }

  /// The index [url] redirects to, when it has sources to give.
  static Future<ExtensionStoreFetchResult?> _followIndex(
    String url,
    InterceptedClient client,
  ) async {
    try {
      final result = await fetchStore(url, client);
      return result.sources.isEmpty ? null : result;
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'extension_store_service');
      return null;
    }
  }

  /// A list of sources, named by the repo.json beside it.
  static Future<ExtensionStoreFetchResult> _parseList(
    String indexUrl,
    List<dynamic> list,
    InterceptedClient client,
  ) async {
    String? repoName;
    String? repoWebsite;
    final baseUrl =
        RegExp(r'^(.*)/[^/]+\.json$').firstMatch(indexUrl)?.group(1) ??
        indexUrl;
    try {
      // Unanswered, it would hold up everyone sharing this download.
      final repoRes = await client
          .get(Uri.parse('$baseUrl/repo.json'))
          .timeout(const Duration(seconds: 60));
      if (repoRes.statusCode == 200) {
        final repoJson = jsonDecode(repoRes.body);
        if (repoJson is Map) {
          final indexV2 = repoJson['index_v2'];
          if (indexV2 is String && indexV2.isNotEmpty) {
            final redirected = await _followIndex(indexV2, client);
            if (redirected != null) return redirected;
          }
          repoName = (repoJson['meta']?['name'] ?? repoJson['name']) as String?;
          repoWebsite =
              (repoJson['meta']?['website'] ?? repoJson['website']) as String?;
        }
      }
    } catch (e, st) {
      // Without it the address names the repository.
      AppLogger.log(
        'fetchStore: repo.json check failed: $e\n$st',
        logLevel: LogLevel.error,
      );
    }
    return parseSourceList(
      indexUrl,
      list,
      name: repoName,
      website: repoWebsite,
    );
  }

  /// Another index's address, an Aidoku index, or else a Mihon store.
  static Future<ExtensionStoreFetchResult> _parseObject(
    String indexUrl,
    Map<String, dynamic> jsonMap,
    InterceptedClient client,
  ) async {
    final indexV2 = jsonMap['index_v2'];
    if (indexV2 is String && indexV2.isNotEmpty) {
      final redirected = await _followIndex(indexV2, client);
      if (redirected != null) return redirected;
    }

    // An Aidoku index (e.g. index.min.json with "sources": [...]).
    if (jsonMap['sources'] is List) {
      final aidokuResult = parseAidokuIndex(indexUrl, jsonMap);
      if (aidokuResult.sources.isNotEmpty) return aidokuResult;
    } else if (jsonMap['extensionList'] is! Map &&
        jsonMap['extensionListUrl'] is! String) {
      throw unrecognizedIndex(indexUrl);
    }
    return parseMihonJsonStore(indexUrl, jsonMap, client);
  }
}
