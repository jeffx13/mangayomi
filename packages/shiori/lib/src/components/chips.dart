import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Material's chips in rows, as far apart down the page as side by side.
class ShioriChips extends StatelessWidget {
  const ShioriChips({
    super.key,
    this.alignment = WrapAlignment.start,
    required this.children,
  });

  final WrapAlignment alignment;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: alignment,
    spacing: ShioriSpace.s8,
    // On a touch screen the target of each reaches beyond its pill.
    runSpacing:
        Theme.of(context).materialTapTargetSize == MaterialTapTargetSize.padded
        ? 0
        : ShioriSpace.s8,
    children: children,
  );
}
