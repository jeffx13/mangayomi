import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// A [SuperListView] that holds still what is on screen while the items above
/// it change height: a page that loads, or is cut in parts, would otherwise
/// push the one being read away. Turned on its side, it keeps the same point
/// of the top item at the top, where every height changes at once.
class PlaceKeepingListView extends SuperListView {
  PlaceKeepingListView.builder({
    super.key,
    super.scrollDirection,
    super.reverse,
    super.controller,
    super.physics,
    super.cacheExtent,
    super.extentEstimation,
    super.itemCount,
    super.findChildIndexCallback,
    required super.itemBuilder,
    required ListController super.listController,
  }) : super.builder();

  @override
  Widget buildChildLayout(BuildContext context) => _PlaceKeeper(
    listController: listController!,
    child: super.buildChildLayout(context),
  );
}

class _PlaceKeeper extends SingleChildRenderObjectWidget {
  const _PlaceKeeper({required this.listController, required super.child});

  final ListController listController;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlaceKeeper(listController);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPlaceKeeper renderObject,
  ) => renderObject.listController = listController;
}

class _RenderPlaceKeeper extends RenderProxySliver {
  _RenderPlaceKeeper(this.listController);

  ListController listController;

  /// The item to hold, with its index and start when the list last settled.
  RenderBox? _held;
  int _index = 0;
  double _start = 0;

  /// The item at the top of the screen then, and how much of it was above.
  int _topIndex = -1;
  double _topRead = 0;

  double _offset = 0;
  double _crossAxisExtent = 0;

  /// Whether the list was last scrolled towards its start.
  bool _backwards = false;

  @override
  void performLayout() {
    final list = child! as RenderSliverMultiBoxAdaptor;
    final offset = constraints.scrollOffset;
    if ((offset - _offset).abs() > precisionErrorTolerance) {
      _backwards = offset < _offset;
      // A jump, not a finger or its fling: the list lands it on its item.
      if (constraints.userScrollDirection == ScrollDirection.idle) _held = null;
    }
    // An item cut above has already moved the held one along.
    if (_held case final held? when held.parent == list) {
      _index = list.indexOf(held);
    }

    list.layout(constraints, parentUsesSize: true);

    final turned = constraints.crossAxisExtent != _crossAxisExtent;
    final index = turned
        ? _topIndex
        : _held == null
        ? -1
        : _index;
    var correction = list.geometry!.scrollOffsetCorrection ?? 0;
    if (offset > 0 && index >= 0 && index < listController.numberOfItems) {
      final start = _startOf(list, index);
      final place = turned
          ? start + _topRead * _extentOf(index)
          : start + offset - _start;
      _start = start;
      final held = math.max(place, 0.0) - offset;
      if (held.abs() > precisionErrorTolerance) correction = held;
    }
    _offset = offset + correction;
    if (correction != 0) {
      geometry = SliverGeometry(scrollOffsetCorrection: correction);
      return;
    }
    geometry = list.geometry;
    _crossAxisExtent = constraints.crossAxisExtent;
    _hold(list);
  }

  /// Notes the item to hold: the one at the top of the screen or, scrolled
  /// back, the first to start on it, so the one coming in above grows upwards.
  void _hold(RenderSliverMultiBoxAdaptor list) {
    _held = null;
    _topIndex = -1;
    final top = constraints.scrollOffset;
    final bottom = top + constraints.remainingPaintExtent;
    for (var box = list.firstChild; box != null; box = list.childAfter(box)) {
      final index = list.indexOf(box);
      final start = list.childScrollOffset(box)!;
      final extent = _extentOf(index);
      if (start + extent <= top + precisionErrorTolerance) continue;
      if (_topIndex < 0) {
        _topIndex = index;
        _topRead = (top - start) / extent;
      } else if (start >= bottom) {
        break;
      }
      _held = box;
      _index = index;
      _start = start;
      if (!_backwards || start >= top - precisionErrorTolerance) break;
    }
  }

  double _extentOf(int index) => listController.extentForIndex(index).$1;

  /// Where the item at [index] starts, laid out or not.
  double _startOf(RenderSliverMultiBoxAdaptor list, int index) {
    for (var box = list.firstChild; box != null; box = list.childAfter(box)) {
      if (list.indexOf(box) == index) return list.childScrollOffset(box)!;
    }
    var start = 0.0;
    for (var i = 0; i < index; i++) {
      start += _extentOf(i);
    }
    return start;
  }
}
