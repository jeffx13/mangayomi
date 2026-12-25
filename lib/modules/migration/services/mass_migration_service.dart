import 'dart:io';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_merge.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';

/// Whether migrating [manga] deletes downloaded chapters of it.
bool hasDownloadsToLose(Manga manga) {
  final ids = [for (final c in manga.chapters) ?c.id];
  return ids.isNotEmpty &&
      downloadRepository.getDownloadedIdsAmong(ids).isNotEmpty;
}

/// Moves [oldManga] onto [destinationSource] in one transaction. Throws when the
/// destination lists no chapters, since the old ones would be lost for nothing.
Future<void> migrateLibraryItem({
  required WidgetRef ref,
  required Manga oldManga,
  required MManga selectedManga,
  required MManga preview,
  required Source destinationSource,
}) async {
  if (preview.chapters?.isEmpty ?? true) {
    throw localizedMessage(
      (l10n) => oldManga.itemType == ItemType.anime
          ? l10n.mass_migration_no_destination_episodes
          : l10n.mass_migration_no_destination_chapters,
    );
  }
  final id = oldManga.id!;
  // Found before the rewrite, since where they live depends on the old source;
  // deleted only once the migration has committed.
  final oldFiles = <Chapter, List<FileSystemEntity>>{};
  for (final chapter in chapterRepository.getAllByMangaId(id)) {
    oldFiles[chapter] = await chapter.downloadedFilesOnDisk();
  }
  final title = await mangaRepository.writeTransaction(() {
    // As stored by now: the copy given was read before the search for a match,
    // and saving it would undo what was done with the title since.
    final title = mangaRepository.getById(id);
    final migrationSnapshot = _captureMigrationSnapshot(title);
    _rewriteMigratedItemMetadata(
      oldManga: title,
      selectedManga: selectedManga,
      preview: preview,
      destinationSource: destinationSource,
    );
    _syncMigratedMangaFromPreview(
      oldManga: title,
      preview: preview,
      destinationSource: destinationSource,
    );
    _restoreMigrationProgress(oldManga: title, snapshot: migrationSnapshot);
    return title;
  });
  for (final e in oldFiles.entries) {
    await e.key.deleteDownloadedEntities(e.value);
    e.key.cancelDownloads(e.key.id);
  }
  // Browsed at its new source before, or in the library from there as well:
  // the title would be here twice.
  final twins = mangaRepository.twinsOf(title, {
    ?selectedManga.link,
    ?title.link,
  });
  if (twins.isNotEmpty) await mergeTitles(title, twins);
  ref.read(updateErrorsProvider.notifier).remove(id);
  ref.invalidate(getMangaDetailStreamProvider(mangaId: id));
}

class _MigrationSnapshot {
  const _MigrationSnapshot({
    required this.chaptersProgress,
    required this.sourceTitle,
    this.historyChapter,
    this.historyDate,
    this.readingSeconds = 0,
  });

  final List<Chapter> chaptersProgress;

  /// The old name: chapter names are parsed with their own title stripped out.
  final String sourceTitle;

  /// The last thing read.
  final Chapter? historyChapter;
  final String? historyDate;
  final int readingSeconds;
}

