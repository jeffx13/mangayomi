import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/modules/manga/download/providers/download_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:shiori/shiori.dart';

/// The swipe actions on a chapter row, wherever the row is: a series'
/// chapter list or Updates. Each direction does what Settings › Reader ›
/// Chapter swipe actions says (bookmark, read, download) and snaps back.
class ChapterSwipe extends ConsumerStatefulWidget {
  const ChapterSwipe({
    super.key,
    required this.chapter,
    required this.builder,
    this.enabled = true,
  });

  final Chapter chapter;

  /// The row. It is built again as soon as a swipe changes [chapter], so a
  /// chapter marked read dims at once rather than when the list reloads from
  /// the database.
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
        // Read and bookmark change the chapter before it is saved, so the row
        // shows the change now; the row snaps back without waiting for the
        // save either.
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

/// Whether [chapter] can be fetched: not a local title, and its source is
/// installed.
bool _canDownload(Chapter chapter) {
  final manga = chapter.manga.value;
  return manga != null &&
      !(manga.isLocalArchive ?? false) &&
      sourceRepository.hasSourceOf(manga);
}

final _pendingDownloadDeletes = <int, Timer>{};

/// Deletes the download after the toast's "Undo" window, so a stray swipe
/// costs nothing. A second swipe in the window does nothing more.
void _deleteDownloadWithUndo(Chapter chapter) {
  final id = chapter.id;
  if (id == null || _pendingDownloadDeletes.containsKey(id)) return;
  const window = Duration(seconds: 5);
  _pendingDownloadDeletes[id] = Timer(window, () {
    _pendingDownloadDeletes.remove(id);
    unawaited(chapter.deleteDownloadedFiles());
  });
  botToast(
    localizedMessage((l10n) => l10n.download_deleted),
    second: window.inSeconds,
    tone: ShioriToastTone.success,
    actions: [
      ShioriToastAction(
        localizedMessage((l10n) => l10n.undo),
        () => _pendingDownloadDeletes.remove(id)?.cancel(),
      ),
    ],
  );
}

/// Saves [chapter] with its title, whose library badges and filters count
/// read marks and bookmarks.
Future<void> _saveMark(Chapter chapter) {
  final manga = chapter.manga.value;
  if (manga == null) return chapterRepository.save(chapter);
  chapter.updatedAt = DateTime.now().millisecondsSinceEpoch;
  return chapterRepository.putAllWithManga([chapter], manga);
}

/// Does what a swipe on [chapter] is set to do.
Future<void> performChapterSwipeAction(
  ChapterSwipeAction action,
  Chapter chapter,
  WidgetRef ref,
) async {
  switch (action) {
    case ChapterSwipeAction.toggleBookmark:
      chapter.isBookmarked = !chapter.isBookmarked!;
      await _saveMark(chapter);
    case ChapterSwipeAction.toggleRead:
      chapter.isRead = !chapter.isRead!;
      // Either way it next opens at the start.
      chapter.lastPageRead = "1";
      chapter.position = null;
      if (chapter.isRead! && chapter.manga.value != null) {
        chapter.updateTrackChapterRead(ref);
      }
      await _saveMark(chapter);
    case ChapterSwipeAction.download:
      if (_isDownloaded(chapter)) {
        _deleteDownloadWithUndo(chapter);
      } else if (isDownloadScheduled(chapter.id)) {
        botToast(
          localizedMessage((l10n) => l10n.already_downloaded_or_queued),
          second: 3,
        );
      } else {
        await downloadRepository.enqueue(chapter);
        if (ref.context.mounted) {
          ref.invalidate(downloadChapterProvider(chapter: chapter));
          ref.read(downloadChapterProvider(chapter: chapter));
        }
      }
    case ChapterSwipeAction.disabled:
      break;
  }
}
