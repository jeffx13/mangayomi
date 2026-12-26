import 'dart:io';

import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/modules/app_links/open_files.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/downloads_by_title.dart';
import 'package:mangayomi/services/library_removal.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:path/path.dart' as p;
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// The message brings them back: only the downloads are asked about.
Future<void> removeMarkedTitles(
  BuildContext context,
  WidgetRef ref,
  ItemType itemType,
) async {
  final titles = [
    for (final id in ref.read(mangasListStateProvider))
      ?mangaRepository.findById(id),
  ];
  final downloads = downloadsOf({for (final title in titles) title.id!});
  var fromLibrary = true;
  var deleteDownloads = false;
  if (downloads.isNotEmpty) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return StatefulBuilder(
          builder: (context, setState) => ShioriDialog(
            title: l10n.remove_n_titles(titles.length),
            // The dialog has its margin, which the rows would add to.
            content: ListTileTheme.merge(
              contentPadding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShioriSwitchRow(
                    title: l10n.from_library,
                    value: fromLibrary,
                    onChanged: (v) => setState(() => fromLibrary = v),
                  ),
                  ShioriSwitchRow(
                    title: itemType == ItemType.anime
                        ? l10n.downloaded_episodes
                        : l10n.downloaded_chapters,
                    value: deleteDownloads,
                    onChanged: (v) => setState(() => deleteDownloads = v),
                  ),
                ],
              ),
            ),
            actions: [
              ShioriButton.quiet(
                label: l10n.cancel,
                onPressed: () => Navigator.pop(context, false),
              ),
              ShioriButton(
                label: l10n.remove,
                destructive: true,
                onPressed: fromLibrary || deleteDownloads
                    ? () => Navigator.pop(context, true)
                    : null,
              ),
            ],
          ),
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
  }
  ref.read(mangasListStateProvider.notifier).clear();
  ref.read(isLongPressedStateProvider.notifier).update(false);
  await removeTitles(
    titles,
    fromLibrary: fromLibrary,
    downloads: deleteDownloads ? downloads : const [],
  );
}

/// Also removes files iCloud Drive keeps off the device. Never a local folder
/// itself, nor one the files were only kept in, like Downloads on desktop.
Future<({String dir, List<String> failed})> _deleteFiles(Manga manga) async {
  final own = await resolveLocalArchivePath(manga.link ?? '');
  final failed = <String>[];
  final listed = <String>{};
  for (var chapter in manga.chapters) {
    final path = chapter.archivePath;
    if (path == null || path.isEmpty) continue;
    final resolvedPath = await resolveLocalArchivePath(path);
    final dir = p.dirname(resolvedPath);
    // Out of sight behind an unreachable folder is not deleted.
    if (await localFolderProblem(path) != null) {
      failed.add(resolvedPath);
      continue;
    }
    try {
      // On iOS this grants the app access to the folder, as reading it does.
      if (listed.add(dir)) await LocalDirectoryAccess.listDirectory(dir);
      if (FileSystemEntity.isDirectorySync(resolvedPath)) {
        // An image folder inside the title's own folder.
        if (p.isWithin(own, resolvedPath)) {
          Directory(resolvedPath).deleteSync(recursive: true);
        }
        continue;
      }
      final file = File(resolvedPath);
      if (file.existsSync()) file.deleteSync();
      final stub = File(p.join(dir, '.${p.basename(resolvedPath)}.icloud'));
      if (stub.existsSync()) stub.deleteSync();
    } catch (_) {
      failed.add(resolvedPath);
    }
  }
  final dir = FileSystemEntity.isDirectorySync(own) ? own : '';
  return (dir: dir, failed: failed);
}

Future<bool> confirmDeleteLocalFiles(BuildContext context, Manga manga) {
  final l10n = l10nLocalizations(context)!;
  final files = summarizeNames([
    for (final chapter in manga.chapters)
      if ((chapter.archivePath ?? '').isNotEmpty)
        p.basename(chapter.archivePath!),
  ]);
  return showShioriConfirm(
    context,
    title: manga.name ?? '',
    message: l10n.delete_local_files_msg(files),
    confirmLabel: l10n.delete_file_everywhere,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
}

/// False, and the title stays, when a file or its folder is out of reach.
Future<bool> deleteLocalTitle(Manga manga) async {
  final (:dir, :failed) = await _deleteFiles(manga);
  if (failed.isNotEmpty) {
    botToast(
      localizedMessage(
        (l10n) => l10n.local_files_not_deleted(manga.name ?? ''),
      ),
      tone: ShioriToastTone.error,
      second: 6,
      maxLines: 3,
    );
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

/// A single book opens at once; a single title of another kind is offered.
Future<void> showImportLocalDialog(
  BuildContext context,
  WidgetRef ref,
  ItemType itemType,
) async {
  // The page that asked may be gone by the time they are in.
  final container = ProviderScope.containerOf(context, listen: false);
  void Function() hideAdding = () {};
  try {
    final picked = await pickImportFiles(itemType, backups: true);
    final backups = [
      for (final file in picked)
        if (file.path case final path? when isBackupFile(path)) path,
    ];
    if (backups.isNotEmpty) await restoreOpenedBackups(ref, backups);
    final files = [
      for (final file in picked)
        if (!backups.contains(file.path)) file,
    ];
    if (files.isEmpty) return;
    hideAdding = botToast(
      localizedMessage(
        (l10n) => l10n.adding_book(files.map((f) => f.name).join(', ')),
      ),
      second: 3600, // until they are in
    );
    final result = await container.read(
      importArchivesFromFileProvider(
        null,
        itemType: itemType,
        picked: files,
      ).future,
    );
    hideAdding();
    final titles = result.titles;
    Future<void> open() => openImported(container, titles.single);
    if (titles.length == 1 && itemType == ItemType.novel) {
      reportImport(result);
      await open();
    } else if (titles.length == 1) {
      botToast(
        result.message ?? localizedMessage((l10n) => l10n.added_to_library),
        tone: result.failed ? ShioriToastTone.error : ShioriToastTone.info,
        actions: [
          ShioriToastAction(localizedMessage((l10n) => l10n.open), open),
        ],
      );
    } else if (result.message == null && titles.isNotEmpty) {
      botToast(localizedMessage((l10n) => l10n.books_added(titles.length)));
    } else {
      reportImport(result);
    }
  } catch (e, stack) {
    hideAdding();
    toastError(e, stack: stack, source: 'import');
  }
}
