import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/services/local_books/scan_writes.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/default_category.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/import_rules.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/archive_reader/models/models.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/local_books/local_directory_resolver.dart';
import 'package:mangayomi/services/local_books/epub_package.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/place_file.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart' show isStoredId;
import 'package:mangayomi/utils/localized_message.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/archive_reader/providers/archive_reader_providers.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/utils/manga_cover_actions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shiori/shiori.dart';
export 'package:mangayomi/utils/manga_cover_actions.dart'
    show Uint8ListExtensions;
part 'local_archive.g.dart';

/// The endings the app's backups and Mihon's family's go by; Kotatsu's are zips.
const backupExtensions = ['backup', 'tachibk', 'gz'];

Future<List<PlatformFile>> pickImportFiles(
  ItemType itemType, {
  bool backups = false,
}) => FilePicker.pickFiles(
  type: FileType.custom,
  allowedExtensions: [
    // Android knows no type for theirs: this lets such files be picked.
    if (backups) ...[...backupExtensions, if (isAndroid) 'bin'],
    ...switch (itemType) {
      ItemType.manga => ['cbz', 'zip'],
      ItemType.anime => [
        'mp4',
        'mov',
        'avi',
        'flv',
        'wmv',
        'mpeg',
        'mkv',
        ...audioExtensions,
      ],
      ItemType.novel => bookExtensions,
    },
  ],
  linuxOptions: const LinuxOptions(lockParentWindow: true),
);

