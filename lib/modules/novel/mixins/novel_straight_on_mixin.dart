import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/router/push_router.dart';

/// An EPUB book reads straight on, as one book: pulling past a section's
/// last page opens the next at its first, and pulling back past its first
/// page opens the previous one at its last, with no page between and no
/// animation. A web novel's chapters keep the page between them.
mixin NovelStraightOnMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  Chapter get chapter;
  NovelReaderController get readerController;

  /// Where this section opens when reached from the one before or after: 0
  /// at its start, 1 at its end; null where it was left.
  final double? openAt = ReaderChapterNavigation.consumeOpenAt();

  bool get readsStraightOn => (chapter.archivePath ?? '').isNotEmpty;

  /// Whether to continue straight into the next section, with no page after
  /// this one; read once, from the first build on.
  late final bool straightOnAtEnd =
      readsStraightOn && readerController.hasNextChapter;

  bool _turning = false;
  double _pulled = 0;

  /// How far to pull past an edge before switching sections.
  static const _pull = 72.0;

  /// Switches sections when [notification], from the section's page or
  /// scroll view, pulls past its first or last page.
  void pullStraightOn(ScrollNotification notification) {
    if (!readsStraightOn || _turning || notification.depth != 0) return;
    if (notification is ScrollStartNotification) _pulled = 0;
    final m = notification.metrics;
    final double past;
    if (notification is OverscrollNotification &&
        notification.dragDetails != null) {
      // Clamping physics: the pull is reported, not shown.
      past = _pulled += notification.overscroll;
    } else if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      // Bouncing physics: the view scrolls past its edge.
      past = m.pixels > m.maxScrollExtent
          ? m.pixels - m.maxScrollExtent
          : m.pixels < m.minScrollExtent
          ? m.pixels - m.minScrollExtent
          : 0;
    } else {
      return;
    }
    if (past.abs() < _pull) return;
    openSection(past > 0);
  }

  /// Opens the section after or before this one, at its first or last page,
  /// when this book reads straight on and has one there; whether it did.
  bool openSection(bool next) {
    if (!readsStraightOn || _turning) return false;
    if (next ? !straightOnAtEnd : !readerController.hasPreviousChapter) {
      return false;
    }
    final target = next
        ? readerController.getNextChapter()
        : readerController.getPrevChapter();
    _turning = true;
    ReaderChapterNavigation.markNavigatingToChapter();
    ReaderChapterNavigation.openInstantly(at: next ? 0 : 1);
    pushReplacementMangaReaderView(context: context, chapter: target);
    return true;
  }
}
