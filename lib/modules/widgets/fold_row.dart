import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A quiet line that opens what a list keeps behind it.
class FoldRow extends StatelessWidget {
  const FoldRow({
    super.key,
    required this.title,
    required this.open,
    required this.onTap,
  });

  final String title;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final muted = tokens.color.fgMuted;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tokens.density.minTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            child: Row(
              spacing: ShioriSpace.s8,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: tokens.text.row.copyWith(color: muted),
                  ),
                ),
                Icon(
                  open
                      ? Symbols.keyboard_arrow_up_rounded
                      : Symbols.keyboard_arrow_down_rounded,
                  color: muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
