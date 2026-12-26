import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'statistics_provider.g.dart';

class StatisticsData {
  final int totalItems;
  final int totalChapters;
  final int readChapters;
  final int completedItems;

  /// Books of the library read to the end.
  final int finishedBooks;
  final int downloadedItems;
  final int totalReadingTimeSeconds;

  /// What of that time went into titles in the library.
  final int libraryReadingTimeSeconds;

  const StatisticsData({
    required this.totalItems,
    required this.totalChapters,
    required this.readChapters,
    required this.completedItems,
    required this.finishedBooks,
    required this.downloadedItems,
    required this.totalReadingTimeSeconds,
    required this.libraryReadingTimeSeconds,
  });
}

@riverpod
Future<StatisticsData> getStatistics(
  Ref ref, {
  required ItemType itemType,
}) async {
  // Counted in Isar: loading every chapter ran Android out of memory.

  final totalItems = await mangaRepository.countFavoritesByItemType(itemType);

  final totalChapters = await chapterRepository.countByFavoriteItemType(
    itemType,
  );

  final readChapters = await chapterRepository.countReadByFavoriteItemType(
    itemType,
  );

  final downloadedCount = await downloadRepository
      .countDownloadedByFavoriteItemType(itemType);

  // Completed by its source, with chapters and none unread.
  final completedFavouriteIds = await mangaRepository.getCompletedFavoriteIds(
    itemType,
  );

  final finished = await Future.wait([
    for (final id in completedFavouriteIds)
      () async {
        final total = await chapterRepository.countedByMangaIdAsync(id);
        if (total == 0) return false;
        return await chapterRepository.countUnreadByMangaId(id) == 0;
      }(),
  ]);
  final completedItems = finished.where((done) => done).length;

  final finishedBooks = itemType != ItemType.novel
      ? 0
      : mangaRepository
            .getFavoritesByItemType(itemType)
            .where((m) => isBookTitle(m) && isBookFinished(m.chapters))
            .length;

  final totalReadingTimeSeconds = await readingSeconds(itemType);
  final libraryReadingTimeSeconds = await readingSeconds(
    itemType,
    inLibrary: true,
  );

  return StatisticsData(
    totalItems: totalItems,
    totalChapters: totalChapters,
    readChapters: readChapters,
    completedItems: completedItems,
    finishedBooks: finishedBooks,
    downloadedItems: downloadedCount,
    totalReadingTimeSeconds: totalReadingTimeSeconds,
    libraryReadingTimeSeconds: libraryReadingTimeSeconds,
  );
}

/// The time spent on [itemType], summed from that one column of the history.
Future<int> readingSeconds(ItemType itemType, {bool inLibrary = false}) async {
  final times = await historyRepository.getReadingTimesByItemType(
    itemType,
    inLibrary: inLibrary,
  );
  return times.fold<int>(0, (sum, v) => sum + (v ?? 0));
}
