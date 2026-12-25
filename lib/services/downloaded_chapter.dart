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

/// Exactly one of [archive] and [pagesDirectory] is set.
class DownloadedChapter {
  /// The `.cbz` holding every page of the chapter.
  final File? archive;

  /// The folder holding one `padIndex(i).jpg` per page.
  final Directory? pagesDirectory;

  /// Empty for an [archive], whose pages are known once unpacked.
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

/// The name of [chapter]'s files, with its id where [downloadNamedById].
String downloadName(Chapter chapter, {bool? namedById}) {
  final plain = _plainName(chapter);
  return namedById ?? downloadNamedById(chapter)
      ? '$plain [${chapter.id}]'
      : plain;
}

/// Decided when the download started ([Download.namedById]); before that, a
/// namesake under the plain name owns those files.
bool downloadNamedById(Chapter chapter, {Iterable<Chapter>? ofTitle}) {
  if (chapter.id == null) return false;
  final record = downloadRepository.getById(chapter.id!);
  return record?.namedById ??
      (record?.isDownload != true && namesakeHoldsPlainName(chapter, ofTitle));
}

String _plainName(Chapter chapter) =>
    (chapter.name ?? '').replaceForbiddenCharacters(' ');

/// The name of the folder of [chapter]'s pages or text.
String chapterFolderName(Chapter chapter, {bool? namedById}) {
  final scanlator = chapter.scanlator?.isNotEmpty ?? false
      ? "${chapter.scanlator!.replaceForbiddenCharacters('_')}_"
      : "";
  final folder =
      (scanlator + (chapter.name ?? '').replaceForbiddenCharacters('_').trim())
          .limitUtf8Bytes(maxFileNameStemBytes);
  // Only dots or spaces would name the title's folder or its parent, as Windows
  // drops trailing ones.
  if (RegExp(r'^[ .]*$').hasMatch(folder)) return 'chapter_${chapter.id}';
  return namedById ?? downloadNamedById(chapter)
      ? '$folder [${chapter.id}]'
      : folder;
}

/// How the folder of video segments still to be joined begins, for chapter
/// [chapterId].
String segmentFolderPrefix(int? chapterId) => '.tmp_hls_${chapterId}_';

/// What a download of a chapter can leave in its title's folder: the names of
/// its files and folders, and how those of its video segments begin.
typedef DownloadNames = ({
  List<String> files,
  List<String> folders,
  String segments,
});

/// [ofTitle], the chapters of the title, is read once by a caller that names
/// many.
DownloadNames downloadNames(
  Chapter chapter, {
  bool? namedById,
  Iterable<Chapter>? ofTitle,
}) {
  final byId = namedById ?? downloadNamedById(chapter, ofTitle: ofTitle);
  final name = downloadName(chapter, namedById: byId);
  final raw = chapter.name;
  return (
    files: [
      '$name.cbz',
      '$name.mp4',
      '$name.mp4.part',
      '$name.mp4.part.meta',
      '$name.danmaku.json',
      // The raw name older builds saved plain-named downloads under.
      if (!name.endsWith(' [${chapter.id}]') && raw != null) ...[
        '$raw.cbz',
        '$raw.html',
      ],
    ],
    folders: [
      '${name}_subtitles',
      downloadedSoundFolder(name),
      chapterFolderName(chapter, namedById: byId),
    ],
    segments: segmentFolderPrefix(chapter.id),
  );
}

/// Whether a namesake has a record under the plain name.
bool namesakeHoldsPlainName(Chapter chapter, [Iterable<Chapter>? ofTitle]) {
  final name = _plainName(chapter);
  return (ofTitle ?? chapterRepository.getAllByMangaId(chapter.mangaId)).any((
    c,
  ) {
    if (c.id == chapter.id || _plainName(c) != name) return false;
    final record = downloadRepository.getById(c.id!);
    return record != null && record.namedById != true;
  });
}

/// The folder next to a downloaded video, named [name], for the separate sound
/// track its source gave with it.
String downloadedSoundFolder(String name) => '$name$soundFolderSuffix';

const soundFolderSuffix = '_audiotrack';

/// Next to the video, under its name.
Future<Directory> downloadedSubtitlesDirectory(Chapter episode) async {
  final directories = await downloadedMangaDirectories(episode);
  final name = downloadName(episode);
  final directory = directories.firstWhere(
    (d) => File(p.join(d.path, '$name.mp4')).existsSync(),
    orElse: () => directories.first,
  );
  return Directory(p.join(directory.path, '${name}_subtitles'));
}

/// The earlier download folders after a move from [from] to [to].
List<String> earlierLocationsAfterMove(
  List<String> earlier, {
  required String from,
  required String to,
}) => [
  for (final location in {...earlier, from})
    if (location != to) location,
];

/// The current folder first, then earlier ones: written to the first alone,
/// deleted from all.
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

/// For finding only: 0.8.6 and 0.8.7 saved to a local folder, whose files may
/// as well be the person's own, so nothing is deleted there.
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

/// Null when nothing complete is on disk.
Future<DownloadedChapter?> findDownloadedChapter(Chapter chapter) async {
  final chapterId = chapter.id;
  if (chapterId == null || chapter.name == null) return null;

  // A page folder may be partial, so only the record says it is finished; an
  // archive is written once, from the whole folder.
  final isComplete = downloadRepository.getById(chapterId)?.isDownload ?? false;
  final namedById = downloadNamedById(chapter);
  final chapterDirectory = await StorageProvider().getMangaChapterDirectory(
    chapter,
    namedById: namedById,
  );
  if (chapterDirectory == null) return null;

  final name = downloadName(chapter, namedById: namedById);
  return findDownloadedChapterIn(
    await downloadedMangaDirectories(chapter),
    // A plain-named archive may use the raw name an older reader rebuilt.
    chapterName: name == _plainName(chapter) ? chapter.name! : name,
    chapterDirectoryName: p.basename(chapterDirectory.path),
    isComplete: isComplete,
  );
}

/// [isComplete] gates the page folder, not the archive.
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

/// The downloader replaces forbidden characters in the name, a colon say.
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

/// Stops at the first gap, and gives none if a page lies past it. Listed once,
/// as asking for each page froze the app.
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
