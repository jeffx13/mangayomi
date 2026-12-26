import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/widgets/chapter_range_chips.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// A place in a book of several files.
typedef SleepPlace = ({int file, Duration at});

/// A row of [BookChapters] where the sheet's own will not do, as on a TV.
typedef ChapterRow = Widget Function({
  required String label,
  String? hint,
  String? detail,
  bool faint,
  required bool selected,
  required bool under,
  required VoidCallback onTap,
});

/// The one list of a title of sound: its files, and inside the one playing
/// its chapters, which are what mpv has read. A title of one file shows its
/// chapters at once.
class BookChapters extends ConsumerStatefulWidget {
  const BookChapters({
    super.key,
    required this.episode,
    required this.chapters,
    required this.player,
    this.onSeek,
    required this.onOpen,
    required this.onDone,
    this.sleep,
    this.row,
  });

  final ChapterRow? row;

  /// Where the sleep timer stops the book, or was set the night before.
  final SleepPlace? sleep;

  /// The file playing.
  final Chapter episode;
  final ChapterSteps chapters;
  final Player player;

  /// Where a chapter of this file is gone to, if not in [player].
  final ValueChanged<Duration>? onSeek;

  /// Another file was tapped.
  final ValueChanged<Chapter> onOpen;

  /// A row that leaves the list was tapped.
  final VoidCallback onDone;

  @override
  ConsumerState<BookChapters> createState() => _BookChaptersState();
}

class _BookChaptersState extends ConsumerState<BookChapters> {
  late final _manga = widget.episode.manga.value!;
  late List<Chapter> _files = _read();
  late final _ranges = chapterRanges(
    _manga.name ?? '',
    _files,
    ascending: true,
  );
  final _list = ListController();
  final _scroll = ScrollController();
  bool _open = true;

  /// False for the first frame, which only measures where to begin.
  bool _placed = false;

  List<Chapter> _read() {
    _manga.chapters.loadSync();
    return _manga.chaptersInOrder();
  }

  /// The place of the file playing in [_files].
  int get _at => _files.indexWhere((f) => f.id == widget.episode.id);

  bool _sleepsIn(Chapter file) => widget.sleep?.file == file.id;

  /// A title of one file, whose chapters are the whole list.
  bool get _chaptersOnly => _files.length < 2 && widget.chapters.apply;

  /// The rows inside the file playing, or the whole list's.
  int get _inside =>
      _chaptersOnly || _open ? widget.chapters.chapters.length : 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final chapter = widget.chapters.current.value;
      final file = _chaptersOnly ? 0 : _at;
      final row = chapter == null || _inside == 0
          ? file
          : (_chaptersOnly ? 0 : file + 1) + chapter;
      if (row > 0) {
        _list.jumpToItem(index: row, scrollController: _scroll, alignment: 0.3);
      }
      setState(() => _placed = true);
    });
  }

  @override
  void didUpdateWidget(BookChapters oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The book went on into another file: the one before is heard now.
    _files = _read();
  }

  @override
  void dispose() {
    _list.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Widget _chapterRow(int i, {required bool under}) {
    final marks = widget.chapters.chapters;
    final current = widget.chapters.current.value;
    final (start, end) = chapterSpan(marks, i, widget.player.state.duration);
    return _row(
      under: under,
      label: chapterName(context.l10n, marks, i),
      hint: clockTime(end - start),
      // At the end of a chapter it stops in that one, not in the next.
      moon:
          _sleepsIn(widget.episode) &&
          widget.sleep!.at > start &&
          widget.sleep!.at <= end,
      selected: i == current,
      onTap: () {
        (widget.onSeek ?? widget.player.seek)(
          Duration(milliseconds: marks[i].$2),
        );
        widget.onDone();
      },
    );
  }

  Widget _row({
    required String label,
    String? hint,
    required bool selected,
    bool under = false,
    IconData? mark,
    String? detail,
    bool faint = false,
    bool moon = false,
    required VoidCallback onTap,
  }) =>
      widget.row?.call(
        label: label,
        hint: hint,
        detail: detail,
        faint: faint,
        selected: selected,
        under: under,
        onTap: onTap,
      ) ??
      SettingsOptionRow(
        label: label,
        maxLines: null,
        hint: hint,
        selected: selected,
        under: under,
        mark: mark,
        detail: detail,
        faint: faint,
        moon: moon,
        onTap: onTap,
      );

  Widget _fileRow(Chapter file, {required bool byNumber}) {
    final playing = file.id == widget.episode.id;
    final opens = playing && widget.chapters.apply;
    final length = playing
        ? widget.player.state.duration
        : Duration(milliseconds: int.tryParse(file.duration ?? '') ?? 0);
    return _row(
      label: chapterDisplayName(
        file,
        _manga,
        context.l10n,
        byNumber: byNumber,
        web: ref.episodeDetail(_manga, file),
      ),
      hint: length > Duration.zero ? clockTime(length) : null,
      detail: playing ? null : audioTimeLeft(context.l10n, file),
      faint: !playing && (file.isRead ?? false),
      moon: _sleepsIn(file) && !(opens && _open),
      selected: playing,
      mark: !opens
          ? null
          : _open
          ? Symbols.expand_less_rounded
          : Symbols.expand_more_rounded,
      onTap: () {
        if (opens) return setState(() => _open = !_open);
        widget.onDone();
        if (!playing) widget.onOpen(file);
      },
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.chapters.changes,
    builder: (context, _) {
      final byNumber = ref.watch(
        chapterNumberDisplayProvider.select((ids) => ids.contains(_manga.id)),
      );
      final at = _at;
      final only = _chaptersOnly;
      final inside = only || at >= 0 ? _inside : 0;
      final count = only ? inside : _files.length + inside;
      final list = CustomScrollView(
        controller: _scroll,
        // A short list takes its own height rather than the sheet's whole.
        shrinkWrap: count <= 20,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              top: ShioriSpace.s8,
              bottom: MediaQuery.paddingOf(context).bottom + ShioriSpace.s8,
            ),
            sliver: SuperSliverList.builder(
              listController: _list,
              itemCount: count,
              itemBuilder: (context, i) {
                if (only) return _chapterRow(i, under: false);
                if (i > at && i <= at + inside) {
                  return _chapterRow(i - at - 1, under: true);
                }
                return _fileRow(
                  _files[i > at ? i - inside : i],
                  byNumber: byNumber,
                );
              },
            ),
          ),
        ],
      );
      return Opacity(
        opacity: _placed ? 1 : 0,
        child: _ranges.isEmpty
            ? list
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChapterRangeChips(
                    ranges: _ranges,
                    marked: _ranges
                        .lastWhereOrNull((r) => r.start <= at)
                        ?.start,
                    // The playing file's chapters stand among the files.
                    onSelected: (start) => _list.jumpToItem(
                      index: start > at ? start + inside : start,
                      scrollController: _scroll,
                      alignment: 0,
                    ),
                  ),
                  Flexible(child: list),
                ],
              ),
      );
    },
  );
}
