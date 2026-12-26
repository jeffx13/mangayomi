import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/settings/sync/storage_books.dart';
import 'package:mangayomi/services/sync/storage/book_files.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/modules/title/providers/export_metadata.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/modules/library/widgets/library_dialogs.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shiori/shiori.dart';

enum DetailAction {
  refresh(Symbols.refresh_rounded),
  setCategories(Symbols.label_rounded),
  share(Symbols.share_rounded),
  migrate(Symbols.swap_horiz_rounded),
  massMigration(Symbols.move_up_rounded),
  extensionSettings(Symbols.extension_rounded),
  exportMetadata(Symbols.ios_share_rounded),
  markFinished(Symbols.task_alt_rounded),
  markNotFinished(Symbols.remove_done_rounded),
  keepOnDevice(Symbols.download_for_offline_rounded),
  deleteFiles(Symbols.delete_rounded);

  const DetailAction(this.icon);
  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    refresh => l10n.refresh,
    setCategories => l10n.set_categories,
    share => l10n.share,
    migrate => l10n.migrate,
    massMigration => l10n.mass_migration_title,
    extensionSettings => l10n.extension_settings,
    exportMetadata => l10n.export_metadata,
    markFinished => l10n.book_mark_finished,
    markNotFinished => l10n.book_mark_not_finished,
    keepOnDevice => l10n.keep_on_this_device,
    deleteFiles => l10n.delete_file_everywhere,
  };
}

Future<void> openTitleWebsite(BuildContext context, Manga manga) async {
  final source = getSource(manga.lang!, manga.source!, manga.sourceId);
  final baseUrl = source?.baseUrl;
  if (source == null || baseUrl == null) {
    botToast(context.l10n.source_not_installed_named(manga.source ?? ''));
    return;
  }
  final link = manga.link!.getUrlWithoutDomain;
  final url = baseUrl.endsWith('/') && link.startsWith('/')
      ? baseUrl + link.substring(1)
      : !baseUrl.endsWith('/') && !link.startsWith('/')
      ? '$baseUrl/$link'
      : '$baseUrl$link';
  await context.push(
    '/mangawebview',
    extra: <String, dynamic>{
      'url': url,
      'sourceId': source.id.toString(),
      'title': manga.name!,
    },
  );
}

Future<void> handleDetailOverflowAction({
  required DetailAction value,
  required BuildContext context,
  required WidgetRef ref,
  required Manga manga,
  required bool isLocalArchive,
  required void Function(bool) checkForUpdate,
}) async {
  final l10n = l10nLocalizations(context)!;
  Source? installedSource() => getSource(
    manga.lang!,
    manga.source!,
    manga.sourceId,
    installedOnly: true,
  );
  switch (value) {
    case DetailAction.refresh:
      checkForUpdate(true);
      break;
    case DetailAction.setCategories:
      showCategorySelectionDialog(
        context: context,
        ref: ref,
        itemType: manga.itemType,
        singleManga: manga,
      );
      break;
    case DetailAction.share:
      final source = installedSource();
      if (source == null) return;
      final url = "${source.baseUrl}${manga.link!.getUrlWithoutDomain}";
      final box = context.findRenderObject() as RenderBox?;
      shareOrCopy(
        ShareParams(
          text: url,
          sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
        ),
      );
      break;
    case DetailAction.migrate:
      context.push("/migrate", extra: manga);
      break;
    case DetailAction.extensionSettings:
      final source = installedSource();
      if (source == null) return;
      context.push('/extension_detail', extra: source);
      break;
    case DetailAction.exportMetadata:
      try {
        final result = await FilePicker.getDirectoryPath(
          linuxOptions: const LinuxOptions(lockParentWindow: true),
        );
        if (result != null) {
          final headers = isLocalArchive
              ? null
              : ref.read(
                  headersProvider(
                    source: manga.source!,
                    lang: manga.lang!,
                    sourceId: manga.sourceId,
                  ),
                );
          await exportMangaMetadata(
            manga: manga,
            directory: Directory(result),
            headers: headers,
          );
          botToast(l10n.exported);
        }
      } catch (e) {
        botToast(l10n.failed_to_export_metadata(e));
      }
      break;
    case DetailAction.markFinished || DetailAction.markNotFinished:
      final read = value == DetailAction.markFinished;
      markWithUndo(
        ProviderScope.containerOf(context, listen: false),
        manga.chapters,
        read: read,
        said: (l10n) =>
            read ? l10n.book_marked_finished : l10n.book_marked_not_finished,
      );
      break;
    case DetailAction.massMigration:
      context.push("/massMigration", extra: (manga.itemType, manga));
      break;
    case DetailAction.deleteFiles:
      if (!await confirmDeleteLocalFiles(context, manga)) return;
      // Read before the title and its chapters are gone.
      final kept = ref.read(bookFilesProvider).lying;
      final stored = [
        for (final book in BookFiles.libraryBooks().values)
          if (book.mangaId == manga.id && kept.containsKey(book.path))
            book.path,
      ];
      if (await deleteLocalTitle(manga) && context.mounted) {
        await offerStorageRemoval(context, ref, manga.name ?? '', stored);
        if (context.mounted) context.pop();
      }
      break;
    case DetailAction.keepOnDevice:
      // Apps can't pin a file in iCloud Drive; only Files can.
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => ShioriDialog(
          title: l10n.keep_on_this_device,
          content: Text(l10n.keep_books_downloaded_tip),
          actions: [
            ShioriButton(
              label: l10n.ok,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
      );
      break;
  }
}
