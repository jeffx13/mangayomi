import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mangayomi/eval/aidoku/service.dart';
import 'package:mangayomi/eval/http_response_extensions.dart';
import 'package:mangayomi/eval/mihon/install_metadata.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/extension_preferences_service.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// Sets each installed extension's update from [offers], installing its own
/// repository's under [autoUpdate]. Only a [readRepos] index takes one back.
Future<({List<String> updated, List<String> failed})> applyExtensionUpdates({
  required Map<int, List<ExtensionOffer>> offers,
  required Set<String> readRepos,
  required bool autoUpdate,
  required String androidProxyServer,
  required ItemType itemType,
}) async {
  final updated = <String>[];
  final failed = <String>[];
  for (final listed in sourceRepository.getAddedByItemType(itemType)) {
    // Earlier installs took a while: work from the row as it is now.
    final installed = await _stillInstalled(listed);
    if (installed == null) continue;
    if ((installed.isLocal ?? false) || !sourceRunsHere(installed)) continue;
    final offer = chooseUpdate(installed, offers[installed.id] ?? const []);
    if (offer == null) {
      final from = (installed.updateRepo ?? installed.repo)?.jsonUrl;
      final pending =
          installed.updateRepo != null ||
          compareVersions(
                installed.version ?? '',
                installed.versionLast ?? '',
              ) <
              0;
      if (pending && (from == null || readRepos.contains(from))) {
        await sourceRepository.save(
          installed
            ..versionLast = installed.version
            ..updateRepo = null,
        );
      }
      continue;
    }
    final foreign =
        installed.repo != null && !isSameRepo(offer.repo, installed.repo);
    if (autoUpdate && !foreign) {
      try {
        await updateSource(
          offer.listing,
          androidProxyServer,
          offer.repo,
          itemType,
          onlyIfInstalled: true,
        );
        updated.add(installed.name ?? '');
        continue;
      } catch (e, st) {
        failed.add(installed.name ?? '');
        // The others still update, and this one stays listed below, where
        // Update says what went wrong.
        AppLogger.log(
          'applyExtensionUpdates: ${installed.name} did not update: $e\n$st',
          logLevel: LogLevel.error,
        );
      }
    }
    final current = await _stillInstalled(installed);
    if (current == null) continue;
    if (current.versionLast == offer.listing.version &&
        isSameRepo(current.updateRepo, offer.repo)) {
      continue;
    }
    await sourceRepository.save(
      current
        ..versionLast = offer.listing.version
        ..updateRepo = offer.repo,
    );
  }
  return (updated: updated, failed: failed);
}

Future<Source?> _stillInstalled(Source source) async {
  final current = await sourceRepository.findByIdAsync(source.id!);
  return current != null && (current.isAdded ?? false) ? current : null;
}

/// Installs [installed]'s update from the repository it was found in, or takes the
/// update back where it is gone. Says whether anything was installed.
Future<bool> installExtensionUpdate({
  required Source installed,
  required List<Repo> repos,
  required String androidProxyServer,
  required ItemType itemType,
  RepoSourcesFetcher fetchSources = fetchRepoSources,
}) async {
  final anyVersion = (installed.sourceCode ?? '').isEmpty;
  final toAsk = reposForUpdate(repos, installed, anyVersion: anyVersion);
  Object? failure;
  StackTrace? failureStack;
  for (final repo in toAsk) {
    final List<Source> listed;
    try {
      listed = await fetchSources(repo: repo, itemType: itemType);
    } catch (e, st) {
      failure = e;
      failureStack = st;
      continue;
    }
    final listing = listed.where((s) => s.id == installed.id).firstOrNull;
    if (listing == null || (listing.sourceCodeUrl ?? '').isEmpty) continue;
    final newer =
        compareVersions(installed.version ?? '', listing.version ?? '') < 0;
    if (!anyVersion && !newer) continue;
    await updateSource(listing, androidProxyServer, repo, itemType);
    return true;
  }
  // Nothing reached: the update may still be there, so it stays offered and
  // the reason is told.
  if (failure != null) {
    Error.throwWithStackTrace(failure, failureStack!);
  }
  await sourceRepository.save(
    installed
      ..versionLast = installed.version
      ..updateRepo = null,
  );
  return false;
}

