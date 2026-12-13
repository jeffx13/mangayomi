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

/// How many local titles sit under [folder].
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

/// Renames the folder of every title under [from] to [to], and of their
/// chapters' files, in one transaction. Progress and the library are not
/// touched.
Future<void> renameFolderRows(String from, String to) async {
  final mangas = await _titlesIn(from);
  if (mangas.isEmpty) return;
  final chapters = await chapterRepository.getAllByMangaIds(
    mangas.map((m) => m.id),
  );
  for (final m in mangas) {
    m.link = rebaseFolder(m.link!, from, to);
  }
  final moved = [
    for (final c in chapters)
      if ((c.archivePath ?? '').isNotEmpty) c,
  ];
  for (final c in moved) {
    c.archivePath = rebaseFolder(c.archivePath!, from, to);
  }
  await mangaRepository.writeTransaction(() {
    mangaRepository.putAllSync(mangas);
    chapterRepository.putAllSync(moved);
  });
}

/// Deletes the titles under [folder] that nobody added to the library or
/// opened: what a scan of a wrong pick created.
Future<void> forgetUnusedTitles(String folder) async {
  final unused = [
    for (final m in await _titlesIn(folder))
      if (m.favorite != true) m,
  ];
  if (unused.isEmpty) return;
  final chapters = await chapterRepository.getAllByMangaIds(
    unused.map((m) => m.id),
  );
  final byTitle = <int?, List<Chapter>>{};
  for (final c in chapters) {
    byTitle.putIfAbsent(c.mangaId, () => []).add(c);
  }
  final wipe = [
    for (final m in unused)
      if (!titleHasProgress(m, byTitle[m.id] ?? const [])) m,
  ];
  if (wipe.isNotEmpty) await mangaRepository.wipeMangas(wipe);
}
