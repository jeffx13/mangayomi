import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/services/library_removal.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/main_view/widgets/listening_bar.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// On its own, so that selecting does not rebuild the page and its sorting.
class ChapterSelectionBar extends ConsumerWidget {
  const ChapterSelectionBar({
    super.key,
    required this.manga,
    required this.itemType,
    required this.isLocalArchive,
    required this.onDownload,
  });

  final Manga manga;
  final ItemType itemType;
  final bool isLocalArchive;
  final Future<void> Function(BuildContext context, List<Chapter> chapters)
  onDownload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLongPressed = ref.watch(isLongPressedStateProvider);
    final chap = ref.watch(chaptersListStateProvider);
    bool getLength1 = chap.length == 1;
    final bookmark =
        chap.isEmpty || !chap.every((c) => c.isBookmarked ?? false);
    final markAsRead = bulkChapterTargetReadState(chap);
    bool checkFirstBookmarked = !bookmark;
    bool checkReadBookmarked = !markAsRead;
    final l10n = l10nLocalizations(context)!;
    final downloadedIds =
        ref.watch(downloadedChapterIdsProvider).asData?.value ?? const <int>{};
    final isDownloaded = chap
        .where((c) => downloadedIds.contains(c.id))
        .toSet();
    final pending = ref.watch(pendingDownloadsProvider).asData?.value;
    // Downloaded, or in the queue: Delete takes either away.
    final withDownload = {
      ...isDownloaded,
      for (final c in chap)
        if (pending?.containsKey(c.id) ?? false) c,
    };
    final selection = BottomSelectBar(
      isVisible: isLongPressed,
      actions: [
        ShioriBarAction(
          id: 'bookmark',
          label: checkFirstBookmarked ? l10n.bar_unbookmark : l10n.bookmark,
          tooltip: checkFirstBookmarked ? l10n.remove_bookmark : null,
          icon: Icon(
            checkFirstBookmarked
                ? Symbols.bookmark_remove_rounded
                : Symbols.bookmark_add_rounded,
          ),
          onPressed: () {
            final chapters = ref
                .read(chaptersListStateProvider.notifier)
                .fresh(manga);
            final List<Chapter> updatedChapters = [];
            final now = DateTime.now().millisecondsSinceEpoch;
            for (var chapter in chapters) {
              chapter.setBookmarked(bookmark);
              chapter.updatedAt = now;
              chapter.manga.value = manga;
              updatedChapters.add(chapter);
            }
            chapterRepository.putAllWithManga(updatedChapters, manga);
            ref.read(isLongPressedStateProvider.notifier).update(false);
            ref.read(chaptersListStateProvider.notifier).clear();
          },
        ),
        ShioriBarAction(
          id: 'mark',
          label: itemType.markShort(l10n, read: markAsRead),
          tooltip: itemType.markAs(l10n, read: markAsRead),
          icon: Icon(
            checkReadBookmarked
                ? Symbols.remove_done_rounded
                : Symbols.done_all_rounded,
          ),
          onPressed: () => _mark(
            context,
            ref,
            ref.read(chaptersListStateProvider.notifier).fresh(manga),
            read: markAsRead,
          ),
        ),
        // There from the start, so that no button moves as more are picked.
        if (chap.isNotEmpty)
          ShioriBarAction(
            id: 'previous',
            label: l10n.bar_mark_previous,
            tooltip: itemType == ItemType.anime
                ? l10n.mark_previous_as_seen
                : l10n.mark_previous_as_read,
            icon: const Icon(Symbols.done_rounded),
            onPressed: !getLength1
                ? null
                : () {
                    // By number as filtered, however the list is sorted.
                    final byNumber = manga.getFilteredChapters();
                    final index = byNumber.indexWhere(
                      (c) => c.id == chap.first.id,
                    );
                    _mark(context, ref, [
                      for (final c in byNumber.take(max(index, 0)))
                        if (!(c.isRead ?? false)) c,
                    ], read: true);
                  },
          ),
        // A mixed selection gets both.
        if (!isLocalArchive && isDownloaded.length < chap.length && !isTv)
          ShioriBarAction(
            id: 'download',
            label: l10n.download,
            icon: const Icon(Symbols.download_rounded),
            onPressed: () async {
              await onDownload(
                context,
                ref.read(chaptersListStateProvider.notifier).fresh(manga),
              );
              ref.read(isLongPressedStateProvider.notifier).update(false);
              ref.read(chaptersListStateProvider.notifier).clear();
            },
          ),
        if (isLocalArchive || withDownload.isNotEmpty)
          ShioriBarAction(
            id: 'delete',
            label: l10n.delete,
            icon: const Icon(Symbols.delete_rounded),
            onPressed: () async {
              // A download comes back by Undo; only a local title's chapters,
              // which leave the list, are asked about.
              if (!isLocalArchive) {
                for (final chapter in withDownload) {
                  if (!isDownloaded.contains(chapter)) {
                    await chapter.deleteDownloadedFiles();
                  }
                }
                if (isDownloaded.isNotEmpty) {
                  await deleteDownloadsWithUndo([...isDownloaded]);
                }
                if (!context.mounted) return;
                ref.read(isLongPressedStateProvider.notifier).update(false);
                ref.read(chaptersListStateProvider.notifier).clear();
                return;
              }
              final selectedChapters = ref.read(chaptersListStateProvider);
              final totalChapters = manga.chapters.length;
              final isLastChapters = selectedChapters.length == totalChapters;
              final isAnime =
                  itemType == ItemType.anime && !isAudioTitle(manga);
              final entryType = isAnime ? l10n.episode : l10n.chapter;
              final pluralEntryType = isAnime ? l10n.episodes : l10n.chapters;
              final warningMessage = l10n.delete_last_entries_warning(
                totalChapters,
                entryType,
                pluralEntryType,
              );
              final bar = context;
              showDialog(
                context: context,
                builder: (context) {
                  return ShioriDialog(
                    title: l10n.delete_chapters,
                    content: Text(
                      isLastChapters
                          ? warningMessage
                          : l10n.local_chapters_files_stay,
                      style: isLastChapters
                          ? TextStyle(
                              color: context.shiori.color.error.foreground,
                            )
                          : null,
                    ),
                    actions: [
                      ShioriButton.quiet(
                        label: l10n.cancel,
                        onPressed: () => Navigator.pop(context),
                      ),
                      ShioriButton(
                        label: l10n.delete,
                        destructive: true,
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          // After the page closed, so it shows no vanished row.
                          if (!isLastChapters) {
                            final idsToDelete = selectedChapters
                                .map((c) => c.id!)
                                .toList();
                            await chapterRepository.deleteAll(idsToDelete);
                          }
                          for (final chapter in withDownload) {
                            await chapter.deleteDownloadedFiles();
                          }
                          if (!bar.mounted) return;
                          ref
                              .read(isLongPressedStateProvider.notifier)
                              .update(false);
                          ref.read(chaptersListStateProvider.notifier).clear();
                          navigator.pop();
                          if (isLastChapters) {
                            navigator.pop();
                            Future.delayed(
                              const Duration(milliseconds: 350),
                              () async {
                                await mangaRepository.wipeMangas([manga]);
                                if (manga.source != 'local') {
                                  await deleteKeptCopies(manga.id!);
                                }
                              },
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isLongPressed) const ListeningBar(lowest: true),
        selection,
      ],
    );
  }

  /// The reading places go with the marks, so Undo restores them.
  void _mark(
    BuildContext context,
    WidgetRef ref,
    List<Chapter> chapters, {
    required bool read,
  }) {
    markWithUndo(
      ProviderScope.containerOf(context, listen: false),
      chapters,
      read: read,
      said: (l10n) => itemType.markedAs(l10n, read: read),
    );
    ref.read(isLongPressedStateProvider.notifier).update(false);
    ref.read(chaptersListStateProvider.notifier).clear();
  }
}
