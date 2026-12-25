import 'dart:convert';

import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// Asks the extension server to run [method]; throws rather than let an install
/// save empty metadata over good.
Future<String> _dalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
  String method,
) async {
  final name = source.itemType == ItemType.anime ? "Anime" : "Manga";
  try {
    final res = await client.post(
      Uri.parse("$androidProxyServer/dalvik"),
      body: jsonEncode({
        "method": "$method$name",
        "data": source.sourceCode,
        "lang": source.lang,
        "sourceId": source.id?.toString(),
      }),
    );
    if (res.statusCode != 200) {
      throw localizedMessage(
        (l10n) => l10n.extension_server_answered(res.statusCode),
      );
    }
    return res.body;
  } catch (error, stackTrace) {
    recordError(
      error,
      stack: stackTrace,
      source: 'fetch_sources_list',
      detail: _describeSource(source),
    );
    throw Exception('${source.name}: $error');
  }
}

Future<List> _dalvikList(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
  String method,
) async {
  final data = jsonDecode(
    await _dalvik(client, source, androidProxyServer, method),
  );
  if (data is! List) {
    final what = localizedMessage(
      (l10n) => l10n.extension_server_unreadable(200),
    );
    throw FormatException('${source.name}: $what');
  }
  return data;
}

Future<Map<String, String>> fetchHeadersDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async {
  final data = await _dalvikList(client, source, androidProxyServer, 'headers');
  return {
    for (var i = 0; i + 1 < data.length; i += 2)
      data[i].toString(): data[i + 1].toString(),
  };
}

Future<bool> fetchSupportLatestDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async =>
    (await _dalvik(
      client,
      source,
      androidProxyServer,
      'supportLatest',
    )).trim() ==
    "true";

Future<FilterList> fetchFilterListDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async => FilterList(
  filtersFromJson(
    await _dalvikList(client, source, androidProxyServer, 'filters'),
  ),
);

Future<List<SourcePreference>> fetchPreferencesDalvik(
  InterceptedClient client,
  Source source,
  String androidProxyServer,
) async =>
    (await _dalvikList(client, source, androidProxyServer, 'preferences'))
        .whereType<Map<String, dynamic>>()
        .map(
          (e) => SourcePreference.fromJson(e)
            ..id = null
            ..sourceId = source.id,
        )
        .toList();

String _describeSource(Source source) =>
    'Source: ${source.name} (${source.lang}, ${source.sourceCodeLanguage.name})';

SelectFilterOption? _selectOption(dynamic e) {
  final value = e is Map ? e['value'] : e;
  if (value == null) return null;
  return SelectFilterOption('$value', '$value', null);
}

List<dynamic> filtersFromJson(List<dynamic> json) {
  return json.expand((e) sync* {
    if (e is! Map) return;
    if (e['name'] is String &&
        e['state'] is Map<String, dynamic> &&
        e['values'] is List) {
      yield SortFilter(
        "${e['name']}Filter",
        e['name'],
        SortState(
          e['state']['index'] is int ? e['state']['index'] : 0,
          e['state']['ascending'] == true,
          null,
        ),
        (e['values'] as List)
            .map(_selectOption)
            .whereType<SelectFilterOption>()
            .toList(),
        null,
      );
    } else if (e['name'] is String &&
        e['state'] is int &&
        (e['values'] is List || e['vals'] is List)) {
      yield SelectFilter(
        "${e['name']}Filter",
        e['name'],
        e['state'],
        e['vals'] is List
            ? (e['vals'] as List)
                  .map(
                    (e) => e is Map && e['first'] != null
                        ? SelectFilterOption(
                            '${e['first']}',
                            '${e['second'] ?? e['first']}',
                            null,
                          )
                        : null,
                  )
                  .whereType<SelectFilterOption>()
                  .toList()
            : e['values'] is List
            ? (e['values'] as List)
                  .map(_selectOption)
                  .whereType<SelectFilterOption>()
                  .toList()
            : [],
        "SelectFilter",
      );
    } else if (e['name'] is String && e['state'] is bool) {
      yield CheckBoxFilter(
        null,
        e['name'],
        e['id'] ?? e['name'],
        null,
        state: e['state'],
      );
    } else if (e['name'] is String &&
        e['included'] is bool &&
        e['ignored'] is bool &&
        e['excluded'] is bool) {
      yield TriStateFilter(
        null,
        e['name'],
        e['id'] ?? e['name'],
        null,
        state: e['state'] is int ? e['state'] : 0,
      );
    } else if (e['name'] is String && e['state'] is List) {
      yield GroupFilter(
        "${e['name']}Filter",
        e['name'],
        filtersFromJson((e['state'] as List)),
        "GroupFilter",
      );
    } else if (e['name'] is String && e['state'] is String) {
      yield TextFilter(
        "${e['name']}Filter",
        e['name'],
        null,
        state: e['state'],
      );
    } else if (e['name'] is String && e['state'] is int) {
      yield HeaderFilter(e['name'], "${e['name']}Filter");
    }
  }).toList();
}
