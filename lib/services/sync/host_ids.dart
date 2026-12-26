import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';

/// The `*Remap` maps of [response]: the host has these rows under other ids,
/// and ours would go up as duplicates. Inside the page's transaction.
void takeHostIds(Map<String, dynamic> response) {
  void remap(String key, void Function(int from, int to) take) =>
      (response[key] as Map?)?.forEach(
        (from, to) => take(int.parse(from as String), to as int),
      );
  remap('categoryClientIdRemap', _takeCategoryId);
  remap('mangaClientIdRemap', _takeMangaId);
  remap('chapterClientIdRemap', _takeChapterId);
  remap('wordClientIdRemap', _takeWordId);
  remap('trackClientIdRemap', _takeTrackId);
}

void _takeCategoryId(int from, int to) {
  final category = categoryRepository.getByClientId(from);
  if (category == null || categoryRepository.getByClientId(to) != null) {
    return;
  }
  categoryRepository.putSync(category..clientId = to);
}

void _takeMangaId(int from, int to) {
  final manga = mangaRepository.getByClientId(from);
  // Two of ours under one id are deleted together, and an older host takes
  // one title in two languages for the same.
  if (manga == null || mangaRepository.getByClientId(to) != null) return;
  mangaRepository.putSync(manga..clientId = to);
}

void _takeChapterId(int from, int to) {
  final chapter = chapterRepository.getByClientId(from);
  if (chapter == null) return;
  // An older host takes a book's next volume, whose sections have the same
  // ids, for the one it knows.
  final holder = chapterRepository.getByClientId(to);
  if (holder != null &&
      !mayBeOneFile(holder.archivePath ?? '', chapter.archivePath ?? '')) {
    return;
  }
  chapterRepository.putSync(chapter..clientId = to);
}

void _takeWordId(int from, int to) {
  final word = vocabularyRepository.getByClientId(from);
  if (word == null || vocabularyRepository.getByClientId(to) != null) return;
  vocabularyRepository.putSync(word..clientId = to);
}

void _takeTrackId(int from, int to) {
  final track = trackRepository.getByClientId(from);
  if (track == null || trackRepository.getByClientId(to) != null) return;
  trackRepository.putSync(track..clientId = to);
}
