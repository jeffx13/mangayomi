import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/extension_index/listing.dart';

ExtensionStoreFetchResult parseAidokuIndex(
  String indexUrl,
  Map<String, dynamic> jsonMap,
) {
  final repoName = (jsonMap['name'] as String?) ?? 'Aidoku Sources';
  final baseUri = Uri.parse(indexUrl);
  final sources = <Source>[];

  for (final e in jsonMap['sources'] as List) {
    if (e is! Map<String, dynamic>) continue;
    final rawDownloadUrl =
        (e['downloadURL'] as String?) ?? (e['file'] as String?);
    final rawIconUrl = (e['iconURL'] as String?) ?? (e['icon'] as String?);

    final downloadUrl = rawDownloadUrl != null && rawDownloadUrl.isNotEmpty
        ? baseUri.resolve(rawDownloadUrl).toString()
        : '';
    final iconUrl = rawIconUrl != null && rawIconUrl.isNotEmpty
        ? baseUri.resolve(rawIconUrl).toString()
        : (e['id'] != null
              ? baseUri.resolve('icons/${e['id']}.png').toString()
              : '');

    final langs =
        (e['languages'] as List?)?.map((l) => l.toString()).toList() ??
        [(e['lang'] as String?) ?? 'all'];

    final rating = e['contentRating'] ?? e['nsfw'] ?? 0;
    final isNsfw = rating is int
        ? rating >= 2
        : (rating == true || rating == 1);
    final baseUrl = (e['baseURL'] as String?) ?? (e['url'] as String?) ?? '';
    final name = (e['name'] as String?) ?? (e['id'] as String?) ?? 'Source';
    final version = e['version'] != null ? '${e['version']}.0.0' : '1.0.0';

    for (final lang in langs) {
      sources.add(
        extensionListing(
          SourceCodeLanguage.aidoku,
          ItemType.manga,
          name: name,
          lang: lang,
          version: version,
          baseUrl: baseUrl,
          sourceCodeUrl: downloadUrl,
          iconUrl: iconUrl,
          isNsfw: isNsfw,
        )..id = 'aidoku-${e['id']}-$lang'.hashCode.abs(),
      );
    }
  }

  return ExtensionStoreFetchResult(
    name: repoName,
    website: indexUrl,
    indexUrl: indexUrl,
    sources: sources,
  );
}
