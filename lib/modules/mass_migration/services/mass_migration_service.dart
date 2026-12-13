import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/mass_migration/models/mass_migration_models.dart';
import 'package:mangayomi/modules/manga/detail/providers/isar_providers.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/search.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

/// Moves [oldManga] onto [destinationSource] in one transaction, so a failure
/// leaves the old chapters, history and progress as they were. Throws when the
/// destination lists no chapters, since the old ones would be lost for nothing.
Future<void> migrateLibraryItem({
  required WidgetRef ref,
  required Manga oldManga,
  required MManga selectedManga,
  required MManga preview,
  required Source destinationSource,
}) async {
  if (preview.chapters?.isEmpty ?? true) {
    throw StateError('The destination lists no chapters.');
  }
  // Found before the rewrite, since where they live depends on the old source;
  // deleted only once the migration has committed.
  final oldFiles = <Chapter, List<FileSystemEntity>>{};
  for (final chapter in oldManga.chapters) {
    oldFiles[chapter] = await chapter.downloadedFilesOnDisk();
  }
  await mangaRepository.writeTransaction(() {
    final migrationSnapshot = _captureMigrationSnapshot(
      ref: ref,
      oldManga: oldManga,
    );
    _rewriteMigratedItemMetadata(
      oldManga: oldManga,
      selectedManga: selectedManga,
      preview: preview,
      destinationSource: destinationSource,
    );
    _syncMigratedMangaFromPreview(
      oldManga: oldManga,
      preview: preview,
      destinationSource: destinationSource,
    );
    _restoreMigrationProgress(oldManga: oldManga, snapshot: migrationSnapshot);
  });
  for (final e in oldFiles.entries) {
    await e.key.deleteDownloadedEntities(e.value);
    e.key.cancelDownloads(e.key.id);
  }
  ref.read(updateErrorsProvider.notifier).remove(oldManga.id!);
  ref.invalidate(getMangaDetailStreamProvider(mangaId: oldManga.id!));
}

class _MigrationSnapshot {
  const _MigrationSnapshot({
    required this.chaptersProgress,
    required this.sourceTitle,
    this.historyChapter,
    this.historyDate,
  });

  final List<Chapter> chaptersProgress;

  /// The title the item had before the migration rewrote it. Chapter names are
  /// parsed with their own item's title stripped out, so the old chapters have
  /// to be read against the old title and the new ones against the new one.
  final String sourceTitle;

  /// Chapter number of the last thing read, as [ChapterRecognition] sees it.
  final double? historyChapter;
  final String? historyDate;
}

_MigrationSnapshot _captureMigrationSnapshot({
  required WidgetRef ref,
  required Manga oldManga,
}) {
  double? historyChapter;
  String? historyDate;
  final chaptersProgress = <Chapter>[];
  final sourceTitle = oldManga.name ?? '';

  final histories = historyRepository.getAllByMangaIdSortedByDate(oldManga.id);
  historyChapter = _chapterNumber(
    sourceTitle,
    histories.lastOrNull?.chapter.value?.name,
  );
  historyDate = histories.lastOrNull?.date;
  for (final history in histories) {
    historyRepository.deleteSync(history.id!);
    ref
        .read(synchingProvider(syncId: 1).notifier)
        .addChangedPart(
          ActionType.removeHistory,
          history.id,
          '{}',
          false,
          clientId: history.clientId,
        );
  }
  for (final update in updateRepository.getByMangaIds([oldManga.id!])) {
    updateRepository.deleteSync(update.id!);
    ref
        .read(synchingProvider(syncId: 1).notifier)
        .addChangedPart(
          ActionType.removeUpdate,
          update.id,
          '{}',
          false,
          clientId: update.clientId,
        );
  }

  for (final chapter in oldManga.chapters) {
    chaptersProgress.add(chapter);
    downloadRepository.deleteSync(chapter.id!);
    chapterRepository.deleteSync(chapter.id!);
    ref
        .read(synchingProvider(syncId: 1).notifier)
        .addChangedPart(
          ActionType.removeChapter,
          chapter.id,
          '{}',
          false,
          clientId: chapter.clientId,
        );
  }

  return _MigrationSnapshot(
    chaptersProgress: chaptersProgress,
    sourceTitle: sourceTitle,
    historyChapter: historyChapter,
    historyDate: historyDate,
  );
}

