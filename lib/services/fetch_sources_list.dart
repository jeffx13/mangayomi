import 'package:collection/collection.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/extension_store_service.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/error_toast.dart';

typedef RepoSourcesFetcher = Future<List<Source>> Function({
  required Repo repo,
  required ItemType itemType,
});

/// Reads each repository's index once for as long as it lives: a batch of
/// updates from one repository shares a single download.
class RepoIndexCache {
  RepoIndexCache([this._fetch = fetchRepoSources]);

  final RepoSourcesFetcher _fetch;
  final _indexes = <String, Future<List<Source>>>{};

  Future<List<Source>> call({required Repo repo, required ItemType itemType}) =>
      _indexes.putIfAbsent(
        '${itemType.name}\n${repo.jsonUrl}',
        () => _fetch(repo: repo, itemType: itemType),
      );
}

final _reading = <String, Future<List<Source>>>{};

/// Every source the index at [url] lists, of every kind. All who ask while it
/// is being read share that one download.
Future<List<Source>> fetchRepoIndex(String url) => _reading[url] ??=
    ExtensionStoreService.fetchStore(
      url,
      MClient.init(reqcopyWith: {'useDartHttpClient': true}),
    ).then((store) => store.sources).whenComplete(() {
      _reading.remove(url);
    });

/// Those of [index] that are of [itemType] and that this version of the app
/// can run.
Future<List<Source>> runnableSources(
  List<Source> index,
  ItemType itemType,
) async {
  final info = await PackageInfo.fromPlatform();
  return index
      .where(
        (source) =>
            source.itemType == itemType &&
            (source.sourceCodeLanguage == SourceCodeLanguage.aidoku ||
                source.sourceCodeLanguage == SourceCodeLanguage.lnreader ||
                source.appMinVerReq == null ||
                source.appMinVerReq!.isEmpty ||
                compareVersions(info.version, source.appMinVerReq!) > -1),
      )
      .toList();
}

/// The extensions [repo] lists for [itemType] that this version of the app
/// can run.
Future<List<Source>> fetchRepoSources({
  required Repo repo,
  required ItemType itemType,
}) async {
  final url = repo.jsonUrl;
  if (url == null) return [];
  return runnableSources(await fetchRepoIndex(url), itemType);
}

/// Takes in what [repo] lists: adds, brings listings up to date, drops or marks
/// obsolete. [listed] can run here, [offered] are all of this kind.
Future<void> recordRepoSources(
  List<Source> listed,
  Repo repo,
  ItemType itemType, {
  Iterable<Source>? offered,
  List<Repo> repos = const [],
}) async {
  if (repo.name == null ||
      repo.name!.isEmpty ||
      repo.name == '.dist' ||
      repo.name == 'dist') {
    final uri = Uri.tryParse(repo.jsonUrl ?? '');
    if (uri != null &&
        uri.host == 'raw.githubusercontent.com' &&
        uri.pathSegments.length >= 2) {
      repo.name = uri.pathSegments[1];
    }
  }
  for (final source in listed) {
    final existing = await sourceRepository.findByIdAsync(source.id!);
    final row = listedRow(source, repo, itemType);
    if (existing == null) {
      await sourceRepository.save(row);
      continue;
    }
    if ((existing.isAdded ?? false) || (existing.isLocal ?? false)) continue;
    // A listing another repository has too follows the newer of the two.
    final theirs =
        existing.repo != null &&
        !isSameRepo(existing.repo, repo) &&
        (repos.isEmpty || repos.any((r) => isSameRepo(r, existing.repo))) &&
        compareVersions(existing.version ?? '', source.version ?? '') >= 0;
    if (theirs || _sameListing(existing, row)) continue;
    await sourceRepository.save(
      row
        ..isActive = existing.isActive
        ..isPinned = existing.isPinned
        ..lastUsed = existing.lastUsed,
    );
  }
  await checkIfSourceIsObsolete(offered ?? listed, repo, itemType);
}

/// What a row says of a listing, and so what a newer one changes.
List<Object?> _listingOf(Source s) => [
  s.name,
  s.lang,
  s.baseUrl,
  s.apiUrl,
  s.version,
  s.sourceCodeUrl,
  s.sourceCodeLanguage,
  s.iconUrl,
  s.typeSource,
  s.dateFormat,
  s.dateFormatLocale,
  s.hasCloudflare,
  s.isNsfw,
  s.isFullData,
  s.appMinVerReq,
  s.additionalParams,
  s.notes,
  s.isObsolete,
  s.repo,
];

