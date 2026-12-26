import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

void markUpdates(
  BuildContext context,
  ItemType kind,
  Iterable<Chapter> chapters, {
  required bool read,
}) => markWithUndo(
  ProviderScope.containerOf(context, listen: false),
  // The list's own copies change with what is stored, also by Undo.
  chapterRepository.getAllByIds([for (final c in chapters) c.id!]).nonNulls,
  read: read,
  said: (l10n) => kind.markedAs(l10n, read: read),
);

Future<void> showUpdateMenu(
  BuildContext context,
  Manga manga,
  List<Chapter> chapters,
) {
  final l10n = context.l10n;
  final read = bulkChapterTargetReadState(chapters);
  final only = chapters.length == 1 ? chapters.single : null;
  final bookmarked = only?.isBookmarked ?? false;
  return showShioriSheet<void>(
    context,
    title: [?manga.name, ?only?.name].join(' · '),
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShioriSettingRow(
          autofocus: isTv,
          icon: read ? Symbols.done_all_rounded : Symbols.remove_done_rounded,
          title: manga.itemType.markAs(l10n, read: read),
          onTap: () {
            Navigator.pop(sheet);
            markUpdates(context, manga.itemType, chapters, read: read);
          },
        ),
        if (only != null)
          ShioriSettingRow(
            icon: bookmarked
                ? Symbols.bookmark_remove_rounded
                : Symbols.bookmark_add_rounded,
            title: bookmarked ? l10n.remove_bookmark : l10n.bookmark,
            onTap: () {
              Navigator.pop(sheet);
              only.setBookmarked(!bookmarked);
              chapterRepository.setBookmarked(only.id!, !bookmarked);
            },
          ),
      ],
    ),
  );
}
