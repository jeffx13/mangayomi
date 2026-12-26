import 'package:mangayomi/services/library_removal.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/trackers/tell_after_undo.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:shiori/shiori.dart';

class ChapterSwipe extends ConsumerStatefulWidget {
  const ChapterSwipe({
    super.key,
    required this.chapter,
    required this.builder,
    this.enabled = true,
  });

  final Chapter chapter;

  /// Built again as soon as a swipe changes [chapter], before the list reloads.
  final WidgetBuilder builder;

  /// Off while selecting, where a swipe would fight the selection.
  final bool enabled;

  @override
  ConsumerState<ChapterSwipe> createState() => _ChapterSwipeState();
}

class _ChapterSwipeState extends ConsumerState<ChapterSwipe> {
  Chapter get chapter => widget.chapter;

  @override
  Widget build(BuildContext context) {
    const off = ChapterSwipeAction.disabled;
    // A download the chapter's row has no button for is not offered.
    ChapterSwipeAction usable(ChapterSwipeAction action) =>
        action == ChapterSwipeAction.download &&
            !_isDownloaded(chapter) &&
            !_canDownload(chapter)
        ? off
        : action;
    final start = usable(ref.watch(chapterSwipeStartActionStateProvider));
    final end = usable(ref.watch(chapterSwipeEndActionStateProvider));
    final direction = !widget.enabled || (start == off && end == off)
        ? DismissDirection.none
        : start == off
        ? DismissDirection.endToStart
        : end == off
        ? DismissDirection.startToEnd
        : DismissDirection.horizontal;
    return Dismissible(
      key: ValueKey('chapter_swipe_${chapter.id}'),
      direction: direction,
      confirmDismiss: (direction) async {
        final action = direction == DismissDirection.startToEnd ? start : end;
        selectionHaptic();
        // Changed before the save, so the row shows it and snaps back at once.
        unawaited(performChapterSwipeAction(action, chapter, ref));
        if (mounted) setState(() {});
        return false; // Don't dismiss, snap back
      },
      background: _background(context, start, Alignment.centerLeft),
      secondaryBackground: _background(context, end, Alignment.centerRight),
      child: Builder(builder: widget.builder),
    );
  }

  Widget _background(
    BuildContext context,
    ChapterSwipeAction action,
    Alignment alignment,
  ) {
    final c = context.shiori.color;
    final (ShioriStatus, IconData)? look = switch (action) {
      ChapterSwipeAction.toggleBookmark => (
        c.unread,
        chapter.isBookmarked!
            ? Symbols.bookmark_remove_rounded
            : Symbols.bookmark_add_rounded,
      ),
      ChapterSwipeAction.toggleRead => (
        chapter.isRead! ? c.read : c.completed,
        chapter.isRead!
            ? Symbols.remove_done_rounded
            : Symbols.done_all_rounded,
      ),
      ChapterSwipeAction.download =>
        _isDownloaded(chapter)
            ? (c.error, Symbols.delete_rounded)
            : (c.downloaded, Symbols.download_rounded),
      ChapterSwipeAction.disabled => null,
    };
    if (look == null) return const SizedBox.shrink();
    final (tone, icon) = look;
    return Container(
      color: tone.background,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s24),
      child: Icon(icon, fill: 1, color: tone.foreground),
    );
  }
}

bool _isDownloaded(Chapter chapter) {
  final download = downloadRepository.getByChapterId(chapter.id);
  return download != null && download.isDownload == true;
}

bool _canDownload(Chapter chapter) {
  final manga = chapter.manga.value;
  return manga != null &&
      !(manga.isLocalArchive ?? false) &&
      sourceRepository.hasSourceOf(manga);
}

/// The title is saved too: its badges and filters count these marks.
Future<void> _saveMark(Chapter chapter, [List<Chapter> copies = const []]) {
  final manga = chapter.manga.value;
  if (manga == null) return chapterRepository.save(chapter);
  final chapters = [chapter, ...copies];
  for (final c in chapters) {
    c.updatedAt = DateTime.now().millisecondsSinceEpoch;
  }
  return chapterRepository.putAllWithManga(chapters, manga);
}

Future<void> performChapterSwipeAction(
  ChapterSwipeAction action,
  Chapter chapter,
  WidgetRef ref,
) async {
  switch (action) {
    case ChapterSwipeAction.toggleBookmark:
      chapter.setBookmarked(!chapter.isBookmarked!);
      await _saveMark(chapter);
    case ChapterSwipeAction.toggleRead:
      final read = !chapter.isRead!;
      final manga = chapter.manga.value;
      final copies =
          manga?.copiesToMark([chapter], read: read) ?? const <Chapter>[];
      for (final c in [chapter, ...copies]) {
        c.isRead = read;
        // Either way it next opens at the start.
        c.lastPageRead = "1";
        c.position = null;
      }
      final container = ProviderScope.containerOf(ref.context, listen: false);
      await _saveMark(chapter, copies);
      // Swiped back meanwhile, it is not told.
      if (read && manga != null) tellTrackersAfterUndo(container, [chapter]);
    case ChapterSwipeAction.download:
      if (_isDownloaded(chapter)) {
        unawaited(deleteDownloadsWithUndo([chapter]));
      } else if (isDownloadScheduled(chapter.id)) {
        botToast(
          localizedMessage((l10n) => l10n.already_downloaded_or_queued),
          second: 3,
        );
      } else {
        await startDownload(
          ProviderScope.containerOf(ref.context, listen: false),
          chapter,
        );
      }
    case ChapterSwipeAction.disabled:
      break;
  }
}
