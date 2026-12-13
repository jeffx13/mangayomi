import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/archive_reader/models/models.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/local_books/local_directory_resolver.dart';
import 'package:mangayomi/services/local_books/epub_package.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/archive_reader/providers/archive_reader_providers.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/utils/manga_cover_actions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
export 'package:mangayomi/utils/manga_cover_actions.dart'
    show Uint8ListExtensions;
part 'local_archive.g.dart';

@riverpod
Future importArchivesFromFile(
  Ref ref,
  Manga? mManga, {
  required ItemType itemType,
  required bool init,
  bool splitChapters = true,
}) async {
  final keepAlile = ref.keepAlive();
  try {
    List<PlatformFile> files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: switch (itemType) {
        ItemType.manga => ['cbz', 'zip'],
        ItemType.anime => ['mp4', 'mov', 'avi', 'flv', 'wmv', 'mpeg', 'mkv'],
        ItemType.novel => bookExtensions,
      },
      linuxOptions: const LinuxOptions(lockParentWindow: true),
    );
    // New books and volumes go into the books folder, where the scanner reads
    // them, as on every device using that folder.
    if (files.isNotEmpty && mManga == null && itemType != ItemType.anime) {
      await importIntoBooksFolder(ref, [
        for (final file in files)
          if (file.path != null) file.path!,
      ]);
    } else if (files.isNotEmpty) {
      final dateNow = DateTime.now().millisecondsSinceEpoch;
      final manga =
          mManga ??
          Manga(
            favorite: true,
            source: 'archive',
            author: '',
            itemType: itemType,
            genre: [],
            imageUrl: '',
            lang: '',
            link: '',
            name: _getName(files.first.path!),
            dateAdded: dateNow,
            lastUpdate: dateNow,
            status: Status.unknown,
            description: '',
            isLocalArchive: true,
            artist: '',
            updatedAt: dateNow,
            sourceId: null,
          );

      for (var file in files.reversed) {
        if (manga.id == null) await mangaRepository.save(manga);
        final mangaId = manga.id!;
        final path = await _keepImported(file.path!, mangaId);
        (String, LocalExtensionType, Uint8List, String)? data =
            itemType == ItemType.manga
            ? await ref.watch(getArchivesDataFromFileProvider(path).future)
            : null;
        String name = _getName(path);

        if (init) {
          if (itemType == ItemType.manga) {
            manga.customCoverImage = data!.$3.getCoverImage;
          }
        }
        final book = itemType == ItemType.novel && isEpubFile(path)
            ? await readEpubStructureInIsolate(path)
            : null;
        await mangaRepository.writeTransactionAsync(() async {
          await mangaRepository.putAsync(manga);
          final List<Chapter> chapters = [];
          if (book != null) {
            if (book.cover?.getCoverImage case final cover?) {
              await mangaRepository.putAsync(manga..customCoverImage = cover);
            }
            final rows = splitChapters
                ? book.chapterRows
                : const <EpubChapterRow>[];
            for (final (i, row) in rows.indexed) {
              chapters.add(
                Chapter(
                    mangaId: mangaId,
                    name: row.name,
                    archivePath: path,
                    url: row.id,
                    number: i + 1,
                    updatedAt: DateTime.now().millisecondsSinceEpoch,
                  )
                  ..depth = row.depth
                  ..manga.value = manga,
              );
            }
            if (rows.isEmpty) {
              // The whole book as one chapter.
              chapters.add(
                Chapter(
                  mangaId: mangaId,
                  name: book.title.isEmpty ? name : book.title,
                  archivePath: path,
                  updatedAt: DateTime.now().millisecondsSinceEpoch,
                )..manga.value = manga,
              );
            }
          } else {
            chapters.add(
              Chapter(
                name: itemType == ItemType.manga ? data!.$1 : name,
                archivePath: itemType == ItemType.manga ? data!.$4 : path,
                mangaId: manga.id,
                updatedAt: DateTime.now().millisecondsSinceEpoch,
              )..manga.value = manga,
            );
          }
          for (final chapter in chapters) {
            await chapterRepository.putAsync(chapter);
            await chapter.manga.save();
          }
        });
      }
      if (itemType == ItemType.novel) {
        await numberBookFilesAsOne(manga, await getAllLocalFolders());
      }
    }
    keepAlile.close();
    return "";
  } catch (e) {
    keepAlile.close();
    rethrow;
  }
}

/// Imports a file opened in Mangayomi from Files or another app into the
/// books folder. [path] is the copy iOS made in its own folder in tmp
/// (ios/Runner/AppDelegate.swift, OpenedFiles); it is removed afterwards.
@riverpod
Future<Manga?> openedFile(Ref ref, String path) async {
  final keepAlive = ref.keepAlive();
  try {
    return await importIntoBooksFolder(ref, [path]);
  } finally {
    keepAlive.close();
    final handover = p.dirname(path);
    if (p.basename(p.dirname(handover)) == 'Opened') {
      try {
        await Directory(handover).delete(recursive: true);
      } catch (_) {}
    }
  }
}

