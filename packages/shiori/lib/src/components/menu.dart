import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../tokens.dart';

/// One entry in a [ShioriMenuButton].
class ShioriMenuItem {
  const ShioriMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.glyph,
    this.checked,
    this.destructive = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onSelected;

  /// A leading `Symbols.*_rounded` glyph.
  final IconData? icon;

  /// A leading widget, where [icon] can't draw it.
  final Widget? glyph;

  /// For a menu of toggles or of one-of-several: a check when true, room
  /// for one when false, nothing when null.
  final bool? checked;

  /// For an action that deletes or discards: drawn in the error colour.
  final bool destructive;
  final bool enabled;
}

/// Opens a menu of actions, by keys and D-pad too.
class ShioriMenuButton extends StatelessWidget {
  const ShioriMenuButton({
    super.key,
    required this.items,
    required this.tooltip,
    this.icon = Symbols.more_vert_rounded,
  });

  /// A null entry draws a divider between groups.
  final List<ShioriMenuItem?> items;

  /// Names the button, which shows only an icon.
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final entries = _tidy(items);
    // Labels line up: once one entry has an icon, the others keep its room.
    final aligned = entries.any(
      (item) => item?.icon != null || item?.glyph != null,
    );
    return ShioriMenuAnchor(
      menuChildren: [
        for (final item in entries)
          if (item == null)
            const Divider(height: ShioriSpace.s8)
          else
            ShioriMenuEntry(item, reserveIcon: aligned),
      ],
      builder: (context, controller, _) => IconButton(
        tooltip: tooltip,
        icon: Icon(icon),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

/// A [MenuAnchor] with the surface of a Shiori menu, which keeps off the
/// screen's edges, for a button of another make than [ShioriMenuButton].
class ShioriMenuAnchor extends StatelessWidget {
  const ShioriMenuAnchor({
    super.key,
    required this.menuChildren,
    required this.builder,
    this.onOpen,
    this.onClose,
  });

  final List<Widget> menuChildren;
  final MenuAnchorChildBuilder builder;
  final VoidCallback? onOpen;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    style: MenuStyle(
      backgroundColor: WidgetStatePropertyAll(context.shiori.color.ink3),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: const WidgetStatePropertyAll(_MenuShape()),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: _MenuShape.inset,
          vertical: ShioriSpace.s8,
        ),
      ),
    ),
    // Its surface starts where its button does.
    alignmentOffset: const Offset(-_MenuShape.inset, 0),
    onOpen: onOpen,
    onClose: onClose,
    menuChildren: menuChildren,
    builder: builder,
  );
}

/// The card's corner, drawn inside the sides of the menu's box, which the
/// framework lets touch the screen's edge.
class _MenuShape extends RoundedRectangleBorder {
  const _MenuShape({super.side})
    : super(
        borderRadius: const BorderRadius.all(Radius.circular(ShioriShape.card)),
      );

  static const inset = ShioriSpace.s8;

  Rect _surface(Rect box) =>
      const EdgeInsets.symmetric(horizontal: inset).deflateRect(box);

  @override
  _MenuShape copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      _MenuShape(side: side ?? this.side);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      super.getInnerPath(_surface(rect), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      super.getOuterPath(_surface(rect), textDirection: textDirection);
}

/// [items] without the dividers that would separate nothing: at either
/// end, or next to another one. Groups built from conditions can be empty.
List<ShioriMenuItem?> _tidy(List<ShioriMenuItem?> items) {
  final out = <ShioriMenuItem?>[];
  for (final item in items) {
    if (item == null && (out.isEmpty || out.last == null)) continue;
    out.add(item);
  }
  if (out.isNotEmpty && out.last == null) out.removeLast();
  return out;
}

/// A [ShioriMenuItem] as a row of a [ShioriMenuAnchor].
class ShioriMenuEntry extends StatelessWidget {
  const ShioriMenuEntry(this.item, {super.key, this.reserveIcon = false});

  final ShioriMenuItem item;

  /// Keeps an icon's room before the label when [item] has none, so its
  /// label lines up with the entries that do.
  final bool reserveIcon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final error = Theme.of(context).colorScheme.error;
    final fg = item.destructive ? error : tokens.color.fg;
    final button = MenuItemButton(
      onPressed: item.enabled ? item.onSelected : null,
      leadingIcon: item.glyph != null
          ? SizedBox.square(dimension: 24, child: Center(child: item.glyph))
          : item.icon != null
          ? Icon(item.icon, color: item.destructive ? error : null)
          : reserveIcon
          ? const SizedBox(width: 24)
          : null,
      trailingIcon: item.checked == null
          ? null
          : SizedBox(
              width: ShioriSpace.s24,
              child: item.checked!
                  ? Icon(Symbols.check_rounded, color: tokens.color.accentInk)
                  : null,
            ),
      style: MenuItemButton.styleFrom(
        foregroundColor: fg,
        textStyle: tokens.text.row,
        minimumSize: Size(0, tokens.density.minTarget),
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      ),
      child: Text(item.label),
    );
    return item.checked == null
        ? button
        : Semantics(checked: item.checked, child: button);
  }
}