void _rewriteMigratedItemMetadata({
  required Manga oldManga,
  required MManga selectedManga,
  required MManga preview,
  required Source destinationSource,
}) {
  oldManga.name = selectedManga.name;
  oldManga.link = selectedManga.link;
  oldManga.imageUrl = selectedManga.imageUrl;
  oldManga.lang = destinationSource.lang;
  oldManga.source = destinationSource.name;
  oldManga.sourceId = destinationSource.id;
  oldManga.artist = preview.artist;
  oldManga.author = preview.author;
  oldManga.status = preview.status ?? oldManga.status;
  oldManga.description = preview.description;
  oldManga.genre = preview.genre;
}

void _syncMigratedMangaFromPreview({
  required Manga oldManga,
  required MManga preview,
  required Source destinationSource,
}) {
  final genre =
      preview.genre
          ?.map((entry) => entry.toString().trim())
          .where((entry) => entry.isNotEmpty)
          .toSet()
          .toList() ??
      [];

  final previewImageUrl = preview.imageUrl.trimmedOrDefault(oldManga.imageUrl);
  oldManga
    ..imageUrl = previewImageUrl == null
        ? null
        : previewImageUrl.startsWith('http')
        ? previewImageUrl
        : '${destinationSource.baseUrl ?? ''}/${previewImageUrl.getUrlWithoutDomain}'
    ..name = preview.name.trimmedOrDefault(oldManga.name)
    ..genre = genre.isEmpty ? oldManga.genre ?? [] : genre
    ..author = preview.author.trimmedOrDefault(oldManga.author) ?? ''
    ..artist = preview.artist.trimmedOrDefault(oldManga.artist) ?? ''
    ..status = preview.status == Status.unknown
        ? oldManga.status
        : preview.status ?? Status.unknown
    ..description =
        preview.description.trimmedOrDefault(oldManga.description) ?? ''
    ..link = preview.link.trimmedOrDefault(oldManga.link)
    ..source = destinationSource.name
    ..lang = destinationSource.lang
    ..itemType = destinationSource.itemType
    ..lastUpdate = DateTime.now().millisecondsSinceEpoch
    ..updatedAt = DateTime.now().millisecondsSinceEpoch;

  final mangaId = mangaRepository.putSync(oldManga);
  final previewChapters = preview.chapters ?? const [];
  final chapters = previewChapters
      .map(
        (previewChapter) => Chapter(
          name: previewChapter.name ?? '',
          url: previewChapter.url?.trim() ?? '',
          dateUpload: previewChapter.dateUpload == null
              ? DateTime.now().millisecondsSinceEpoch.toString()
              : previewChapter.dateUpload.toString(),
          scanlator: previewChapter.scanlator ?? '',
          mangaId: mangaId,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
          isFiller: previewChapter.isFiller,
          thumbnailUrl: previewChapter.thumbnailUrl,
          description: previewChapter.description,
          downloadSize: previewChapter.downloadSize,
          duration: previewChapter.duration,
        )..manga.value = oldManga,
      )
      .toList();
  final orderedChapters = chapters.reversed.toList();
  chapterRepository.putAllSync(orderedChapters);
  for (final chapter in orderedChapters) {
    chapter.manga.saveSync();
  }
}

void _restoreMigrationProgress({
  required Manga oldManga,
  required _MigrationSnapshot snapshot,
}) {
  // Index the destination's chapters by number once, then match on that
  // number. The old lookup extracted the leading digits of the name and ran
  // nameContains against them, so "Chapter 1" also matched "Chapter 10" and
  // "Chapter 19" and findFirst took whichever the index happened to return:
  // progress could land on a chapter the reader had never opened.
  final destinationTitle = oldManga.name ?? '';
  final byNumber = <double, Chapter>{};
  for (final chapter in chapterRepository.getAllByMangaIdIndex(oldManga.id)) {
    final number = _chapterNumber(destinationTitle, chapter.name);
    if (number != null) byNumber.putIfAbsent(number, () => chapter);
  }

  final oldByNumber = <double, List<Chapter>>{};
  for (final oldChapter in snapshot.chaptersProgress) {
    final number = _chapterNumber(snapshot.sourceTitle, oldChapter.name);
    if (number != null && byNumber.containsKey(number)) {
      (oldByNumber[number] ??= []).add(oldChapter);
    }
  }
  final updatedChapters = <Chapter>[];
  for (final MapEntry(:key, :value) in oldByNumber.entries) {
    final chapter = byNumber[key]!;
    mergeChapterProgress(chapter, value);
    updatedChapters.add(chapter);
  }
  if (updatedChapters.isNotEmpty) {
    chapterRepository.putAllSync(updatedChapters);
  }

  final historyChapter = snapshot.historyChapter == null
      ? null
      : byNumber[snapshot.historyChapter];
  if (historyChapter != null) {
    historyRepository.putSync(
      History(
        mangaId: oldManga.id,
        date:
            snapshot.historyDate ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        itemType: oldManga.itemType,
        chapterId: historyChapter.id,
      )..chapter.value = historyChapter,
    );
  }
}

