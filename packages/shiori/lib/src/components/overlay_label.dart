import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// A short label over a page or a video, readable on any picture.
class ShioriOverlayLabel extends StatelessWidget {
  const ShioriOverlayLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ShioriScrim.underText,
        borderRadius: BorderRadius.circular(ShioriShape.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s12,
          vertical: ShioriSpace.s4,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: tokens.text.row.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