/// Puts [paths] into the books folder (Add new books to): one file as a
/// title on its own, several in their own folder as one title, as the
/// scanner reads them. Then scans them and adds the title to the library.
/// Null when the books folder can't be reached.
Future<Manga?> importIntoBooksFolder(Ref ref, List<String> paths) async {
  if (paths.isEmpty) return null;
  paths = [
    for (final path in paths)
      await FileSystemEntity.isDirectory(path)
          ? await packEpubFolder(path)
          : path,
  ];
  final folder = await getBooksFolder();
  final folderPath = folder?.path;
  if (folder == null || folderPath == null) return null;
  final root = (await resolveLocalDirectoryPath(
    folderPath,
    logContext: 'importIntoBooksFolder',
  )).path;
  final dir = paths.length == 1 ? root : p.join(root, _getName(paths.first));
  await Directory(dir).create(recursive: true);
  final placed = [for (final path in paths) await _place(path, dir)];
  await scanLocalFolders(ref);
  final link = getLocalVirtualPath(
    LocalFolder(name: folder.name, path: root),
    paths.length == 1 ? placed.single : dir,
  );
  final folders = await getAllLocalFolders();
  final manga = (await mangaRepository.getAllLocal())
      .where((m) => localVirtualPathFromStoredPath(m.link, folders) == link)
      .firstOrNull;
  if (manga != null && manga.favorite != true) {
    await mangaRepository.save(manga..favorite = true);
  }
  return manga;
}

/// Where a file imported into a title is kept: not the picker's temporary
/// copy, which iOS clears, but the app's own storage (`imports/<title id>`,
/// next to the scanned `local` folder). A file picked in place (on desktop)
/// stays where it is.
Future<String> _keepImported(String source, int mangaId) async {
  if (!await _isTemporary(source)) return source;
  final storage = await StorageProvider().getDefaultDirectory();
  if (storage == null) return source;
  final dir = p.join(storage.path, 'imports', '$mangaId');
  await Directory(dir).create(recursive: true);
  return _place(source, dir);
}

/// Titles imported earlier point at the picker's temporary copy, which iOS
/// clears: moves each file still there to the app's own storage, once.
/// Files already gone are left as they are.
Future<void> keepEarlierImports() async {
  for (final manga in mangaRepository.getLocalArchive()) {
    if (manga.source != 'archive' || manga.id == null) continue;
    final moved = <String, String>{};
    final changed = <Chapter>[];
    for (final chapter in chapterRepository.getAllByMangaId(manga.id)) {
      final path = chapter.archivePath ?? '';
      if (path.isEmpty || !await _isTemporary(path)) continue;
      var kept = moved[path];
      if (kept == null) {
        if (!await File(path).exists()) continue;
        kept = moved[path] = await _keepImported(path, manga.id!);
      }
      changed.add(chapter..archivePath = kept);
    }
    if (changed.isNotEmpty) await chapterRepository.putAll(changed);
  }
}

/// Whether [path] is a copy the app was given (by the picker, or by Files
/// through Open in) in its temporary folder or Documents/Inbox.
Future<bool> _isTemporary(String path) async {
  String plain(String path) =>
      path.startsWith('/private/') ? path.substring('/private'.length) : path;
  final file = plain(path);
  final temporary = plain((await getTemporaryDirectory()).path);
  final documents = plain((await getApplicationDocumentsDirectory()).path);
  return p.isWithin(temporary, file) ||
      // iOS's tmp, where the pickers and Open in put their copies
      // (getTemporaryDirectory is Library/Caches there).
      (Platform.isIOS && p.isWithin(plain(Directory.systemTemp.path), file)) ||
      p.isWithin(p.join(documents, 'Inbox'), file);
}

/// Puts [source] into [dir] under its own name, numbered if another file
/// has it ("Book 2.epub"). A file there with the same name and size, or one
/// iCloud Drive keeps off the device, counts as the same file. Temporary
/// copies are moved; anything else is copied.
Future<String> _place(String source, String dir) async {
  final name = p.basenameWithoutExtension(source);
  final extension = p.extension(source);
  final temporary = await _isTemporary(source);
  final size = await File(source).length();
  var target = p.join(dir, '$name$extension');
  for (var n = 2; ; n++) {
    final there = File(target);
    final same =
        LocalDirectoryAccess.notDownloaded.contains(target) ||
        (await there.exists() && await there.length() == size);
    if (same) {
      if (temporary) await _remove(source);
      return target;
    }
    if (!await there.exists()) break;
    target = p.join(dir, '$name $n$extension');
  }
  if (temporary) {
    try {
      await File(source).rename(target);
      return target;
    } on FileSystemException {
      // Another volume, like iCloud Drive: copied below.
    }
  }
  await File(source).copy(target);
  if (temporary) await _remove(source);
  return target;
}

Future<void> _remove(String path) async {
  try {
    await File(path).delete();
  } catch (_) {}
}

String _getName(String path) {
  return path
      .split('/')
      .last
      .split("\\")
      .last
      .replaceAll(
        RegExp(
          r'\.(mp4|mov|avi|flv|wmv|mpeg|mkv|cbz|zip|cbt|tar|epub|mobi|azw3|azw|fb2|fbz)$',
        ),
        '',
      );
}
