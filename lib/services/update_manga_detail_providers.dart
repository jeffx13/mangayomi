import 'dart:async';

import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/tracker_ids.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/listed_chapters.dart';
import 'package:mangayomi/services/releases/awaited_release.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/source_failure.dart';
part 'update_manga_detail_providers.g.dart';

@riverpod
Future<dynamic> updateMangaDetail(
  Ref ref, {
  required int? mangaId,
  required bool isInit,
  bool showToast = true,
}) async {
  // Taken before the first await: this provider may be disposed by the end.
  final updateErrors = ref.read(updateErrorsProvider.notifier);
  final container = ref.container;
  try {
    final manga = mangaRepository.findById(mangaId!);
    if (manga == null) return;

    manga.chapters.loadSync();

    if ((manga.isLocalArchive ?? false) ||
        (manga.chapters.isNotEmpty && !manga.neverLoaded && isInit)) {
      return;
    }
    final source = getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    );
    if (source == null) return;
    final asked = _placeOf(manga);
    final detail = await ref.read(
      getDetailProvider(url: manga.link!, source: source).future,
    );
    final now = DateTime.now().millisecondsSinceEpoch;

    Manga? refreshed;
    final aliases = <int, Chapter>{};
    final dropped = <int, int?>{};
    void announce() => chapterRepository.afterConsolidation(aliases, dropped);
    await mangaRepository.writeTransactionAsync(() async {
      // Reading, a refresh or a migration may have changed them meanwhile.
      final current = await mangaRepository.findByIdAsync(mangaId);
      if (current == null || _placeOf(current) != asked) return;
      final neverLoaded = current.neverLoaded;
      final original = await chapterRepository.getAllByMangaIds([mangaId]);
      final consolidated = await chapterRepository.consolidateDuplicatesAsync(
        original,
        mangaName: current.name ?? '',
        now: now,
        isScheduled: isDownloadScheduled,
        resolveDirectories: downloadDirectories,
      );
      aliases.addAll(consolidated.canonicalById);
      dropped.addAll(consolidated.removedClientIds);
      final syncedBefore = _synced(current);
      _describe(
        current,
        detail,
        source,
        // Storage paths carry it: renaming would strand downloads.
        rename: consolidated.storageIds.isEmpty,
      );
      current.lastUpdate = now;
      if (_synced(current) != syncedBefore) current.updatedAt = now;
      await mangaRepository.putAsync(current);
      refreshed = current;

      final listed = detail.chapters;
      if (listed == null || listed.isEmpty) return;
      final chapters = ListedChapters(
        current,
        consolidated,
        now: now,
        firstLoad: neverLoaded || consolidated.chapters.isEmpty,
      );
      dropped.addAll(await chapters.store(listed, original));
    }, afterCommit: announce);
    if (refreshed case final title?) await linkBySourceIds([title]);
    updateErrors.remove(mangaId);
  } catch (e, s) {
    if (!showToast) rethrow;
    if (checkOf(e) case final check?) {
      final again = updateMangaDetailProvider(mangaId: mangaId, isInit: isInit);
      siteChecks.waitFor(check, () {
        container
          ..invalidate(again)
          ..read(again.future).ignore();
      }, who: mangaId);
    } else {
      toastError(e, stack: s, source: 'updateMangaDetail');
    }
  }
}

/// Where a title is listed: another place after a migration.
Object _placeOf(Manga m) => (m.link, m.sourceId, m.source, m.lang, m.itemType);

/// Gives [manga] what its source says of it. What the source leaves out stays.
void _describe(
  Manga manga,
  MManga detail,
  Source source, {
  required bool rename,
}) {
  final cover = detail.imageUrl.trimmedOrDefault(manga.imageUrl);
  final genres = {
    for (final genre in detail.genre ?? const []) '$genre'.trim(),
  };
  manga
    ..imageUrl = (cover ?? '').isEmpty || cover!.startsWith('http')
        ? cover
        : '${source.baseUrl ?? ''}/${cover.getUrlWithoutDomain}'
    ..name = rename ? detail.name.trimmedOrDefault(manga.name) : manga.name
    ..genre = genres.isEmpty ? manga.genre ?? [] : genres.toList()
    ..author = detail.author.trimmedOrDefault(manga.author) ?? ''
    ..artist = detail.artist.trimmedOrDefault(manga.artist) ?? ''
    ..status = detail.status == Status.unknown
        ? manga.status
        : detail.status ?? Status.unknown
    ..description = detail.description.trimmedOrDefault(manga.description) ?? ''
    ..link = detail.link.trimmedOrDefault(manga.link)
    ..itemType = source.itemType
    ..nextUpdate = statedNextUpdate(detail) ?? stillStated(manga.nextUpdate)
    ..trackerIds = withSourceIds(manga.trackerIds, detail.trackerIds);
}

const _loadedAtOnce = 2;
final _added = <int, Completer<void>>{};
var _loaders = 0;

/// Quietly: where it fails, the title's page asks again. Done once [mangaId]
/// has had its turn.
Future<void> loadAddedTitle(ProviderContainer container, int mangaId) {
  final done = (_added[mangaId] ??= Completer<void>()).future;
  if (_loaders < _loadedAtOnce) unawaited(_loadAdded(container));
  return done;
}

Future<void> _loadAdded(ProviderContainer container) async {
  _loaders++;
  while (_added.isNotEmpty) {
    final next = _added.keys.first;
    final done = _added.remove(next)!;
    final provider = updateMangaDetailProvider(
      mangaId: next,
      isInit: true,
      showToast: false,
    );
    final loading = container.listen(provider.future, (_, _) {});
    try {
      await loading.read();
    } catch (error, stack) {
      recordError(
        error,
        stack: stack,
        source: 'updateMangaDetail',
        level: LogLevel.warning,
      );
    } finally {
      loading.close();
      done.complete();
    }
  }
  _loaders--;
}

// A newer timestamp would carry this device's marks over newer ones elsewhere,
// so what a site rewords at every visit doesn't count.

Object _synced(Manga m) => (
  Uri.tryParse(m.imageUrl ?? '')?.path ?? m.imageUrl,
  m.name,
  m.author,
  m.artist,
  m.status,
  m.description,
  m.link,
  m.itemType,
  m.genre?.join('\n'),
  m.trackerIds,
);
