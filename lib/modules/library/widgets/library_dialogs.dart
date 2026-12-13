import 'dart:io';

import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:path/path.dart' as p;
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// Shows a dialog for deleting selected manga from library and/or device.
void showDeleteMangaDialog({
  required BuildContext context,
  required WidgetRef ref,
  required ItemType itemType,
}) {
  bool deleteFromLib = false;
  bool deleteDownloads = false;
  bool busy = false;
  showDialog(
    context: context,
    builder: (context) {
      return Consumer(
        builder: (context, ref, child) {
          final mangaIdsList = ref.watch(mangasListStateProvider);
          final l10n = l10nLocalizations(context)!;
          final List<Manga> mangasList = [];
          for (var id in mangaIdsList) {
            mangasList.add(mangaRepository.getById(id));
          }
          final hasLocal = mangasList.any((m) => m.isLocalArchive ?? false);
          return StatefulBuilder(
            builder: (context, setState) {
              final anything = deleteFromLib || deleteDownloads;
              return ShioriDialog(
                title: '${l10n.remove} · ${mangasList.length}',
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShioriSwitchRow(
                      title: l10n.from_library,
                      value: deleteFromLib,
                      onChanged: (v) => setState(() => deleteFromLib = v),
                    ),
                    ShioriSwitchRow(
                      title: hasLocal
                          ? l10n.delete_files
                          : itemType != ItemType.anime
                          ? l10n.downloaded_chapters
                          : l10n.downloaded_episodes,
                      subtitle: hasLocal
                          ? l10n.local_files_deleted_everywhere
                          : null,
                      value: deleteDownloads,
                      onChanged: (v) => setState(() => deleteDownloads = v),
                    ),
                  ],
                ),
                actions: [
                  ShioriButton.quiet(
                    label: l10n.cancel,
                    onPressed: () => Navigator.pop(context),
                  ),
                  ShioriButton(
                    label: l10n.remove,
                    destructive: true,
                    onPressed: !anything || busy
                        ? null
                        : () async {
                            setState(() => busy = true);
                            final kept = <String>[];
                            try {
                              for (var manga in mangasList) {
                                final local = manga.isLocalArchive ?? false;
                                // Delete files first: a local title's files are
                                // its chapters, read before its records are
                                // deleted.
                                if (deleteDownloads) {
                                  String mangaDirectory = "";
                                  if (local) {
                                    // For local archives the archive file IS the chapter — there is
                                    // nothing to re-download. So we delete the physical files and
                                    // remove all Isar records, mirroring a full library removal.
                                    final removed = await _deleteImport(manga);
                                    mangaDirectory = removed.dir;
                                    if (removed.failed.isEmpty) {
                                      await mangaRepository.wipeMangas([manga]);
                                    } else {
                                      kept.add(manga.name ?? '');
                                    }
                                  } else {
                                    // Regular manga: delete downloaded files and their download
                                    // records, but leave the manga and chapter metadata intact so
                                    // the user can re-download later.
                                    mangaDirectory = await _deleteDownload(
                                      manga,
                                      mangaDirectory,
                                    );
                                  }
                                  // If the manga's base directory is now empty,
                                  // remove it too so we don't leave orphaned folders on disk.
                                  if (mangaDirectory.isNotEmpty) {
                                    final path = Directory(mangaDirectory);
                                    if (path.existsSync() &&
                                        path.listSync().isEmpty) {
                                      path.deleteSync(recursive: true);
                                    }
                                  }
                                }
                                if (deleteFromLib &&
                                    !(deleteDownloads && local)) {
                                  if (local && manga.source != 'local') {
                                    await _deleteKeptCopies(manga);
                                  }
                                  await mangaRepository.removeFromLibrary(
                                    manga,
                                  );
                                }
                              }
                            } finally {
                              if (context.mounted) {
                                setState(() => busy = false);
                              }
                            }
                            if (kept.isNotEmpty) _toastKept(kept);

                            ref.read(mangasListStateProvider.notifier).clear();
                            ref
                                .read(isLongPressedStateProvider.notifier)
                                .update(false);
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          },
                  ),
                ],
              );
            },
          );
        },
      );
    },
  );
}

/// Deletes the files of a local or imported title (zip, cbz, mp4, epub, an
/// image folder) from its folder (an import only those the app kept in
/// `imports/<id>`), and so from every device sharing it,
/// including files iCloud Drive keeps off the device. Returns the title's
/// own folder for the caller to remove once empty; never a local folder
/// itself, or a folder the files were only kept in, like Downloads on
/// desktop, and the paths it could not delete.
Future<({String dir, List<String> failed})> _deleteImport(Manga manga) async {
  final own = manga.source == 'local'
      ? await resolveLocalArchivePath(manga.link ?? '')
      : null;
  var importDir = '';
  final failed = <String>[];
  final listed = <String>{};
  for (var chapter in manga.chapters) {
    final path = chapter.archivePath;
    if (path == null || path.isEmpty) continue;
    final resolvedPath = await resolveLocalArchivePath(path);
    final dir = p.dirname(resolvedPath);
    // On iOS this grants the app access to the folder, as reading it does.
    if (listed.add(dir)) await LocalDirectoryAccess.listDirectory(dir);
    if (p.basename(p.dirname(dir)) == 'imports' &&
        p.basename(dir) == '${manga.id}') {
      importDir = dir;
    }
    try {
      if (FileSystemEntity.isDirectorySync(resolvedPath)) {
        // An image folder inside the title's own folder.
        if (own != null && p.isWithin(own, resolvedPath)) {
          Directory(resolvedPath).deleteSync(recursive: true);
        }
        continue;
      }
      // A file picked in place (on desktop) is the user's, not the app's.
      if (manga.source != 'local' && importDir != dir) continue;
      final file = File(resolvedPath);
      if (file.existsSync()) file.deleteSync();
      final stub = File(p.join(dir, '.${p.basename(resolvedPath)}.icloud'));
      if (stub.existsSync()) stub.deleteSync();
    } catch (_) {
      failed.add(resolvedPath);
    }
  }
  final dir = own != null && FileSystemEntity.isDirectorySync(own)
      ? own
      : importDir;
  return (dir: dir, failed: failed);
}

