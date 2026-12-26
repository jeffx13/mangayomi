import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

/// Before the page's transaction, which takes the rows and cannot take files.
Future<void> deleteDownloadedFilesOf(Map<String, dynamic> tombstones) async {
  final chapters = <Chapter>[
    for (final id in (tombstones['chapters'] as List? ?? []))
      ?chapterRepository.getByClientId(id as int),
  ];
  for (final id in (tombstones['manga'] as List? ?? [])) {
    final manga = mangaRepository.getByClientId(id as int);
    if (manga != null) {
      chapters.addAll(chapterRepository.getAllByMangaId(manga.id));
    }
  }
  for (final chapter in chapters) {
    if (downloadRepository.getById(chapter.id!) == null) continue;
    chapter.manga.value = mangaRepository.findById(chapter.mangaId!);
    // Files that cannot be reached must not hold back the rows' deletion.
    try {
      await chapter.deleteDownloadedFiles();
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'sync_apply');
    }
  }
}

// Straight through the collection: not recorded as this device's own change.
void applyDeletions(Map<String, dynamic> tombstones) {
  for (final clientId in (tombstones['categories'] as List? ?? [])) {
    final row = categoryRepository.getByClientId(clientId as int);
    if (row == null) continue;
    // Not this device's own change, so no stamp: nothing goes back up.
    categoryRepository.unassignSync(row.id!);
    categoryRepository.deleteSync(row.id!);
  }
  for (final clientId in (tombstones['manga'] as List? ?? [])) {
    final row = mangaRepository.getByClientId(clientId as int);
    if (row != null) mangaRepository.deleteWithChildrenSync(row.id!);
  }
  for (final clientId in (tombstones['chapters'] as List? ?? [])) {
    final row = chapterRepository.getByClientId(clientId as int);
    if (row == null) continue;
    downloadRepository.deleteSync(row.id!);
    chapterRepository.deleteSync(row.id!);
  }
  for (final clientId in (tombstones['tracks'] as List? ?? [])) {
    final row = trackRepository.getByClientId(clientId as int);
    if (row != null) trackRepository.deleteSync(row.id!);
  }
  for (final clientId in (tombstones['histories'] as List? ?? [])) {
    final row = historyRepository.getByClientId(clientId as int);
    if (row != null) historyRepository.deleteSync(row.id!);
  }
  for (final clientId in (tombstones['updates'] as List? ?? [])) {
    final row = updateRepository.getByClientId(clientId as int);
    if (row != null) updateRepository.deleteSync(row.id!);
  }
  for (final clientId in (tombstones['words'] as List? ?? [])) {
    final row = vocabularyRepository.getByClientId(clientId as int);
    if (row != null) vocabularyRepository.deleteSync(row.id!);
  }
}
