import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What the row at [index] is dragged into order by, before its title: as high
/// as the row, so a finger finds it, its icon in line with other rows' icons.
class RowHandle extends StatelessWidget {
  const RowHandle(this.index, {super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return ReorderableDragStartListener(
      index: index,
      child: Semantics(
        label: context.l10n.drag_to_reorder,
        // Without a color, only the icon itself would take the finger.
        child: Container(
          height: tokens.density.rowHeight,
          color: Colors.transparent,
          padding: const EdgeInsetsDirectional.only(start: ShioriSpace.s16),
          child: Icon(Symbols.drag_handle_rounded, color: tokens.color.fgMuted),
        ),
      ),
    );
  }
}