/// What an import of books made of the files: those [picked], or else ones
/// asked for now.
@riverpod
Future<ImportResult> importArchivesFromFile(
  Ref ref,
  Manga? mManga, {
  required ItemType itemType,
  bool splitChapters = true,
  List<PlatformFile>? picked,
}) async {
  final keepAlile = ref.keepAlive();
  try {
    var result = const ImportResult();
    final files = picked ?? await pickImportFiles(itemType);
    // New books, volumes and audiobooks go into the books folder, where the
    // scanner reads them, as on every device using that folder.
    if (files.isNotEmpty &&
        mManga == null &&
        (itemType != ItemType.anime ||
            files.every((f) => isAudioFile(f.path ?? '')))) {
      final paths = [
        for (final file in files)
          if (file.path != null) file.path!,
      ];
      result = await importIntoBooksFolder(
        ref,
        paths,
        series: await askVolumes(paths),
      );
    } else if (files.isNotEmpty) {
      final dateNow = DateTime.now().millisecondsSinceEpoch;
      final manga =
          mManga ??
          Manga(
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
      if (mManga == null) putInLibrary(manga);

      await fillTitle(manga, () async {
        for (var file in files.reversed) {
          if (!isStoredId(manga.id)) await mangaRepository.save(manga);
          final mangaId = manga.id!;
          final path = await keepImported(file.path!, mangaId);
          (String, LocalExtensionType, Uint8List, String)? data =
              itemType == ItemType.manga
              ? await ref.watch(getArchivesDataFromFileProvider(path).future)
              : null;
          String name = _getName(path);

          final book = itemType == ItemType.novel && hasSections(path)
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
      });
      if (itemType == ItemType.novel) {
        await numberBookFilesAsOne(manga, await getAllLocalFolders());
      }
      if (mManga == null) result = ImportResult(titles: [manga]);
    }
    keepAlile.close();
    return result;
  } catch (e) {
    keepAlile.close();
    rethrow;
  }
}

/// Gives [title] the files [import] keeps and reads. A title made for them goes
/// again when none could be taken.
Future<void> fillTitle(Manga title, Future<void> Function() import) async {
  final isNew = !isStoredId(title.id);
  try {
    await import();
  } catch (_) {
    if (isNew &&
        isStoredId(title.id) &&
        chapterRepository.countByMangaId(title.id) == 0) {
      await mangaRepository.delete(title.id!);
      await deleteKeptCopies(title.id!);
    }
    rethrow;
  }
}

/// Each of [paths] is a copy under Opened (OpenedFiles.swift, OpenedFiles.kt),
/// removed after the import.
@riverpod
Future<ImportResult> openedFiles(
  Ref ref,
  List<String> paths, {
  String? series,
}) async {
  final keepAlive = ref.keepAlive();
  try {
    return await importIntoBooksFolder(ref, paths, series: series);
  } finally {
    keepAlive.close();
    for (final path in paths) {
      await discardHandover(path);
    }
  }
}

/// Removes the copy of an opened file made for the app (OpenedFiles.swift,
/// OpenedFiles.kt); a file anywhere else is left alone.
Future<void> discardHandover(String path) async {
  final handover = p.dirname(path);
  if (p.basename(p.dirname(handover)) != 'Opened') return;
  try {
    await Directory(handover).delete(recursive: true);
  } catch (_) {}
}

/// What an import into the books folder came to.
class ImportResult {
  const ImportResult({
    this.titles = const [],
    this.alreadyThere = const [],
    this.unreadable = const [],
    this.unreachable,
  });

  final List<Manga> titles;

  final List<String> alreadyThere;

  final List<String> unreadable;

  /// The name of the books folder when it could not be reached: nothing was
  /// added.
  final String? unreachable;

  /// What the reader should be told, or null when all went well.
  String? get message {
    final lines = [
      if (unreachable case final folder?)
        localizedMessage((l) => l.book_not_added(folder)),
      if (unreadable.isNotEmpty)
        localizedMessage(
          (l) => l.local_books_unreadable(unreadable.join(', ')),
        ),
      if (alreadyThere.isNotEmpty)
        localizedMessage((l) => l.book_already_there(alreadyThere.join(', '))),
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }

  bool get failed => unreachable != null || unreadable.isNotEmpty;
}

void reportImport(ImportResult result) {
  final message = result.message;
  if (message == null) return;
  botToast(
    message,
    tone: result.failed ? ShioriToastTone.error : ShioriToastTone.info,
    second: 6,
    maxLines: 3,
  );
}

/// The title to import [paths] under as volumes, asked when they look like a
/// series or one album; null for separate books.
Future<String?> askVolumes(List<String> paths, {BuildContext? context}) async {
  var series = seriesOf([for (final path in paths) p.basename(path)]);
  // Tracks are often named by their number alone.
  if (series == null && paths.length > 1 && paths.every(isAudioFile)) {
    series = await sharedAlbum(paths);
  }
  context ??= navigatorKey.currentContext;
  if (series == null || context == null || !context.mounted) return null;
  final l10n = l10nLocalizations(context)!;
  final one = await showShioriConfirm(
    context,
    title: l10n.import_volumes_title,
    message: l10n.import_volumes_msg(paths.length, series),
    confirmLabel: l10n.import_volumes_one,
    cancelLabel: l10n.import_volumes_separate,
  );
  return one ? series : null;
}

/// Each as a title of its own, or with [series] as volumes in one folder. An
/// unreadable book is not kept; an unreachable folder is never created.
Future<ImportResult> importIntoBooksFolder(
  Ref ref,
  List<String> paths, {
  String? series,
}) async {
  if (paths.isEmpty) return const ImportResult();
  paths = [
    for (final path in paths)
      await FileSystemEntity.isDirectory(path)
          ? await packEpubFolder(path)
          : path,
  ];
  final folder = await getBooksFolder();
  final folderPath = folder?.path;
  if (folder == null || folderPath == null) {
    return ImportResult(unreachable: folder?.name ?? '');
  }
  final resolved = await resolveLocalDirectoryPath(
    folderPath,
    logContext: 'importIntoBooksFolder',
  );
  final own = await getLocalLibrary();
  // The app's own folder is made when the first book comes.
  if (!resolved.probe.exists &&
      !(own != null && p.equals(own.path, folderPath))) {
    return ImportResult(unreachable: folder.name);
  }
  final root = resolved.path;
  final dir = series == null ? root : p.join(root, fileSafeName(series));
  final madeDir = !await Directory(dir).exists();
  await Directory(dir).create(recursive: true);
  final placed = <({String path, bool existed})>[];
  // Books one of the folders already holds: their titles, and their names.
  final saved = <int>[];
  final savedNames = <String>[];
  final savedFiles = series == null ? await _savedFiles() : null;
  try {
    for (final path in paths) {
      final id = savedFiles == null
          ? null
          : await _savedTitleOf(path, savedFiles);
      if (id != null) {
        saved.add(id);
        savedNames.add(p.basename(path));
        if (await _isTemporary(path)) await _discard([path], dir, false);
        continue;
      }
      placed.add(await _place(path, dir));
    }
  } catch (_) {
    await _discard(
      [
        for (final f in placed)
          if (!f.existed) f.path,
      ],
      dir,
      madeDir,
    );
    rethrow;
  }
  final unreadable = (await scanLocalFolders(ref)).toSet();
  final folders = await getAllLocalFolders();
  final locals = await mangaRepository.getAllLocal();
  final home = LocalFolder(name: folder.name, path: root);
  // As the scan left them; one it dropped as a second row is gone.
  final titles = [
    for (final m in locals)
      if (saved.contains(m.id)) m,
  ];
  final failed = <String>[];
  final discard = <String>[];
  for (final file in placed) {
    final link = getLocalVirtualPath(home, series == null ? file.path : dir);
    final manga = locals
        .where((m) => localVirtualPathFromStoredPath(m.link, folders) == link)
        .firstOrNull;
    if (unreadable.contains(p.basename(file.path)) || manga == null) {
      failed.add(p.basename(file.path));
      if (!file.existed) discard.add(file.path);
    } else if (!titles.any((t) => t.id == manga.id)) {
      titles.add(manga);
    }
  }
  await _discard(discard, dir, madeDir);
  for (final manga in titles) {
    if (manga.favorite != true) {
      putInLibrary(manga);
      await mangaRepository.save(manga);
    }
  }
  return ImportResult(
    titles: titles,
    alreadyThere: [
      ...savedNames,
      for (final file in placed)
        if (file.existed && !failed.contains(p.basename(file.path)))
          p.basename(file.path),
    ],
    unreadable: failed,
  );
}

/// The files of the saved local titles, by name: each one's path in its
/// folder and its title's id.
Future<Map<String, Map<String, int>>> _savedFiles() async {
  final locals = await mangaRepository.getAllLocal();
  final byName = <String, Map<String, int>>{};
  for (final c in await chapterRepository.getAllByMangaIds(
    locals.map((m) => m.id),
  )) {
    final file = c.archivePath ?? '';
    if (file.isEmpty || c.mangaId == null) continue;
    byName.putIfAbsent(p.basename(file), () => {})[file] = c.mangaId!;
  }
  return byName;
}

/// The saved title holding the same book (name and bytes) in any folder, so
/// that importing it again adds that title, not a copy.
Future<int?> _savedTitleOf(
  String source,
  Map<String, Map<String, int>> savedFiles,
) async {
  final files = savedFiles[p.basename(source)] ?? const {};
  for (final MapEntry(key: file, value: id) in files.entries) {
    final path = await resolveLocalArchivePath(file);
    final offDevice = LocalDirectoryAccess.notDownloaded.contains(path)
        ? await LocalDirectoryAccess.fileSize(path) ?? -1
        : null;
    if (await sameFile(source, path, offDeviceSize: offDevice)) return id;
  }
  return null;
}

/// Deletes the copies an import made of books that could not be read, and the
/// folder it made for them once it is empty.
Future<void> _discard(List<String> files, String dir, bool madeDir) async {
  for (final file in files) {
    try {
      await File(file).delete();
    } catch (_) {}
  }
  try {
    if (madeDir && Directory(dir).listSync().isEmpty) {
      await Directory(dir).delete();
    }
  } catch (_) {}
}

/// The picker's copy is temporary, which iOS clears, so it goes to
/// `imports/<id>`; a file picked in place (desktop) stays.
Future<String> keepImported(String source, int mangaId) async {
  if (!await _isTemporary(source)) return source;
  final storage = await StorageProvider().getDefaultDirectory();
  if (storage == null) return source;
  final dir = p.join(storage.path, 'imports', '$mangaId');
  await Directory(dir).create(recursive: true);
  return (await _place(source, dir)).path;
}

/// False when some copies stay: Windows holds on to a file that is open.
Future<bool> deleteKeptCopies(int mangaId) async {
  final storage = await StorageProvider().getDefaultDirectory();
  if (storage == null) return true;
  final dir = Directory(p.join(storage.path, 'imports', '$mangaId'));
  try {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    return true;
  } on FileSystemException {
    return false;
  }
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

Future<({String path, bool existed})> _place(String source, String dir) async =>
    placeFile(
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
          r'\.(mp4|mov|avi|flv|wmv|mpeg|mkv|cbz|zip|cbt|tar|epub|mobi|azw3|azw|fb2|fbz|'
          r'm4b|m4a|mp3|aac|ogg|opus|flac)$',
          caseSensitive: false,
        ),
        '',
      );
}