const _extensionRequestTimeout = Duration(seconds: 60);

Future<void> updateSource(
  Source source,
  String androidProxyServer,
  Repo? repo,
  ItemType itemType, {
  bool onlyIfInstalled = false,
}) async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  final req = await http
      .get(Uri.parse(source.sourceCodeUrl!))
      .timeout(_extensionRequestTimeout);
  // An error page installed as the code would break the extension.
  if (req.statusCode != 200) {
    throw localizedMessage(
      (l10n) => l10n.download_failed_for(
        source.name ?? '',
        failureInWords(Exception('HTTP ${req.statusCode}')),
      ),
    );
  }
  final sourceCode =
      (source.sourceCodeLanguage == SourceCodeLanguage.mihon ||
          source.sourceCodeLanguage == SourceCodeLanguage.aidoku)
      ? base64.encode(req.bodyBytes)
      : req.text;

  Map<String, String> headers = {};
  bool? supportLatest;
  FilterList? filterList;
  List<SourcePreference>? preferenceList;
  source.sourceCode = sourceCode;
  if (source.sourceCodeLanguage == SourceCodeLanguage.mihon) {
    headers = await fetchHeadersDalvik(http, source, androidProxyServer);
    supportLatest = await fetchSupportLatestDalvik(
      http,
      source,
      androidProxyServer,
    );
    filterList = await fetchFilterListDalvik(http, source, androidProxyServer);
    preferenceList = await fetchPreferencesDalvik(
      http,
      source,
      androidProxyServer,
    );
  } else if (source.sourceCodeLanguage == SourceCodeLanguage.aidoku) {
    final service = AidokuExtensionService(source);
    try {
      headers = service.getHeaders();
      filterList = await service.fetchFilterList();
      if (service.processesPages) {
        throw localizedMessage(
          (l10n) => l10n.source_scrambles_pages(source.name ?? ''),
        );
      }
      supportLatest = service.supportsLatest;
    } finally {
      service.dispose();
    }
  } else {
    headers = await sourceWorkers.getHeaders(source: source);
  }

  final existing = source.id != null
      ? sourceRepository.getById(source.id!)
      : null;
  // Uninstalled while this was downloading: leave it uninstalled.
  if (onlyIfInstalled && !(existing?.isAdded ?? false)) return;
  if (preferenceList != null &&
      existing != null &&
      (existing.isAdded ?? false) &&
      existing.preferenceList != null) {
    preferenceList = keepChoices(
      [
        for (final saved in jsonDecode(existing.preferenceList!) as List)
          SourcePreference.fromJson(saved),
      ],
      // What was chosen stays, even where the old version doesn't run.
      await fetchPreferencesDalvik(
        http,
        existing,
        androidProxyServer,
      ).catchError((_) => const <SourcePreference>[]),
      preferenceList,
    );
  }
  final updatedSource = listedRow(source, repo ?? existing?.repo, itemType)
    ..headers = jsonEncode(headers)
    ..supportLatest = supportLatest
    ..filterList = filterList != null ? jsonEncode(filterList.toJson()) : null
    ..preferenceList = preferenceList != null
        ? jsonEncode(preferenceList.map((e) => e.toJson()).toList())
        : null
    ..isAdded = true
    ..isActive = existing?.isActive ?? true
    ..isPinned = existing?.isPinned ?? false
    ..lastUsed = existing?.lastUsed ?? false
    ..sourceCode = sourceCode;

  await sourceRepository.save(updatedSource);
  if (existing != null && (existing.isAdded ?? false)) {
    await refreshStoredPreferences(existing, updatedSource);
  }
}
