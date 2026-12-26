import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// 弹 in an icon's place, in its size and color, with a dot while its comments
/// are another site's.
class DanmakuGlyph extends StatelessWidget {
  const DanmakuGlyph({super.key, this.elsewhere = false});

  final bool elsewhere;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return Badge(
      isLabelVisible: elsewhere,
      smallSize: ShioriSpace.s4 + 2,
      backgroundColor: theme.color,
      child: Text(
        '弹',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: theme.size! * 0.8,
          height: 1,
          fontWeight: FontWeight.w700,
          color: theme.color,
        ),
      ),
    );
  }
}