/// Progress from several old chapters that share one number (two scanlation
/// groups, a recap) onto the one chapter that replaces them.
@visibleForTesting
void mergeChapterProgress(Chapter chapter, List<Chapter> olds) {
  chapter
    ..isRead = olds.any((c) => c.isRead ?? false)
    ..isBookmarked = olds.any((c) => c.isBookmarked ?? false);
  // The furthest page or fraction, as it was written.
  String? furthest;
  var furthestValue = double.negativeInfinity;
  for (final old in olds) {
    final value = double.tryParse(old.lastPageRead ?? '');
    if (value != null && value > furthestValue) {
      furthest = old.lastPageRead;
      furthestValue = value;
    }
  }
  chapter.lastPageRead = furthest ?? olds.first.lastPageRead;
}

Future<MassMigrationSearchResult> findBestMassMigrationMatch({
  required WidgetRef ref,
  required Manga manga,
  required Source destinationSource,
}) async {
  final queries = buildMassMigrationQueries(manga);

  MassMigrationSearchResult? best;
  for (final query in queries) {
    final pages = await ref.read(
      searchProvider(
        source: destinationSource,
        page: 1,
        query: query,
        filterList: const [],
      ).future,
    );
    // A copy: the search provider caches this list for other screens.
    final candidates = [...?pages?.list];
    if (candidates.isEmpty) continue;
    final (selected, score) = _selectBestCandidate(
      manga: manga,
      queries: queries,
      candidates: candidates,
    );
    if (best == null || score > best.selectedScore) {
      best = MassMigrationSearchResult(
        queries: queries,
        usedQuery: query,
        candidates: candidates,
        selected: selected,
        selectedScore: score,
      );
    }
    // A shorter query is only worth trying while the match is a weak one.
    if (score >= massMigrationPreselectScore) break;
  }

  return best ??
      MassMigrationSearchResult(queries: queries, candidates: const []);
}

Future<MassMigrationResolvedItem> resolveMassMigrationItem({
  required WidgetRef ref,
  required Manga manga,
  required Source destinationSource,
}) async {
  try {
    final searchResult = await _resolveSearchResult(
      ref: ref,
      manga: manga,
      destinationSource: destinationSource,
    );
    return await _resolveMatchedPreview(
      ref: ref,
      manga: manga,
      destinationSource: destinationSource,
      searchResult: searchResult,
    );
  } catch (error) {
    return _buildErroredResolvedItem(
      sourceItem: manga,
      errorMessage: error.toString(),
    );
  }
}

Future<MassMigrationSearchResult> _resolveSearchResult({
  required WidgetRef ref,
  required Manga manga,
  required Source destinationSource,
}) {
  return findBestMassMigrationMatch(
    ref: ref,
    manga: manga,
    destinationSource: destinationSource,
  );
}

Future<MassMigrationResolvedItem> _resolveMatchedPreview({
  required WidgetRef ref,
  required Manga manga,
  required Source destinationSource,
  required MassMigrationSearchResult searchResult,
}) async {
  final selectedCandidate = searchResult.selected;
  if (selectedCandidate == null) {
    return MassMigrationResolvedItem(
      sourceItem: manga,
      searchResult: searchResult,
    );
  }

  try {
    final preview = await ref.read(
      getDetailProvider(
        url: selectedCandidate.link!,
        source: destinationSource,
      ).future,
    );
    return MassMigrationResolvedItem(
      sourceItem: manga,
      searchResult: searchResult,
      selectedCandidate: selectedCandidate,
      destinationPreview: preview,
      // A weak match is offered but not ticked.
      shouldMigrate: searchResult.selectedScore >= massMigrationPreselectScore,
    );
  } catch (error) {
    return MassMigrationResolvedItem(
      sourceItem: manga,
      searchResult: searchResult,
      selectedCandidate: selectedCandidate,
      errorMessage: error.toString(),
    );
  }
}

MassMigrationResolvedItem _buildErroredResolvedItem({
  required Manga sourceItem,
  required String errorMessage,
}) {
  return MassMigrationResolvedItem(
    sourceItem: sourceItem,
    searchResult: MassMigrationSearchResult(
      queries: buildMassMigrationQueries(sourceItem),
      candidates: const [],
    ),
    errorMessage: errorMessage,
  );
}

