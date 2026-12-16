import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/web_chapter_files.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:path/path.dart' as p;

/// Where a downloaded chapter's pages actually sit on disk.
///
/// Exactly one of [archive] and [pagesDirectory] is set: the downloader writes
/// a single `.cbz` when "save as CBZ archive" is on and deletes the page folder
/// afterwards, and leaves the folder of `001.jpg`, `002.jpg`, … when it is off.
class DownloadedChapter {
  /// The `.cbz` holding every page of the chapter.
  final File? archive;

  /// The folder holding one `padIndex(i).jpg` per page.
  final Directory? pagesDirectory;

  /// The pages of [pagesDirectory], in reading order: see
  /// [listDownloadedPageFiles]. Empty for an [archive], whose pages are only
  /// known once it is unpacked.
  final List<File> pageFiles;

  /// How many pages [pagesDirectory] holds; zero for an [archive].
  int get pageCount => pageFiles.length;

  const DownloadedChapter.fromArchive(File this.archive)
    : pagesDirectory = null,
      pageFiles = const [];

  const DownloadedChapter.fromPages(
    Directory this.pagesDirectory, {
    required this.pageFiles,
  }) : archive = null;
}

/// The file name for [chapter]'s downloaded video, archive, comments and
/// subtitles: its name with forbidden characters replaced by spaces,
/// followed by its id when they carry it ([downloadNamedById]).
String downloadName(Chapter chapter) {
  final plain = _plainName(chapter);
  return downloadNamedById(chapter) ? '$plain [${chapter.id}]' : plain;
}

/// Whether [chapter]'s files carry its id, as its download decided when it
/// started ([Download.namedById]). Before that, whether a same-named chapter's
/// download has the plain name: its files are not this chapter's to read or
/// delete.
bool downloadNamedById(Chapter chapter) {
  if (chapter.id == null) return false;
  final record = downloadRepository.getById(chapter.id!);
  return record?.namedById ??
      (record?.isDownload != true && _namesakeHoldsPlainName(chapter));
}

String _plainName(Chapter chapter) =>
    (chapter.name ?? '').replaceForbiddenCharacters(' ');

/// Whether another chapter of [chapter]'s title with the same name has a
/// download record under the plain name.
bool _namesakeHoldsPlainName(Chapter chapter) {
  final name = _plainName(chapter);
  return chapterRepository.getAllByMangaId(chapter.mangaId).any((c) {
    if (c.id == chapter.id || _plainName(c) != name) return false;
    final record = downloadRepository.getById(c.id!);
    return record != null && record.namedById != true;
  });
}

/// Where a downloaded episode's subtitles are kept: next to its video,
/// under the video's name, in the first of its directories that has the
/// video.
Future<Directory> downloadedSubtitlesDirectory(Chapter episode) async {
  final directories = await downloadedMangaDirectories(episode);
  final name = downloadName(episode);
  final directory = directories.firstWhere(
    (d) => File(p.join(d.path, '$name.mp4')).existsSync(),
    orElse: () => directories.first,
  );
  return Directory(p.join(directory.path, '${name}_subtitles'));
}

/// The earlier download locations ("" is the default folder) once downloads
/// go from [from] to [to]: [from] joins them, and [to] leaves them, being
/// the current one again.
List<String> earlierLocationsAfterMove(
  List<String> earlier, {
  required String from,
  required String to,
}) => [
  for (final location in {...earlier, from})
    if (location != to) location,
];

/// Where downloads of [chapter] are kept: the current download folder's
/// directory, then those of earlier download folders that still exist.
/// Downloads are written to the first alone, and deleted from all of them.
Future<List<Directory>> downloadDirectories(
  Chapter chapter, {
  Settings? settings,
}) async {
  final storage = StorageProvider();
  final directories = <Directory>[
    ?await storage.getMangaMainDirectory(chapter, settings: settings),
  ];
  for (final earlier in await storage.getEarlierDownloadSettings(
    settings: settings,
  )) {
    final directory = await storage.getMangaMainDirectory(
      chapter,
      settings: earlier,
    );
    if (directory != null && directory.existsSync()) directories.add(directory);
  }
  return directories;
}

/// Every directory a download of [chapter] could live in, most likely first.
///
/// The default is `<downloads>/<ItemType>/<source> (LANG)/<manga>/`, in the
/// current download folder and then the earlier ones ([downloadDirectories]).
/// Versions 0.8.6 and 0.8.7 sent downloads to a local folder instead, so
/// anything the user downloaded on those builds is under
/// `<local folder>/<manga>/` and stays there. The location was restored
/// upstream but the files were not moved.
///
/// For finding one only: what is in a local folder may as well be the user's
/// own copy, so a download is deleted from [downloadDirectories] alone.
Future<List<Directory>> downloadedMangaDirectories(
  Chapter chapter, {
  Settings? settings,
}) async {
  final directories = await downloadDirectories(chapter, settings: settings);

  final mangaName = chapter.manga.value?.name;
  if (mangaName == null) return directories;
  for (final folder in await getAllLocalFolders(settings: settings)) {
    final folderPath = folder.path;
    if (folderPath == null || folderPath.isEmpty) continue;
    directories.add(
      Directory(p.join(folderPath, mangaName.replaceForbiddenCharacters('_'))),
    );
  }
  return directories;
}