_MigrationSnapshot _captureMigrationSnapshot(Manga oldManga) {
  final chaptersProgress = <Chapter>[];
  final sourceTitle = oldManga.name ?? '';

  final histories = historyRepository.getAllByMangaIdSortedByDate(oldManga.id);
  final historyChapter = histories.lastOrNull?.chapter.value;
  final historyDate = histories.lastOrNull?.date;
  for (final history in histories) {
    historyRepository.deleteSync(history.id!);
    changedPartRepository.recordRemoval(
      ActionType.removeHistory,
      history.id,
      history.clientId,
    );
  }
  for (final update in updateRepository.getByMangaIds([oldManga.id!])) {
    updateRepository.deleteSync(update.id!);
    changedPartRepository.recordRemoval(
      ActionType.removeUpdate,
      update.id,
      update.clientId,
    );
  }

  for (final chapter in chapterRepository.getAllByMangaId(oldManga.id)) {
    chaptersProgress.add(chapter);
    downloadRepository.deleteSync(chapter.id!);
    chapterRepository.deleteSync(chapter.id!);
    changedPartRepository.recordRemoval(
      ActionType.removeChapter,
      chapter.id,
      chapter.clientId,
    );
  }

  return _MigrationSnapshot(
    chaptersProgress: chaptersProgress,
    sourceTitle: sourceTitle,
    historyChapter: historyChapter,
    historyDate: historyDate,
    readingSeconds: histories.map((h) => h.readingTimeSeconds ?? 0).sum,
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
    ..imageUrl = (previewImageUrl ?? '').isEmpty
        ? previewImageUrl
        : previewImageUrl!.startsWith('http')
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
    // A local title becomes the source's: its new chapters have no files.
    ..isLocalArchive = false
    ..nextUpdate = statedNextUpdate(preview)
    ..lastUpdate = DateTime.now().millisecondsSinceEpoch
    ..updatedAt = DateTime.now().millisecondsSinceEpoch;

  // A cover the local scan found gives way to the source's; one chosen in the
  // app, which has no stamp, stays.
  if (oldManga.coverStamp != null && (oldManga.imageUrl ?? '').isNotEmpty) {
    oldManga
      ..customCoverImage = null
      ..coverStamp = null;
  }

  final mangaId = mangaRepository.putSync(oldManga);
  // A refresh lists a trailer as one; here it would be an episode to watch.
  final previewChapters = (preview.chapters ?? const []).where(
    (c) =>
        oldManga.itemType != ItemType.anime ||
        !ChapterRecognition.namesTrailer(
          oldManga.name ?? '',
          c.name ?? '',
          c.scanlator ?? '',
        ),
  );
  final chapters = previewChapters
      .map(
        (previewChapter) => Chapter(
          name: previewChapter.name ?? '',
          url: previewChapter.url?.trim() ?? '',
          dateUpload: previewChapter.dateUpload ?? '',
          scanlator: previewChapter.scanlator ?? '',
          mangaId: mangaId,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
          isFiller: previewChapter.isFiller,
          thumbnailUrl: previewChapter.thumbnailUrl,
          description: previewChapter.description,
          downloadSize: previewChapter.downloadSize,
          duration: previewChapter.duration,
          number: previewChapter.number,
          isExtra: previewChapter.extra ?? false,
        )..manga.value = oldManga,
      )
      .toList();
  final orderedChapters = setPlaces(oldManga.name ?? '', chapters)
      ? chapters
      : chapters.reversed.toList();
  chapterRepository.putAllSync(orderedChapters);
  for (final chapter in orderedChapters) {
    chapter.manga.saveSync();
  }
}

void _restoreMigrationProgress({
  required Manga oldManga,
  required _MigrationSnapshot snapshot,
}) {
  final replacementFor = chapterReplacements(
    snapshot.sourceTitle,
    snapshot.chaptersProgress,
    oldManga.name ?? '',
    chapterRepository.getAllByMangaId(oldManga.id),
  );
  final updatedChapters = <Chapter>[];
  for (final MapEntry(key: chapter, value: olds)
      in snapshot.chaptersProgress
          .groupListsBy((c) => replacementFor[c.id])
          .entries) {
    if (chapter == null) continue;
    mergeChapterProgress(chapter, olds);
    updatedChapters.add(chapter);
  }
  if (updatedChapters.isNotEmpty) {
    chapterRepository.putAllSync(updatedChapters);
  }

  // Where the new source lacks the chapter last read, the last one read that
  // it has.
  final historyChapter =
      replacementFor[snapshot.historyChapter?.id] ??
      updatedChapters.lastWhereOrNull((c) => c.isRead ?? false);
  if (snapshot.historyChapter != null && historyChapter != null) {
    historyRepository.putSync(
      History(
        mangaId: oldManga.id,
        date:
            snapshot.historyDate ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        itemType: oldManga.itemType,
        chapterId: historyChapter.id,
        readingTimeSeconds: snapshot.readingSeconds,
      )..chapter.value = historyChapter,
    );
  }
}

/// The chapter of [news] for each of [olds], by old id: same number in the series
/// (a season counts where numbers restart), else the same name.
@visibleForTesting
Map<int?, Chapter> chapterReplacements(
  String oldTitle,
  List<Chapter> olds,
  String newTitle,
  List<Chapter> news,
) {
  (int, double)? Function(Chapter) placesIn(String title, List<Chapter> all) {
    final order = ChapterOrder(title, all);
    return (chapter) {
      final key = order.numberOf(chapter);
      if (key == null) return null;
      final (season, number) = ChapterRecognition().seasonAndNumberOf(
        title,
        chapter,
      );
      // A key with no season in it: the numbers run on through the seasons.
      return (key == number ? 1 : math.max(season, 1), number!);
    };
  }

  String name(Chapter c) => ChapterRecognition.plainName(c.name ?? '');
  final oldPlace = placesIn(oldTitle, olds);
  final newPlace = placesIn(newTitle, news);
  final byPlace = news.groupListsBy(newPlace);
  final byName = news.groupListsBy(name);
  return {
    for (final old in olds)
      if (switch (oldPlace(old)) {
            null => null,
            final place => byPlace[place],
          }
          case final sameNumber?)
        old.id:
            sameNumber.firstWhereOrNull((c) => name(c) == name(old)) ??
            sameNumber.first
      else if (byName[name(old)] case [final sameName])
        old.id: sameName,
  };
}
