import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/gridview_widget.dart';
import 'package:shiori/shiori.dart';

/// The grid's own delegate and insets, so nothing shifts when covers arrive.
class CoverGridSkeleton extends StatelessWidget {
  const CoverGridSkeleton({
    super.key,
    this.gridSize,
    this.childAspectRatio = 0.69,
  });

  /// Fixed column count, or null to follow the max-extent delegate. Pass the
  /// same value the real grid uses so the columns line up.
  final int? gridSize;

  /// Must match the real grid, otherwise the cells resize on load.
  final double childAspectRatio;

  @override
  Widget build(BuildContext context) {
    return GridViewWidget(
      itemCount: 12,
      gridSize: gridSize,
      childAspectRatio: childAspectRatio,
      itemBuilder: (context, index) => const _CoverPlaceholder(),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      // What CoverViewWidget keeps around a cover: 4 points and its ring's 3.
      padding: EdgeInsets.all(7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ShioriSkeleton.box(radius: ShioriShape.cover)),
          SizedBox(height: ShioriSpace.s8),
          // Stands in for the title line under the cover.
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 0.72,
            child: ShioriSkeleton.line(),
          ),
        ],
      ),
    );
  }
}

/// A card of a row that goes sideways, while it loads.
class CoverCardSkeleton extends StatelessWidget {
  const CoverCardSkeleton({
    super.key,
    required this.width,
    required this.coverHeight,
  });

  final double width;
  final double coverHeight;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ShioriSpace.s8,
      children: [
        ShioriSkeleton.box(height: coverHeight, radius: ShioriShape.cover),
        const ShioriSkeleton.line(),
      ],
    ),
  );
}