/// The folder of [chapter]'s downloaded text, in the first download folder
/// that has it ([downloadDirectories]).
Future<Directory?> downloadedTextDirectory(Chapter chapter) async {
  for (final mangaDirectory in await downloadDirectories(chapter)) {
    final directory = await StorageProvider().getMangaChapterDirectory(
      chapter,
      mangaMainDirectory: mangaDirectory,
    );
    if (directory != null && downloadedChapterFile(directory) != null) {
      return directory;
    }
  }
  return null;
}

/// Finds the local copy of [chapter], or null when there is nothing complete on
/// disk to read.
///
/// Callers use this before reaching for the source so that a downloaded chapter
/// opens with the extension uninstalled, the site down, or no connection at
/// all.
Future<DownloadedChapter?> findDownloadedChapter(Chapter chapter) async {
  final chapterId = chapter.id;
  if (chapterId == null || chapter.name == null) return null;

  // The folder is written page by page, so a download still in flight has a
  // partial one; only the Isar record knows it is finished. An archive needs no
  // such check, since it is written once, at the end, from the complete folder.
  final isComplete = downloadRepository.getById(chapterId)?.isDownload ?? false;
  final chapterDirectory = await StorageProvider().getMangaChapterDirectory(
    chapter,
  );
  if (chapterDirectory == null) return null;

  final name = downloadName(chapter);
  return findDownloadedChapterIn(
    await downloadedMangaDirectories(chapter),
    // A plain-named archive may use the raw name an older reader rebuilt.
    chapterName: name == _plainName(chapter) ? chapter.name! : name,
    chapterDirectoryName: p.basename(chapterDirectory.path),
    isComplete: isComplete,
  );
}

/// The local copy in the first of [mangaDirectories] that holds one.
///
/// The chapter's own folder carries the same name under every manga directory,
/// so [chapterDirectoryName] is the basename the downloader gave it and only
/// the parent changes. [isComplete] gates that folder and not the archive, for
/// the reason given in [findDownloadedChapter].
Future<DownloadedChapter?> findDownloadedChapterIn(
  Iterable<Directory> mangaDirectories, {
  required String chapterName,
  required String chapterDirectoryName,
  required bool isComplete,
}) async {
  for (final mangaDirectory in mangaDirectories) {
    final archive = await findChapterArchive(mangaDirectory, chapterName);
    if (archive != null) return DownloadedChapter.fromArchive(archive);

    if (!isComplete) continue;
    final pagesDirectory = Directory(
      p.join(mangaDirectory.path, chapterDirectoryName),
    );
    final pageFiles = await listDownloadedPageFiles(pagesDirectory);
    if (pageFiles.isNotEmpty) {
      return DownloadedChapter.fromPages(pagesDirectory, pageFiles: pageFiles);
    }
  }
  return null;
}

/// The `.cbz` for [chapterName] in [mangaDirectory], under either name it may
/// carry.
///
/// The downloader names it after the chapter with forbidden characters replaced
/// by spaces, while the reader used to rebuild the raw name. That is why a
/// chapter whose title holds a colon never resolved locally and fell through to
/// the network.
Future<File?> findChapterArchive(
  Directory mangaDirectory,
  String chapterName,
) async {
  for (final name in {
    chapterName,
    chapterName.replaceForbiddenCharacters(' '),
  }) {
    final file = File(p.join(mangaDirectory.path, '$name.cbz'));
    if (await file.exists()) return file;
  }
  return null;
}

/// The pages of [directory] the reader can address, in reading order: page
/// `i` under `padIndex(i)` with any of [knownPageImageExtensions], from the
/// first up to the first one missing. A folder with a page file past that
/// gap lost a page, so it is not a complete chapter and gives none.
///
/// The folder is listed once. Looking each page up under each extension took
/// a file-system call apiece, on the thread that draws the app.
Future<List<File>> listDownloadedPageFiles(Directory directory) async {
  if (!await directory.exists()) return const [];
  final names = <String>{
    await for (final entity in directory.list())
      if (entity is File) p.basename(entity.path),
  };
  final pages = <File>[];
  for (var index = 0; ; index++) {
    final base = padIndex(index);
    final extension = knownPageImageExtensions
        .where((extension) => names.contains('$base$extension'))
        .firstOrNull;
    if (extension == null) {
      final laterPage = RegExp(r'^(\d+)(\.\w+)$');
      final hasLaterPage = names.any((name) {
        final match = laterPage.firstMatch(name);
        return match != null &&
            knownPageImageExtensions.contains(match[2]) &&
            (int.tryParse(match[1]!) ?? 0) > index + 1;
      });
      return hasLaterPage ? const [] : pages;
    }
    pages.add(File(p.join(directory.path, '$base$extension')));
  }
}
