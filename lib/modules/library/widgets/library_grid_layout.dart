import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:shiori/shiori.dart';

const libraryGridGap = ShioriSpace.s8;

const _narrowest = 110.0;

/// Three on a phone, wider pages fit as many as stay 110 wide.
int libraryColumns(double width) =>
    math.max(3, (width + libraryGridGap) ~/ (_narrowest + libraryGridGap));

/// Each cover is 2:3, with [below] under it for its name.
class LibraryGridDelegate extends SliverGridDelegate {
  const LibraryGridDelegate({this.columns, this.below = 0});

  /// The size slider's choice; null or 0 lets the width decide.
  final int? columns;
  final double below;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final width = constraints.crossAxisExtent;
    final count = columns == null || columns == 0
        ? libraryColumns(width)
        : columns!;
    final cover = math.max(0.0, (width - libraryGridGap * (count - 1)) / count);
    final height = cover / coverAspect + below;
    return SliverGridRegularTileLayout(
      crossAxisCount: count,
      mainAxisStride: height + libraryGridGap,
      crossAxisStride: cover + libraryGridGap,
      childMainAxisExtent: height,
      childCrossAxisExtent: cover,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(LibraryGridDelegate oldDelegate) =>
      oldDelegate.columns != columns || oldDelegate.below != below;
}