/// Deletes the copy the app keeps of an imported title (`imports/<id>`), which
/// its removal from the library would otherwise leave behind.
Future<void> _deleteKeptCopies(Manga manga) async {
  final storage = await StorageProvider().getDefaultDirectory();
  if (storage == null) return;
  final dir = Directory(p.join(storage.path, 'imports', '${manga.id}'));
  try {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  } catch (_) {}
}

void _toastKept(List<String> titles) => botToast(
  localizedMessage((l10n) => l10n.local_files_not_deleted(titles.join(', '))),
  tone: ShioriToastTone.error,
  second: 6,
  maxLines: 3,
);

/// Asks how to remove the local book [manga]: from the library only
/// (false), or also deleting its file from the folder, on every device
/// sharing it (true); null to keep it.
Future<bool?> askRemoveLocalTitle(BuildContext context, Manga manga) {
  final l10n = l10nLocalizations(context)!;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => ShioriDialog(
      title: manga.name ?? '',
      content: Text(l10n.remove_local_title_msg),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(dialogContext),
        ),
        ShioriButton.quiet(
          label: l10n.delete_file_everywhere,
          destructive: true,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
        ShioriButton(
          label: l10n.remove_from_library,
          onPressed: () => Navigator.pop(dialogContext, false),
        ),
      ],
    ),
  );
}

/// Removes the local book [manga] from the library, where the next scan
/// leaves it out, or with [deleteFile] deletes its file and forgets it. False
/// when a file could not be deleted: the title then stays.
Future<bool> removeLocalTitle(Manga manga, {required bool deleteFile}) async {
  if (!deleteFile) {
    await mangaRepository.save(
      manga
        ..favorite = false
        ..dateAdded = 0,
    );
    return true;
  }
  final (:dir, :failed) = await _deleteImport(manga);
  if (failed.isNotEmpty) {
    _toastKept([manga.name ?? '']);
    return false;
  }
  try {
    final folder = Directory(dir);
    if (dir.isNotEmpty && folder.existsSync() && folder.listSync().isEmpty) {
      folder.deleteSync();
    }
  } catch (_) {}
  await mangaRepository.wipeMangas([manga]);
  return true;
}

/// Deletes the downloaded chapter files for a regular (non-local-archive)
/// manga from disk, then cleans up the corresponding Isar download records.
/// Returns the manga's base directory path so the caller can remove the
/// folder if it is left empty.
Future<String> _deleteDownload(Manga manga, String mangaDirectory) async {
  Directory? mangaDir;
  final downloadedIds = (await downloadRepository.getAllIds()).toSet();

  if (downloadedIds.isEmpty) return mangaDirectory;

  for (var chapter in manga.chapters) {
    if (chapter.id == null || !downloadedIds.contains(chapter.id)) continue;

    await chapter.deleteDownloadedFiles();
    if (mangaDirectory.isEmpty) {
      mangaDir ??= await StorageProvider().getMangaMainDirectory(chapter);
      if (mangaDir != null) mangaDirectory = mangaDir.path;
    }
  }
  return mangaDirectory;
}

/// Shows a dialog for importing local files (zip, cbz, epub, video).
void showImportLocalDialog(BuildContext context, ItemType itemType) {
  final l10n = l10nLocalizations(context)!;
  final filesText = switch (itemType) {
    ItemType.manga => ".zip, .cbz",
    ItemType.anime => ".mp4, .mkv, .avi, and more",
    ItemType.novel => bookExtensions.map((e) => '.$e').join(', '),
  };
  bool isLoading = false;
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Consumer(
        builder: (context, ref, child) => PopScope(
          // An import in progress finishes before the dialog goes.
          canPop: !isLoading,
          child: ShioriDialog(
            title: l10n.import_local_file,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Text(filesText)],
            ),
            actions: [
              ShioriButton.quiet(
                label: l10n.cancel,
                onPressed: isLoading ? null : () => Navigator.pop(context),
              ),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(ShioriSpace.s8),
                  child: ShioriLoading.inline(),
                )
              else
                ShioriButton(
                  icon: Symbols.archive_rounded,
                  label: l10n.import_files,
                  onPressed: () async {
                    setState(() => isLoading = true);
                    try {
                      // Watched, not read: the provider is autoDispose.
                      final added = await ref.watch(
                        importArchivesFromFileProvider(
                          itemType: itemType,
                          null,
                        ).future,
                      );
                      if (!added) {
                        botToast(
                          localizedMessage((l10n) => l10n.book_not_added),
                          tone: ShioriToastTone.error,
                        );
                      }
                    } catch (e, stack) {
                      // Report the error and let the dialog close; a failure
                      // used to leave it spinning with Cancel disabled.
                      toastError(e, stack: stack, source: 'local import');
                      if (context.mounted) setState(() => isLoading = false);
                      return;
                    }
                    if (!context.mounted) return;
                    setState(() => isLoading = false);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
