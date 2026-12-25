import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/modules/library/widgets/library_dialogs.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/download_quick_menu.dart';
import 'package:mangayomi/modules/downloads/providers/queue_next_downloads.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/modules/widgets/selection_app_bar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:shiori/shiori.dart';

void clearLibrarySelection(WidgetRef ref) {
  ref.read(mangasListStateProvider.notifier).clear();
  ref.read(isLongPressedStateProvider.notifier).update(false);
}

class LibrarySelectionAppBar extends ConsumerWidget
    implements PreferredSizeWidget {
  const LibrarySelectionAppBar({
    super.key,
    required this.itemType,
    required this.entries,
  });

  final ItemType itemType;

  /// The titles on screen, as filtered, searched and sorted.
  final List<Manga> entries;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(mangasListStateProvider);
    final list = ref.read(mangasListStateProvider.notifier);
    return SelectionAppBar(
      count: selected.length,
      onClose: () => clearLibrarySelection(ref),
      onAll: () {
        for (final manga in entries) {
          list.selectAll(manga);
        }
      },
      onBetween: () {
        final first = entries.indexWhere((m) => selected.contains(m.id));
        final last = entries.lastIndexWhere((m) => selected.contains(m.id));
        if (first < 0) return;
        for (var i = first + 1; i < last; i++) {
          list.selectAll(entries[i]);
        }
      },
      onInvert: () {
        for (final manga in entries) {
          list.selectSome(manga);
        }
        if (ref.read(mangasListStateProvider).isEmpty) {
          ref.read(isLongPressedStateProvider.notifier).update(false);
        }
      },
      more: [
        ShioriMenuItem(
          label: '${context.l10n.download}…',
          icon: Symbols.download_rounded,
          onSelected: () => _download(context, ref),
        ),
      ],
    );
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final labels = downloadChoiceLabels(
      l10n,
      anime: itemType == ItemType.anime,
    );
    final choice = await showShioriChoice<int>(
      context,
      title: l10n.download,
      options: [
        for (final (i, label) in labels.indexed) ShioriChoice(i, label),
      ],
    );
    if (choice == null || !context.mounted) return;
    final titles = [
      for (final id in ref.read(mangasListStateProvider))
        ?mangaRepository.findById(id),
    ];
    clearLibrarySelection(ref);
    final unreadOnly = choice == nextDownloadCounts.length;
    final online = titles.where((m) => !(m.isLocalArchive ?? false));
    // Otherwise it would say that all are downloaded or in the queue.
    if (unreadOnly && online.isNotEmpty && online.every(_readThrough)) {
      botToast(
        itemType == ItemType.anime
            ? l10n.no_unwatched_to_download
            : l10n.no_unread_to_download,
      );
      return;
    }
    await queueNextDownloads(
      container,
      titles,
      count: nextDownloadCounts.elementAtOrNull(choice),
      unreadOnly: unreadOnly,
    );
  }

  static bool _readThrough(Manga manga) {
    final chapters = manga.getChapterListForReading(followSkipSettings: false);
    return chapters.isNotEmpty && chapters.every((c) => c.isRead == true);
  }
}

class LibrarySelectBar extends ConsumerWidget {
  const LibrarySelectBar({super.key, required this.itemType});

  final ItemType itemType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mangaIds = ref.watch(mangasListStateProvider);
    final l10n = context.l10n;
    return BottomSelectBar(
      isVisible: ref.watch(isLongPressedStateProvider),
      actions: [
        ShioriBarAction(
          id: 'categories',
          icon: const Icon(Symbols.label_rounded),
          label: l10n.categories,
          tooltip: l10n.set_categories,
          onPressed: () => showCategorySelectionDialog(
            context: context,
            ref: ref,
            itemType: itemType,
            bulkMangas: [
              for (final id in mangaIds) mangaRepository.getById(id),
            ],
          ),
        ),
        ShioriBarAction(
          id: 'read',
          icon: const Icon(Symbols.done_all_rounded),
          label: itemType.markShort(l10n, read: true),
          tooltip: itemType.markAs(l10n, read: true),
          onPressed: () => _markAll(context, ref, mangaIds, read: true),
        ),
        ShioriBarAction(
          id: 'unread',
          icon: const Icon(Symbols.remove_done_rounded),
          label: itemType.markShort(l10n, read: false),
          tooltip: itemType.markAs(l10n, read: false),
          onPressed: () => _markAll(context, ref, mangaIds, read: false),
        ),
        ShioriBarAction(
          id: 'migrate',
          icon: const Icon(Symbols.swap_horiz_rounded),
          label: l10n.migrate,
          onPressed: () {
            final titles = [
              for (final id in mangaIds) ?mangaRepository.findById(id),
            ];
            clearLibrarySelection(ref);
            context.push('/massMigration', extra: (itemType, null, titles));
          },
        ),
        ShioriBarAction(
          id: 'remove',
          icon: const Icon(Symbols.delete_rounded),
          label: l10n.remove,
          tooltip: l10n.remove_from_library,
          onPressed: () => removeMarkedTitles(context, ref, itemType),
        ),
      ],
    );
  }

  void _markAll(
    BuildContext context,
    WidgetRef ref,
    Set<int> mangaIds, {
    required bool read,
  }) {
    final count = mangaIds.length;
    markWithUndo(
      ProviderScope.containerOf(context, listen: false),
      [for (final id in mangaIds) ...mangaRepository.getById(id).chapters],
      read: read,
      said: (l10n) => switch ((itemType, read)) {
        (ItemType.anime, true) => l10n.titles_marked_seen(count),
        (ItemType.anime, false) => l10n.titles_marked_unseen(count),
        (_, true) => l10n.titles_marked_read(count),
        (_, false) => l10n.titles_marked_unread(count),
      },
    );
    clearLibrarySelection(ref);
  }
}