bool _sameListing(Source a, Source b) =>
    const ListEquality<Object?>().equals(_listingOf(a), _listingOf(b));

/// Drops listings no added repository offers ([offeredIds]), left by a restore, a
/// sync or an address spelled differently. Installed ones stay.
Future<void> removeListingsOfRemovedRepos({
  required List<Repo> repos,
  required Set<int> offeredIds,
  required ItemType itemType,
}) async {
  final orphans = (await sourceRepository.getNonLocalByItemType(itemType))
      .where(
        (s) =>
            !(s.isAdded ?? false) &&
            !offeredIds.contains(s.id) &&
            !repos.any((r) => isSameRepo(r, s.repo)),
      )
      .map((s) => s.id!)
      .toList();
  if (orphans.isNotEmpty) await sourceRepository.deleteAll(orphans);
}

/// Moves extensions to the repository their old address redirects to: only that
/// address is believed, not a repository wearing the same name.
Future<void> followMovedRepos({
  required List<Repo> repos,
  required Map<int, List<ExtensionOffer>> offers,
  required ItemType itemType,
  Future<String?> Function(String url)? resolveIndexUrl,
}) async {
  final installed = sourceRepository.getAddedByItemType(itemType);
  final resolve = resolveIndexUrl ?? _resolveIndexUrl;
  for (final url in movedOriginCandidates(installed, repos, offers)) {
    final resolved = await resolve(url);
    if (resolved == null) continue;
    final current = repos
        .where((r) => isSameRepo(r, Repo(jsonUrl: resolved)))
        .firstOrNull;
    if (current == null) continue;
    for (final source in installed) {
      if (source.repo?.jsonUrl != url) continue;
      await sourceRepository.save(source..repo = current);
    }
  }
}

Future<String?> _resolveIndexUrl(String url) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  try {
    return (await ExtensionStoreService.fetchStore(url, http)).indexUrl;
  } catch (error, stack) {
    recordError(error, stack: stack, source: 'follow moved repository');
    return null;
  }
}

/// The row of an extension as [repo] lists it.
Source listedRow(Source source, Repo? repo, ItemType itemType) => Source()
  ..sourceCodeUrl = source.sourceCodeUrl
  ..id = source.id
  ..sourceCode = source.sourceCode
  ..apiUrl = source.apiUrl
  ..baseUrl = source.baseUrl
  ..dateFormat = source.dateFormat
  ..dateFormatLocale = source.dateFormatLocale
  ..hasCloudflare = source.hasCloudflare
  ..iconUrl = source.iconUrl
  ..typeSource = source.typeSource
  ..lang = source.lang
  ..isNsfw = source.isNsfw
  ..name = source.name
  ..version = source.version
  ..versionLast = source.version
  ..itemType = itemType
  ..sourceCodeLanguage = source.sourceCodeLanguage
  ..isFullData = source.isFullData ?? false
  ..appMinVerReq = source.appMinVerReq
  ..additionalParams = source.additionalParams ?? ''
  ..isObsolete = false
  ..notes = source.notes
  ..repo = repo
  ..updatedAt = DateTime.now().millisecondsSinceEpoch;

/// Only after [repo] was read: an empty [sourceList] then means it has
/// nothing of this kind any more.
Future<void> checkIfSourceIsObsolete(
  Iterable<Source> sourceList,
  Repo repo,
  ItemType itemType,
) async {
  final sources = await sourceRepository.getNonLocalByItemType(itemType);

  if (sources.isEmpty) return;

  final sourceIds = sourceList.map((e) => e.id).nonNulls.toSet();

  final toUpdate = <Source>[];
  final toDelete = <int>[];
  for (var source in sources) {
    final listed = sourceIds.contains(source.id);
    // What this repository neither lists nor owns is another's to judge.
    if (!listed && source.repo?.jsonUrl != repo.jsonUrl) continue;
    final isNowObsolete = !listed;

    if (!(source.isAdded ?? false) && isNowObsolete) {
      // Not installed and gone from the repo: nothing to install, so
      // remove the dead row instead of leaving it in the browse list.
      toDelete.add(source.id!);
      continue;
    }
    if (source.isObsolete != isNowObsolete) {
      source.isObsolete = isNowObsolete;
      source.updatedAt = DateTime.now().millisecondsSinceEpoch;
      toUpdate.add(source);
    }
  }
  if (toUpdate.isNotEmpty) {
    await sourceRepository.putAll(toUpdate);
  }
  if (toDelete.isNotEmpty) {
    await sourceRepository.deleteAll(toDelete);
  }
}