List<String> buildMassMigrationQueries(Manga manga) {
  final queries = <String>{};

  void addQuery(String? value) {
    final cleaned = value?.trim();
    if (cleaned == null || cleaned.isEmpty) return;
    queries.add(cleaned);
  }

  addQuery(manga.name);
  for (final track in trackRepository.getAllByMangaId(manga.id)) {
    addQuery(track.title);
  }

  final name = manga.name?.trim();
  if (name != null && name.isNotEmpty) {
    addQuery(name.split(RegExp(r'\s*[:\-|/]\s*')).first);
    final beforeParenthesis = name.split('(').first.trim();
    if (beforeParenthesis.isNotEmpty && beforeParenthesis != name) {
      addQuery(beforeParenthesis);
    }
    final matches = RegExp(r'\(([^)]+)\)').allMatches(name);
    for (final match in matches) {
      addQuery(match.group(1));
    }
  }

  return queries.toList();
}

/// The chapter number [ChapterRecognition] reads out of [chapterName], or null
/// when the name carries no number at all.
///
/// Migration used to do its own extraction, which meant it did not understand
/// decimal chapters, `ch.` notation, or volume and season noise, and it never
/// benefited from fixes to the shared parser.
double? _chapterNumber(String itemTitle, String? chapterName) {
  if (chapterName == null || chapterName.isEmpty) return null;
  // The exact number rather than the sort key, so a chapter 12 on one source
  // does not match a 12.5 on the other and carry the reader's progress onto
  // the wrong one.
  final (_, number) = ChapterRecognition().rawSeasonAndNumber(
    itemTitle,
    chapterName,
  );
  return (number ?? 0) > 0 ? number : null;
}

/// The score at which a match is ticked for migration: the same title, a
/// near match, or most of its words with the same author.
const massMigrationPreselectScore = 60.0;

(MManga, double) _selectBestCandidate({
  required Manga manga,
  required List<String> queries,
  required List<MManga> candidates,
}) {
  final scores = {
    for (final candidate in candidates)
      candidate: scoreMassMigrationCandidate(
        manga: manga,
        queries: queries,
        candidate: candidate,
      ),
  };
  candidates.sort((left, right) => scores[right]!.compareTo(scores[left]!));
  return (candidates.first, scores[candidates.first]!);
}

/// How well [candidate] matches [manga]: 100 for the same title, less for
/// part of it or some of its words, more for the same author or artist.
@visibleForTesting
double scoreMassMigrationCandidate({
  required Manga manga,
  required List<String> queries,
  required MManga candidate,
}) {
  final candidateName = _normalizeTitle(candidate.name);
  if (candidateName.isEmpty) return 0;

  var score = 0.0;
  for (final query in queries) {
    final normalizedQuery = _normalizeTitle(query);
    if (normalizedQuery.isEmpty) continue;
    if (normalizedQuery == candidateName) {
      score = score < 100 ? 100 : score;
      continue;
    }
    if (candidateName.contains(normalizedQuery) ||
        normalizedQuery.contains(candidateName)) {
      final ratio = normalizedQuery.length < candidateName.length
          ? normalizedQuery.length / candidateName.length
          : candidateName.length / normalizedQuery.length;
      score = score < (80 * ratio) ? 80 * ratio : score;
    }
    final tokenScore = _tokenOverlapScore(normalizedQuery, candidateName);
    score = score < tokenScore ? tokenScore : score;
  }

  final sourceAuthor = _normalizeTitle(manga.author);
  final sourceArtist = _normalizeTitle(manga.artist);
  final candidateAuthor = _normalizeTitle(candidate.author);
  final candidateArtist = _normalizeTitle(candidate.artist);
  if (sourceAuthor.isNotEmpty &&
      (sourceAuthor == candidateAuthor || sourceAuthor == candidateArtist)) {
    score += 15;
  }
  if (sourceArtist.isNotEmpty &&
      (sourceArtist == candidateArtist || sourceArtist == candidateAuthor)) {
    score += 10;
  }

  return score;
}

double _tokenOverlapScore(String left, String right) {
  final leftTokens = left.split(' ').where((token) => token.isNotEmpty).toSet();
  final rightTokens = right
      .split(' ')
      .where((token) => token.isNotEmpty)
      .toSet();
  if (leftTokens.isEmpty || rightTokens.isEmpty) return 0;
  final overlap = leftTokens.intersection(rightTokens).length;
  return (overlap / leftTokens.union(rightTokens).length) * 70;
}

/// Keeps letters and digits of any script, lowercased, with single spaces:
/// a Japanese or Chinese title used to come out empty and match nothing.
String _normalizeTitle(String? value) {
  return value
          ?.toLowerCase()
          .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
          .replaceAll(RegExp(r'\b(the|a|an)\b'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim() ??
      '';
}
