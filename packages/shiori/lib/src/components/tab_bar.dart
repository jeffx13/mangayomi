import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'edge_fade.dart';

/// The parts of a page as words, the one shown with a line under it, in line
/// with the page's margin. More than fit scroll sideways, fading out at an
/// edge where more follow.
class ShioriTabBar extends StatelessWidget implements PreferredSizeWidget {
  const ShioriTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.gap = ShioriSpace.s24,
  });

  final List<Widget> tabs;

  /// The nearest [DefaultTabController]'s when not given.
  final TabController? controller;
  final ValueChanged<int>? onTap;

  /// Between two words.
  final double gap;

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) => EdgeFade(
    child: TabBar(
      controller: controller,
      onTap: onTap,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: EdgeInsets.symmetric(horizontal: ShioriSpace.s16 - gap / 2),
      labelPadding: EdgeInsets.symmetric(horizontal: gap / 2),
      tabs: tabs,
    ),
  );
}

/// The line under the tab shown, as wide as its word and drawn by [TabBar],
/// which moves it with the finger.
@immutable
class ShioriTabLine extends Decoration {
  const ShioriTabLine({required this.color});

  static const double thickness = 2.5;

  final Color color;
  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _LinePainter(this);

  @override
  bool operator ==(Object other) =>
      other is ShioriTabLine && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

class _LinePainter extends BoxPainter {
  _LinePainter(this.line);

  final ShioriTabLine line;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final box = offset & size;
    canvas.drawRRect(
      RRect.fromLTRBR(
        box.left,
        box.bottom - ShioriSpace.s4 - ShioriTabLine.thickness,
        box.right,
        box.bottom - ShioriSpace.s4,
        Radius.circular(ShioriTabLine.thickness / 2),
      ),
      Paint()..color = line.color,
    );
  }
}
