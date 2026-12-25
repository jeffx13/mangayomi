import 'package:mangayomi/services/reader/u_chap_data_preload.dart';

/// A short last page never comes first: what follows it in sight, or the strip
/// [atEnd], shows the end of [first]'s chapter.
bool chapterEndShown(
  List<UChapDataPreload> pages,
  int first,
  int last, {
  required bool atEnd,
}) {
  final chapter = pages[first].chapter?.id;
  final lastPage = pages.lastIndexWhere(
    (page) => !page.isTransitionPage && page.chapter?.id == chapter,
  );
  if (lastPage < 0 || pages[lastPage].loadedHeight == null) return false;
  return last > lastPage || (last == lastPage && atEnd);
}

/// What one screen of double page shows, as indices into the pages.
class DoublePageSpread {
  final int firstIndex;
  final int? secondIndex;

  const DoublePageSpread(this.firstIndex, [this.secondIndex]);

  bool get isSingle => secondIndex == null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoublePageSpread &&
          runtimeType == other.runtimeType &&
          firstIndex == other.firstIndex &&
          secondIndex == other.secondIndex;

  @override
  int get hashCode => Object.hash(firstIndex, secondIndex);

  @override
  String toString() => 'DoublePageSpread($firstIndex, $secondIndex)';
}

/// Between indices of the view (spreads) and of the pages. A transition page
/// stands alone and no spread crosses chapters.
class ReaderPageIndexMath {
  ReaderPageIndexMath({
    required this.isDoublePageActive,
    required this.singleFirst,
    required this.pages,
  });

  final bool isDoublePageActive;

  /// Whether a double-page spread's first page is shown alone (so pairing
  /// starts on the second page instead of the first).
  final bool singleFirst;

  final List<UChapDataPreload> pages;

  int get pageCount => pages.length;

  /// The pages on show at each place of the page view.
  late final List<DoublePageSpread> spreads = isDoublePageActive
      ? buildSpreads(pages, singleFirst: singleFirst)
      : List.generate(pageCount, (i) => DoublePageSpread(i));

  static List<DoublePageSpread> buildSpreads(
    List<UChapDataPreload> pages, {
    bool singleFirst = false,
  }) {
    if (pages.isEmpty) return const [];

    final List<DoublePageSpread> result = [];
    int i = 0;
    final n = pages.length;

    while (i < n) {
      final current = pages[i];

      if (current.isTransitionPage) {
        result.add(DoublePageSpread(i));
        i++;
        continue;
      }

      // We are in a chapter run. Gather all consecutive content pages of the same chapter.
      final chapterId = current.chapter?.id;
      final int runStart = i;
      while (i < n &&
          !pages[i].isTransitionPage &&
          pages[i].chapter?.id == chapterId) {
        i++;
      }
      final int runEnd = i; // exclusive

      int cIdx = runStart;
      if (singleFirst && cIdx < runEnd) {
        result.add(DoublePageSpread(cIdx));
        cIdx++;
      }

      while (cIdx < runEnd) {
        final p1 = pages[cIdx];
        if (_isPageWide(p1)) {
          result.add(DoublePageSpread(cIdx));
          cIdx++;
          continue;
        }

        if (cIdx + 1 < runEnd) {
          final p2 = pages[cIdx + 1];
          if (_isPageWide(p2)) {
            result.add(DoublePageSpread(cIdx));
            cIdx++;
          } else {
            result.add(DoublePageSpread(cIdx, cIdx + 1));
            cIdx += 2;
          }
        } else {
          result.add(DoublePageSpread(cIdx));
          cIdx++;
        }
      }
    }

    return result;
  }

  static bool _isPageWide(UChapDataPreload page) {
    if (page.isTransitionPage) return false;
    final w = page.loadedWidth;
    final h = page.loadedHeight;
    if (w != null && h != null && h > 0) {
      return w > h;
    }
    return false;
  }

  int pageViewToActualIndex(int pageViewIndex) {
    if (!isDoublePageActive) return pageViewIndex;
    if (pageCount == 0) return 0;

    final s = spreads;
    if (s.isEmpty) return 0;
    final clampedPv = pageViewIndex.clamp(0, s.length - 1);
    return s[clampedPv].firstIndex;
  }

  int actualToPageViewIndex(int actualIndex) {
    if (!isDoublePageActive) return actualIndex;
    if (pageCount == 0) return 0;

    final s = spreads;
    if (s.isEmpty) return 0;
    final clampedActual = actualIndex.clamp(0, pageCount - 1);

    for (int i = 0; i < s.length; i++) {
      final spread = s[i];
      if (spread.firstIndex == clampedActual ||
          spread.secondIndex == clampedActual) {
        return i;
      }
    }

    // If not found in a specific spread, fallback to closest
    for (int i = s.length - 1; i >= 0; i--) {
      if (s[i].firstIndex <= clampedActual) return i;
    }
    return 0;
  }

  /// The actual index of the last page on the spread that shows [actualIndex].
  int lastActualIndexOnSpread(int actualIndex) {
    if (!isDoublePageActive || pageCount == 0) return actualIndex;
    final s = spreads;
    if (s.isEmpty) return actualIndex;
    final spread = s[actualToPageViewIndex(actualIndex)];
    return spread.secondIndex ?? spread.firstIndex;
  }

  int get pageViewPageCount {
    if (!isDoublePageActive) return pageCount;
    if (pageCount == 0) return 0;
    return spreads.length;
  }

  // By its number in the chapter, which isn't its place in [pages].
  String chapterPageLabel(int pageInChapter, int? chapterId) {
    if (!isDoublePageActive) {
      return currentIndexLabel(pageInChapter);
    }
    final actual = pages.indexWhere(
      (p) =>
          !p.isTransitionPage &&
          p.chapter?.id == chapterId &&
          p.index == pageInChapter,
    );
    if (actual == -1) return "${pageInChapter + 1}";
    return currentIndexLabel(actual);
  }

  /// The page-number label for the bottom bar / page indicator, e.g. "12"
  /// or "12-13" for a double-page spread.
  String currentIndexLabel(int index) {
    if (index < 0) return "1";
    if (!isDoublePageActive) return "${index + 1}";

    final pvIndex = actualToPageViewIndex(index);
    if (pvIndex >= spreads.length) return "${index + 1}";
    final spread = spreads[pvIndex];
    final first = pages[spread.firstIndex];
    if (first.isTransitionPage) return "";
    final p1 = (first.index ?? spread.firstIndex) + 1;
    final second = spread.secondIndex == null
        ? null
        : pages[spread.secondIndex!];
    if (second == null ||
        second.isTransitionPage ||
        second.chapter?.id != first.chapter?.id) {
      return "$p1";
    }
    return "$p1-${(second.index ?? spread.secondIndex!) + 1}";
  }
}
