import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The others keep the arrow's room, so that the labels line up.
class ListTileChapterSort extends StatelessWidget {
  final String label;

  /// Ascending, shown by an upward arrow.
  final bool reverse;
  final VoidCallback onTap;
  final bool showLeading;

  final String? direction;
  const ListTileChapterSort({
    super.key,
    required this.label,
    required this.reverse,
    required this.onTap,
    required this.showLeading,
    this.direction,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return Semantics(
      selected: showLeading,
      // Read with the row's text where it is shown there.
      value: showLeading && direction == null
          ? (reverse
                ? context.l10n.sort_ascending
                : context.l10n.sort_descending)
          : null,
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          dense: true,
          minTileHeight: tokens.density.minTarget,
          selected: showLeading,
          leading: SizedBox.square(
            dimension: tokens.scaled(24),
            child: showLeading
                ? AnimatedRotation(
                    turns: reverse ? 0.5 : 0,
                    duration: ShioriMotion.of(context, ShioriMotion.fast),
                    child: Icon(
                      Symbols.arrow_downward_rounded,
                      color: c.accentInk,
                      size: tokens.scaled(24),
                    ),
                  )
                : null,
          ),
          title: Text(
            label,
            style: tokens.text.row.copyWith(
              color: c.fg,
              fontWeight: showLeading ? FontWeight.w700 : null,
            ),
          ),
          subtitle: showLeading && direction != null
              ? Text(
                  direction!,
                  style: tokens.text.meta.copyWith(color: c.fgMuted),
                )
              : null,
          onTap: onTap,
        ),
      ),
    );
  }
}
