import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';

/// The actions that remove series from the database.
class LibraryCleanupRows extends ConsumerWidget {
  const LibraryCleanupRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShioriSettingRow(
          icon: Symbols.cleaning_services_rounded,
          title: l10n.clean_database,
          subtitle: l10n.clean_database_desc,
          destructive: true,
          // Local titles stay: their records hold reading progress, and the
          // Local page lists them.
          onTap: () => _wipe(context, ref, [
            for (final manga in mangaRepository.getNonFavorites())
              if (manga.source != 'local') manga,
          ], hereOnly: true),
        ),
        ShioriSettingRow(
          icon: Symbols.delete_rounded,
          title: l10n.clear_library,
          subtitle: l10n.clear_library_desc,
          destructive: true,
          onTap: () => _clearLibrary(context, ref),
        ),
        ShioriSettingRow(
          icon: Symbols.folder_delete_rounded,
          title: l10n.clear_local_library,
          subtitle: l10n.clear_local_library_desc,
          destructive: true,
          onTap: () => _wipe(
            context,
            ref,
            mangaRepository.getBySourceLocalOrArchive(),
            message: l10n.clear_local_library_msg,
            offerDownloads: false,
            keepFolderRecords: true,
          ),
        ),
      ],
    );
  }
}

/// Asks which kinds to remove, ticked rather than typed, then removes them.
Future<void> _clearLibrary(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final types = await showShioriMultiChoice<ItemType>(
    context,
    title: l10n.clear_library,
    confirmLabel: l10n.remove,
    options: [
      ShioriChoice(ItemType.manga, l10n.manga),
      ShioriChoice(ItemType.anime, l10n.anime),
      ShioriChoice(ItemType.novel, l10n.novel),
    ],
  );
  if (types == null || types.isEmpty || !context.mounted) return;
  await _wipe(context, ref, mangaRepository.getByItemTypeNames(types));
}

/// [offerDownloads] offers their files too, unfindable once the records go;
/// [keepFolderRecords] keeps a local title's progress; [hereOnly] skips sync.
Future<void> _wipe(
  BuildContext context,
  WidgetRef ref,
  List<Manga> mangas, {
  String? message,
  bool offerDownloads = true,
  bool keepFolderRecords = false,
  bool hereOnly = false,
}) async {
  final l10n = context.l10n;
  var deleteDownloads = offerDownloads;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => ShioriDialog(
        title: l10n.remove_entries_confirm(mangas.length),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message != null) Text(message),
            if (offerDownloads)
              ShioriSwitchRow(
                title: l10n.also_delete_downloads,
                value: deleteDownloads,
                onChanged: (v) => setState(() => deleteDownloads = v),
              ),
          ],
        ),
        actions: [
          ShioriButton.quiet(
            label: l10n.cancel,
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          ShioriButton(
            label: l10n.remove,
            destructive: true,
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    ),
  );
  if (confirmed != true) return;
  if (deleteDownloads) {
    for (final manga in mangas) {
      for (final chapter in chapterRepository.getAllByMangaId(manga.id)) {
        chapter.manga.value = manga;
        await chapter.deleteDownloadedFiles();
      }
    }
  }
  if (keepFolderRecords) {
    // A folder title's record keeps it out of the library at the next scan.
    for (final manga in mangas) {
      await mangaRepository.removeFromLibrary(manga);
    }
  } else if (hereOnly) {
    await mangaRepository.forgetHere(mangas);
  } else {
    await mangaRepository.wipeMangas(mangas);
  }
  for (final manga in mangas) {
    // Only of the records that went: one kept still reads its copies.
    if ((manga.isLocalArchive ?? false) &&
        mangaRepository.findById(manga.id!) == null) {
      await deleteKeptCopies(manga.id!);
    }
  }
  botToast(l10n.cleaned_database(mangas.length));
}
