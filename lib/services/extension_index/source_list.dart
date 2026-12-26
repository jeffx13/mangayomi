import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/services/extension_index/index_bytes.dart';
import 'package:mangayomi/services/extension_index/listing.dart';

ExtensionStoreFetchResult parseSourceList(
  String indexUrl,
  List<dynamic> jsonList, {
  String? name,
  String? website,
}) {
  final repoBaseUrl = indexUrl.replaceAll(RegExp(r'/[^/]+\.json$'), '');
  final sources = <Source>[];

  for (final e in jsonList) {
    if (e is! Map<String, dynamic>) continue;
    if (e['file'] != null && (e['file'] as String).endsWith('.aix')) {
      final langs =
          (e['languages'] as List?)?.map((l) => l.toString()).toList() ??
          [(e['lang'] as String?) ?? 'all'];
      final isNsfw = (e['nsfw'] ?? 0) != 0;
      final icon = e['icon'] != null
          ? (e['icon'] as String).startsWith('http')
                ? e['icon'] as String
                : '$repoBaseUrl/${e['icon']}'
          : '$repoBaseUrl/icons/${e['id']}.png';
      final sourceUrl = (e['file'] as String).startsWith('http')
          ? e['file'] as String
          : '$repoBaseUrl/${e['file']}';
      final urls = (e['urls'] as List?)?.map((u) => u.toString()).toList();
      final baseUrl = urls?.firstOrNull ?? (e['url'] as String?) ?? '';

      for (final lang in langs) {
        sources.add(
          extensionListing(
            SourceCodeLanguage.aidoku,
            ItemType.manga,
            name: e['name'],
            lang: lang,
            version: '${e['version'] ?? 1}.0.0',
            baseUrl: baseUrl,
            sourceCodeUrl: sourceUrl,
            iconUrl: icon,
            isNsfw: isNsfw,
            appMinVerReq: (e['min_app_version'] as String?) ?? '',
          )..id = 'aidoku-${e['id']}-$lang'.hashCode,
        );
      }
      continue;
    }
    if (e['name'] != null &&
        e['pkg'] != null &&
        e['version'] != null &&
        e['code'] != null &&
        e['lang'] != null &&
        e['nsfw'] != null &&
        e['apk'] != null) {
      final pkg = e['pkg'] as String;
      final itemType = pkg.startsWith('eu.kanade.tachiyomi.animeextension')
          ? ItemType.anime
          : ItemType.manga;
      Source mihon(String? name, String? lang, String? baseUrl) =>
          extensionListing(
            SourceCodeLanguage.mihon,
            itemType,
            name: name,
            lang: lang,
            version: e['version'] as String,
            baseUrl: baseUrl,
            sourceCodeUrl: '$repoBaseUrl/apk/${e['apk']}',
            iconUrl: '$repoBaseUrl/icon/$pkg.png',
            isNsfw: e['nsfw'] == 1,
          );
      final subSources = e['sources'] as List?;
      if (subSources != null && subSources.isNotEmpty) {
        for (final source in subSources) {
          sources.add(
            mihon(source['name'], source['lang'], source['baseUrl'])
              ..id = 'mihon-${source['id']}'.hashCode,
          );
        }
      } else {
        sources.add(
          mihon(
            mihonSourceName(e['name'] as String),
            (e['lang'] as String?) ?? mihonPackageLang(pkg),
            (e['baseUrl'] as String?) ?? '',
          )..id = 'mihon-$pkg'.hashCode,
        );
      }
      continue;
    }

    if (e['id'] is String &&
        e['name'] != null &&
        e['site'] != null &&
        e['lang'] != null &&
        e['version'] != null &&
        e['url'] != null &&
        e['iconUrl'] != null) {
      final lang = convertLnreaderLang(e['lang']);
      final src = extensionListing(
        SourceCodeLanguage.lnreader,
        ItemType.novel,
        name: e['name'] as String?,
        lang: lang,
        version: (e['version'] as String?) ?? '0.0.1',
        baseUrl: (e['site'] as String?) ?? '',
        sourceCodeUrl: (e['url'] as String?) ?? '',
        iconUrl: (e['iconUrl'] as String?) ?? '',
        notes: 'Performance might be poor due to limited engine',
      );
      src.id = 'lnreader-plugin-"${src.name}"."$lang"'.hashCode;
      sources.add(src);
      continue;
    }

    // Native Mangayomi source or other supported JSON source
    try {
      final src = Source.fromJson(e);
      if (src.name != null && src.name!.isNotEmpty) {
        sources.add(src);
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'extension_store_service');
    }
  }
  if (sources.isEmpty && jsonList.isNotEmpty) throw unrecognizedIndex(indexUrl);

  String defaultRepoName = 'Extension Repo';
  String? defaultRepoWebsite = website;
  final uri = Uri.tryParse(indexUrl);
  if (uri != null) {
    if (uri.host == 'raw.githubusercontent.com' &&
        uri.pathSegments.length >= 2) {
      defaultRepoName = uri.pathSegments[1];
      defaultRepoWebsite ??=
          'https://github.com/${uri.pathSegments[0]}/${uri.pathSegments[1]}';
    } else {
      final segments = uri.pathSegments
          .where(
            (s) =>
                s.isNotEmpty &&
                !s.endsWith('.json') &&
                s != '.dist' &&
                s != 'dist' &&
                s != 'build' &&
                s != '.build',
          )
          .toList();
      defaultRepoName = segments.lastOrNull ?? uri.host;
    }
  }

  final repoName =
      (name != null &&
          name.isNotEmpty &&
          !name.endsWith('.json') &&
          name != '.dist' &&
          name != 'dist')
      ? name
      : defaultRepoName;
  final repoWebsite =
      (defaultRepoWebsite != null && defaultRepoWebsite.isNotEmpty)
      ? defaultRepoWebsite
      : repoBaseUrl;

  return ExtensionStoreFetchResult(
    name: repoName,
    website: repoWebsite,
    indexUrl: indexUrl,
    sources: sources,
  );
}

String convertLnreaderLang(dynamic langOrMap) {
  final lang = langOrMap is Map ? langOrMap['lang'] : langOrMap;
  if (lang is String) {
    final clean = lang.replaceAll('\u200e', '').trim();
    switch (clean) {
      case "العربية":
        return "ar";
      case "中文, 汉语, 漢語":
        return "zh";
      case "English":
        return "en";
      case "Français":
        return "fr";
      case "Bahasa Indonesia":
        return "id";
      case "日本語":
        return "ja";
      case "조선말, 한국어":
        return "ko";
      case "Polski":
        return "pl";
      case "Português":
        return "pt";
      case "Русский":
        return "ru";
      case "Español":
        return "es";
      case "ไทย":
        return "th";
      case "Türkçe":
        return "tr";
      case "Українська":
        return "uk";
      case "Tiếng Việt":
        return "vi";
      case "Multi":
        return "all";
      default:
        return "all";
    }
  }
  return "all";
}
