import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// The head of a page while some of its lines are selected: how many there
/// are, the way out, all of them, and the other ways to select by name in ⋮.
class SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SelectionAppBar({
    super.key,
    required this.count,
    this.label,
    required this.onClose,
    required this.onAll,
    this.onBetween,
    this.onInvert,
    this.more = const [],
  });

  final int count;

  /// What stands for the count where it is not lines that are counted.
  final String? label;
  final VoidCallback onClose;
  final VoidCallback onAll;

  /// Selects what lies between the first and the last line selected.
  final VoidCallback? onBetween;
  final VoidCallback? onInvert;

  /// What else can be done with the selection; null draws a divider.
  final List<ShioriMenuItem?> more;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final c = context.shiori.color;
    final menu = [
      if (onBetween != null)
        ShioriMenuItem(
          label: l10n.select_between,
          icon: Symbols.expand_rounded,
          onSelected: onBetween!,
        ),
      if (onInvert != null)
        ShioriMenuItem(
          label: l10n.invert_selection,
          icon: Symbols.flip_to_back_rounded,
          onSelected: onInvert!,
        ),
      null,
      ...more,
    ];
    return AppBar(
      backgroundColor: c.chosen,
      // The page's own head may take its color from what scrolls below.
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      centerTitle: false,
      leading: IconButton(
        tooltip: material.closeButtonTooltip,
        icon: const Icon(Symbols.close_rounded),
        onPressed: onClose,
      ),
      title: Text(
        label ?? l10n.n_selected(count),
        style: context.shiori.text.section.copyWith(color: c.fg),
      ),
      actions: [
        Semantics(
          label: material.selectAllButtonLabel,
          button: true,
          excludeSemantics: true,
          onTap: onAll,
          child: ShioriButton.quiet(label: l10n.all, onPressed: onAll),
        ),
        if (menu.nonNulls.isNotEmpty)
          ShioriMenuButton(items: menu, tooltip: material.moreButtonTooltip),
      ],
    );
  }
}
