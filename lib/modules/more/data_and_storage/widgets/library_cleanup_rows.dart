import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';

/// The actions that remove series from the database: what is not in the
/// library, the library by kind, and the local library. They lived under
/// Browse, which is about sources; they sit with the library's upkeep now.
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
          // Local titles stay: a removed book's record keeps it out of the
          // library, and the next scan brought any other back with its progress
          // lost.
          onTap: () => _wipe(context, ref, [
            for (final manga in mangaRepository.getNonFavorites())
              if (manga.source != 'local') manga,
          ]),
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

/// Removes [mangas] after saying how many, which is the one number the
/// reader needs before an action that can't be undone; with
/// [offerDownloads], their downloaded files too, unless unticked, since
/// nothing would find those files again once the records are gone. With
/// [keepFolderRecords] a title from a local folder is only taken out of the
/// library, keeping its progress.
Future<void> _wipe(
  BuildContext context,
  WidgetRef ref,
  List<Manga> mangas, {
  String? message,
  bool offerDownloads = true,
  bool keepFolderRecords = false,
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
  } else {
    await mangaRepository.wipeMangas(mangas);
  }
  botToast(l10n.cleaned_database(mangas.length));
}
