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
import 'package:mangayomi/services/local_books/place_file.dart';
import 'package:mangayomi/utils/localized_message.dart';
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

/// An imported book that could not be read.
class UnreadableBooksException implements Exception {
  UnreadableBooksException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Puts [paths] into the books folder (Add new books to): one file as a
/// title on its own, several in their own folder as one title, as the
/// scanner reads them. Then scans them and adds the title to the library.
/// Null when the books folder can't be reached; throws if a book can't be
/// read or no title appears for it.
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
  final unreadable = await scanLocalFolders(ref);
  final names = {for (final path in placed) p.basename(path)}
    ..retainAll(unreadable);
  if (names.isNotEmpty) {
    final list = names.join(', ');
    throw UnreadableBooksException(
      localizedMessage((l) => l.local_books_unreadable(list)),
    );
  }
  final link = getLocalVirtualPath(
    LocalFolder(name: folder.name, path: root),
    paths.length == 1 ? placed.single : dir,
  );
  final folders = await getAllLocalFolders();
  final manga = (await mangaRepository.getAllLocal())
      .where((m) => localVirtualPathFromStoredPath(m.link, folders) == link)
      .firstOrNull;
  if (manga == null) {
    final list = placed.map(p.basename).join(', ');
    throw UnreadableBooksException(
      localizedMessage((l) => l.local_books_unreadable(list)),
    );
  }
  if (manga.favorite != true) {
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

/// Whether [path] is a copy the app was given (by the picker, or by Files
/// through Open in) in its temporary folder or Documents/Inbox.
Future<bool> _isTemporary(String path) async {
  final documents = (await getApplicationDocumentsDirectory()).path;
  return isWithinAny(path, [
    (await getTemporaryDirectory()).path,
    // iOS's tmp, where the pickers and Open in put their copies
    // (getTemporaryDirectory is Library/Caches there).
    if (Platform.isIOS) Directory.systemTemp.path,
    p.join(documents, 'Inbox'),
  ]);
}

Future<String> _place(String source, String dir) async => placeFile(
  source,
  dir,
  temporary: await _isTemporary(source),
  notDownloaded: LocalDirectoryAccess.notDownloaded,
);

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
