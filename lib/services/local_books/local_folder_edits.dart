/// Changes to the saved titles that follow from a change to a local folder.
library;

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';

Future<List<Manga>> _titlesIn(String folder) async => [
  for (final m in await mangaRepository.getAllLocal())
    if (folderOf(m.link ?? '') == folder) m,
];

Future<int> countFolderTitles(String folder) async =>
    (await _titlesIn(folder)).length;

/// Whether the reader did anything in [manga]: opened it, or read, marked or
/// annotated one of its [chapters].
bool titleHasProgress(Manga manga, Iterable<Chapter> chapters) =>
    (manga.lastRead ?? 0) > 0 ||
    chapters.any(
      (c) => chapterHasProgress(
        isRead: c.isRead,
        lastPageRead: c.lastPageRead,
        position: c.position,
        annotations: c.annotations,
        isBookmarked: c.isBookmarked,
      ),
    );

/// Moves titles' and chapters' paths from [from] to [to] in one transaction;
/// progress and the library stay.
Future<void> renameFolderRows(String from, String to) =>
    mangaRepository.writeTransactionAsync(() async {
      final mangas = await _titlesIn(from);
      if (mangas.isEmpty) return;
      final moved = [
        for (final c in await chapterRepository.getAllByMangaIds(
          mangas.map((m) => m.id),
        ))
          if ((c.archivePath ?? '').isNotEmpty)
            c..archivePath = rebaseFolder(c.archivePath!, from, to),
      ];
      for (final m in mangas) {
        await mangaRepository.putAsync(
          m..link = rebaseFolder(m.link!, from, to),
        );
      }
      await chapterRepository.putAllAsync(moved);
    });

/// Those of [titles] that nobody added to the library or opened.
Future<List<Manga>> _unused(Iterable<Manga> titles) async {
  final outside = titles.where((m) => m.favorite != true).toList();
  if (outside.isEmpty) return outside;
  final byTitle = <int?, List<Chapter>>{};
  for (final c in await chapterRepository.getAllByMangaIds(
    outside.map((m) => m.id),
  )) {
    byTitle.putIfAbsent(c.mangaId, () => []).add(c);
  }
  return [
    for (final m in outside)
      if (!titleHasProgress(m, byTitle[m.id] ?? const [])) m,
  ];
}

/// Deletes the [_unused] titles under [folder]: what a scan of a wrong pick
/// created.
Future<void> forgetUnusedTitles(String folder) async {
  final wipe = await _unused(await _titlesIn(folder));
  if (wipe.isNotEmpty) await mangaRepository.wipeMangas(wipe);
}

/// Whether replacing the library loses nothing: no title is in it, and none
/// the scans found, which the next one finds again, was ever opened.
Future<bool> nothingToLose() async {
  if (mangaRepository.countFavorites() > 0) return false;
  // A file that was only played is no title of the person's.
  final local = [
    for (final manga in mangaRepository.getLocalArchive())
      if (manga.source != openedVideoSource) manga,
  ];
  return local.every((m) => m.source == 'local') &&
      (await _unused(local)).length == local.length;
}
