import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// A part of a long chapter list: where it starts in it, and what it spans.
typedef ChapterRange = ({int start, String label});

/// The parts of a long list, named by their first and last chapter numbers, or
/// by place where the numbers don't run one way.
List<ChapterRange> chapterRanges(
  String mangaTitle,
  List<Chapter> chapters, {
  required bool ascending,
  int size = 100,
}) {
  if (chapters.length <= size) return const [];
  final starts = [for (var i = 0; i < chapters.length; i += size) i];
  final ends = [
    for (final start in starts) ...[
      start,
      min(start + size, chapters.length) - 1,
    ],
  ];
  final recognition = ChapterRecognition();
  final found = [
    for (final i in ends)
      recognition.seasonAndNumberOf(mangaTitle, chapters[i]),
  ];
  final numbers = [
    for (final (_, number) in found)
      if (number != null && number < ChapterRecognition.largestChapterNumber)
        number,
  ];
  // Numbers that start over with each season, or that the sort scatters,
  // would name a part wrongly.
  final counted =
      numbers.length == ends.length &&
      {for (final (season, _) in found) season}.length == 1 &&
      (numbers.isSorted((a, b) => a.compareTo(b)) ||
          numbers.isSorted((a, b) => b.compareTo(a)));
  final names = counted
      ? numbers
      : [for (final i in ends) ascending ? i + 1 : chapters.length - i];
  String shown(num n) => n == n.roundToDouble() ? '${n.round()}' : '$n';
  return [
    for (final (i, start) in starts.indexed)
      (
        start: start,
        label: {shown(names[2 * i]), shown(names[2 * i + 1])}.join('–'),
      ),
  ];
}

/// Chips above a long chapter list that scroll it to one of its parts.
class ChapterRangeChips extends StatefulWidget {
  const ChapterRangeChips({
    super.key,
    required this.ranges,
    required this.onSelected,
    this.marked,
  });

  final List<ChapterRange> ranges;

  /// Given where the part picked starts in the list.
  final ValueChanged<int> onSelected;

  /// Where the part marked starts, which opens in sight.
  final int? marked;

  @override
  State<ChapterRangeChips> createState() => _ChapterRangeChipsState();
}

class _ChapterRangeChipsState extends State<ChapterRangeChips> {
  final _marked = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.marked == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _marked.currentContext;
      if (chip == null) return;
      // The row of chips alone: no list around it moves.
      Scrollable.of(chip).position
          .ensureVisible(chip.findRenderObject()!, alignment: 0.5);
    });
  }

  Widget _chip(BuildContext context, ChapterRange range) {
    final (:start, :label) = range;
    final marked = start == widget.marked;
    return Padding(
      key: marked ? _marked : null,
      padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s8),
      // A chip's own focus is too faint to find from the couch.
      child: isTv
          ? Center(
              child: TvPill(
                label: label,
                selected: marked,
                onTap: () => widget.onSelected(start),
              ),
            )
          : Semantics(
              selected: marked,
              child: ActionChip(
                label: Text(
                  label,
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                backgroundColor: marked ? context.shiori.color.chosen : null,
                onPressed: () => widget.onSelected(start),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.textScalerOf(context)
          .scale(context.shiori.density.minTarget),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final range in widget.ranges) _chip(context, range)],
        ),
      ),
    );
  }
}
