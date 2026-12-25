import 'package:flutter/widgets.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The entries of [pages] holding the page at [at], end excluded: more than one
/// where the page was cut.
(int, int) _partsOf(List<UChapDataPreload> pages, int at) {
  bool same(int i) =>
      !pages[i].isTransitionPage &&
      pages[i].index == pages[at].index &&
      pages[i].chapter?.id == pages[at].chapter?.id;
  var first = at, end = at + 1;
  while (first > 0 && same(first - 1)) {
    first--;
  }
  while (end < pages.length && same(end)) {
    end++;
  }
  return (first, end);
}

double _extent(ListController list, int from, int to) {
  var sum = 0.0;
  for (var i = from; i < to; i++) {
    sum += list.extentForIndex(i).$1;
  }
  return sum;
}

// Measuring pages anew after a jump can leave under a pixel of the one above.
int firstOnShow(
  ListController list,
  ScrollPosition position,
  int first,
  int last,
) =>
    first < last &&
        // ignore: invalid_use_of_visible_for_testing_member
        list.getOffsetToReveal(first + 1, 0) - position.pixels < 1
    ? first + 1
    : first;

/// How far into the page at [at], the first on show, a strip is scrolled: from
/// 0 at its start to 1 at its end.
double? stripSpot(
  ListController list,
  ScrollPosition position,
  List<UChapDataPreload> pages,
  int at,
) {
  if (pages[at].isTransitionPage) return null;
  final (first, end) = _partsOf(pages, at);
  final whole = _extent(list, first, end);
  if (whole <= 0) return null;
  // ignore: invalid_use_of_visible_for_testing_member
  final into = position.pixels - list.getOffsetToReveal(at, 0);
  return ((_extent(list, first, at) + into) / whole).clamp(0.0, 1.0);
}

/// Scrolls a strip to [spot] of the page at [at], as [stripSpot] gave it.
void jumpToStripSpot(
  ListController list,
  ScrollController scroll,
  List<UChapDataPreload> pages,
  int at,
  double spot,
) {
  final (first, end) = _partsOf(pages, at);
  var part = first;
  var into = spot * _extent(list, first, end);
  while (part < end - 1 && into >= list.extentForIndex(part).$1) {
    into -= list.extentForIndex(part).$1;
    part++;
  }
  final extent = list.extentForIndex(part).$1;
  list.jumpToItem(
    index: part,
    scrollController: scroll,
    alignment: 0,
    // Measured from the end the strip starts at.
    rect: switch (scroll.position.axisDirection) {
      AxisDirection.down => Rect.fromLTWH(0, into, 0, 0),
      AxisDirection.up => Rect.fromLTWH(0, extent - into, 0, 0),
      AxisDirection.right => Rect.fromLTWH(into, 0, 0, 0),
      AxisDirection.left => Rect.fromLTWH(extent - into, 0, 0, 0),
    },
  );
}
