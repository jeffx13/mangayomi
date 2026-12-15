import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A genre chip that exposes the same search menu in every detail layout.
class DetailGenreChip extends StatelessWidget {
  const DetailGenreChip({
    super.key,
    required this.label,
    required this.libraryLabel,
    required this.sourceLabel,
    required this.onSelected,
  });

  final String label;
  final String libraryLabel;
  final String sourceLabel;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      style: shioriMenuStyle(context),
      menuChildren: [
        ShioriMenuEntry(
          ShioriMenuItem(
            label: libraryLabel,
            icon: Symbols.collections_bookmark_rounded,
            onSelected: () => onSelected(0),
          ),
        ),
        ShioriMenuEntry(
          ShioriMenuItem(
            label: sourceLabel,
            icon: Symbols.travel_explore_rounded,
            onSelected: () => onSelected(1),
          ),
        ),
      ],
      builder: (context, controller, _) => _GenreChipFace(
        label: label,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

/// "+N": the hidden genres, shown on tap.
class DetailMoreGenresChip extends StatelessWidget {
  const DetailMoreGenresChip({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      _GenreChipFace(label: label, onTap: onTap);
}

/// A genre chip's appearance: 32 points tall or as its text needs, in a
/// 44-point tap area.
class _GenreChipFace extends StatelessWidget {
  const _GenreChipFace({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          end: ShioriSpace.s4,
          top: 6,
          bottom: 6,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Material(
            color: context.shiori.color.ink2,
            shape: StadiumBorder(
              side: BorderSide(color: context.shiori.color.hairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s12,
                ),
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    label,
                    style: context.shiori.text.meta.copyWith(
                      color: context.shiori.color.fg,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
