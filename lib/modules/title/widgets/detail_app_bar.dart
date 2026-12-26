import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/detail_overflow_actions.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/download_quick_menu.dart';
import 'package:mangayomi/modules/title/widgets/new_chapter_bell.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/modules/widgets/selection_app_bar.dart';
import 'package:mangayomi/modules/widgets/tv_menu.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class DetailAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final Manga manga;
  final ItemType itemType;
  final bool isLocalArchive;

  /// The chapters as filtered and sorted, for "select all".
  final List<Chapter> chapters;

  final NotifierProvider<Notifier<double>, double> offsetProvider;
  final Future<void> Function(BuildContext context, List<Chapter> chapters)
  onDownload;
  final Future<void> Function(DetailAction action) onOverflowAction;

  const DetailAppBar({
    super.key,
    required this.manga,
    required this.itemType,
    required this.isLocalArchive,
    required this.chapters,
    required this.offsetProvider,
    required this.onDownload,
    required this.onOverflowAction,
  });

  @override
  Size get preferredSize => Size.fromHeight(AppBar().preferredSize.height);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final isLongPressed = ref.watch(isLongPressedStateProvider);
    final chapterList = ref.watch(chaptersListStateProvider);
    final checkCategoryList =
        ref
            .watch(getMangaCategorieStreamProvider(itemType: itemType))
            .asData
            ?.value
            .isNotEmpty ??
        false;

    // Menu entries in order, null for a divider.
    List<DetailAction?> actions() => [
      DetailAction.refresh,
      if (manga.favorite! && checkCategoryList) DetailAction.setCategories,
      if (!isLocalArchive) DetailAction.share,
      if (isBookTitle(manga))
        isBookFinished(manga.chapters)
            ? DetailAction.markNotFinished
            : DetailAction.markFinished,
      null,
      DetailAction.migrate,
      DetailAction.massMigration,
      null,
      if (!isLocalArchive) DetailAction.extensionSettings,
      DetailAction.exportMetadata,
      if (isIOS && manga.source == 'local') DetailAction.keepOnDevice,
      if (manga.source == 'local') DetailAction.deleteFiles,
    ];

    if (isLongPressed) {
      ChaptersListState selection() =>
          ref.read(chaptersListStateProvider.notifier);
      return SelectionAppBar(
        count: chapterList.length,
        // Each chapter inside a file of sound stands for the whole file.
        label: isAudioTitle(manga) ? l10n.n_files(chapterList.length) : null,
        onClose: () {
          selection().clear();
          ref.read(isLongPressedStateProvider.notifier).update(false);
        },
        onAll: () => selection().selectMany(chapters),
        onBetween: () {
          final start = chapters.indexWhere(selection().isSelected);
          final end = chapters.lastIndexWhere(selection().isSelected);
          if (start < 0 || end <= start) return;
          selection().selectMany(chapters.sublist(start, end + 1));
        },
        onInvert: () => selection().invert(chapters),
      );
    }
    return AppBar(
      title: ref.watch(offsetProvider.select((val) => val > 200))
          ? Text(
              manga.name!,
              style: context.shiori.text.section.copyWith(
                color: context.shiori.color.fg,
              ),
            )
          : null,
      backgroundColor: ref.watch(offsetProvider.select((val) => val == 0.0))
          ? Colors.transparent
          : context.shiori.color.ink0,
      actions: [
        if (!isLocalArchive && !isTv) ...[
          DownloadQuickMenu(
            itemType: itemType,
            manga: manga,
            onDownload: onDownload,
          ),
        ],
        NewChapterBell(manga: manga),
        if (isTv)
          Builder(
            builder: (context) {
              final entries = actions().whereType<DetailAction>().toList();
              return IconButton(
                tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                icon: const Icon(Symbols.more_vert_rounded),
                onPressed: () async {
                  final picked = await showTvMenu(
                    context,
                    title: manga.name ?? '',
                    options: [
                      for (final e in entries) TvMenuOption(e.label(l10n)),
                    ],
                  );
                  if (picked != null) {
                    await onOverflowAction(entries[picked]);
                  }
                },
              );
            },
          )
        else
          ShioriMenuButton(
            tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
            items: [
              for (final a in actions())
                if (a == null)
                  null
                else
                  ShioriMenuItem(
                    label: a.label(l10n),
                    icon: a.icon,
                    onSelected: () => onOverflowAction(a),
                  ),
            ],
          ),
      ],
    );
  }
}
