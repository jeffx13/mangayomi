import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_folder_edits.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// A file or image folder found in a title's folder: its stamp ('' when
/// iCloud Drive keeps it off the device) and modification time.
typedef FoundFile = ({
  String path,
  bool imageFolder,
  String virtualPath,
  String stamp,
  int? modified,
});

/// [entity] as a scan found it, or null when it is gone.
Future<FoundFile?> foundFile(
  FileSystemEntity entity,
  String virtualPath,
  bool imageFolder,
) async {
  try {
    final stat = await entity.stat();
    final exists = stat.type != FileSystemEntityType.notFound;
    final listed = listedFile(
      exists: exists,
      offDevice: LocalDirectoryAccess.notDownloaded.contains(entity.path),
      size: stat.size,
      modified: exists ? stat.modified.millisecondsSinceEpoch : null,
    );
    if (listed == null) return null;
    return (
      path: entity.path,
      imageFolder: imageFolder,
      virtualPath: virtualPath,
      stamp: listed.stamp,
      modified: listed.modified,
    );
  } catch (_) {
    return null;
  }
}

/// A title found in a scan, with what its folder holds: saved once its
/// chapters are read.
class TitlePlan {
  TitlePlan(this.manga, this.path);

  Manga manga;

  /// The title's virtual path.
  final String path;

  bool changed = false;
  final found = <FoundFile>[];

  /// Rows that came with the title when it moved to this folder.
  final moved = <Chapter>[];
}

/// [chapters] by the virtual path of their file; one without is left out.
Map<String, List<Chapter>> chaptersByFile(
  Iterable<Chapter> chapters,
  List<LocalFolder> localFolders,
) {
  final byPath = <String, List<Chapter>>{};
  for (final c in chapters) {
    if ((c.archivePath ?? '').isEmpty) continue;
    final path = localVirtualPathFromStoredPath(c.archivePath, localFolders);
    byPath.putIfAbsent(path, () => []).add(c);
  }
  return byPath;
}

/// The local titles and chapters already saved, read once per scan.
class SavedTitles {
  SavedTitles._(
    this.mangas,
    this.chaptersByManga,
    this.chapterStamps,
    this.shadowed,
  );

  final Map<String, Manga> mangas;
  final Map<int, List<Chapter>> chaptersByManga;

  /// The files and folders that are chapters already, by virtual path, each
  /// with the stamp it was last read with.
  final Map<String, String?> chapterStamps;

  /// Second rows of a title that were read or are in the library, so not
  /// dropped: kept off the Local page.
  final Set<int> shadowed;

  List<Chapter> chaptersOf(Manga manga) =>
      chaptersByManga[manga.id] ?? const <Chapter>[];

  /// Of two rows for one file (a scan and a sync that met, or a folder renamed
  /// onto one that left), an unused one is dropped.
  static Future<SavedTitles> load(List<LocalFolder> localFolders) async {
    final mangas = await mangaRepository.getAllLocal();
    final chapters = await chapterRepository.getAllByMangaIds(
      mangas.map((m) => m.id),
    );
    final chaptersByManga = <int, List<Chapter>>{};
    for (final chap in chapters) {
      chaptersByManga.putIfAbsent(chap.mangaId!, () => []).add(chap);
    }
    final rows = [
      for (final m in mangas)
        (
          id: m.id!,
          link: localVirtualPathFromStoredPath(m.link!, localFolders),
          favorite: m.favorite == true,
          used: titleHasProgress(m, chaptersByManga[m.id] ?? const <Chapter>[]),
        ),
    ];
    final (:keep, :drop, :shadowed) = oneRowPerTitle(rows);
    final byId = {for (final m in mangas) m.id!: m};
    if (drop.isNotEmpty) {
      AppLogger.log('[local] dropping ${drop.length} second rows of a title');
      await mangaRepository.wipeMangas([for (final id in drop) byId[id]!]);
    }
    return SavedTitles._(
      {
        for (final MapEntry(key: link, value: id) in keep.entries)
          link: byId[id]!,
      },
      chaptersByManga,
      {
        for (final c in chapters)
          localVirtualPathFromStoredPath(c.archivePath, localFolders):
              c.fileStamp,
      },
      shadowed,
    );
  }
}
