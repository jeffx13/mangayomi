import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:shiori/shiori.dart';

/// What a bar shows of a screen's buttons, and what its menu takes.
extension BarActions on BarButtons {
  List<ShioriBarAction> shownOf(List<ShioriBarAction> actions) =>
      _pick(shown, actions);

  /// The buttons left out, as entries of the menu at the top.
  List<ShioriMenuItem> menuOf(List<ShioriBarAction> actions) =>
      shioriBarMenuItems(_pick(leftOut, actions));

  static List<ShioriBarAction> _pick(
    List<String> ids,
    List<ShioriBarAction> actions,
  ) {
    final byId = {for (final action in actions) action.id: action};
    return [for (final id in ids) ?byId[id]];
  }
}

/// [bar] as the person arranged it, out of the [actions] a screen has; a hold
/// on it opens [showBarButtonsSheet].
class ChosenActionBar extends ConsumerWidget {
  const ChosenActionBar({
    super.key,
    required this.bar,
    required this.actions,
    this.over,
  });

  final BarOf bar;

  /// Whose colors the sheet takes, where a dark bar lies over a page in
  /// others; without one the bar's.
  final BuildContext? over;

  /// Every button this screen has, each with its full name as the tooltip.
  final List<ShioriBarAction> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShioriActionBar(
    actions: ref.watch(barButtonsProvider(bar)).shownOf(actions),
    names: ref.watch(barNamesProvider),
    onHold: () => showBarButtonsSheet(over ?? context, bar, actions),
  );
}

/// Where the buttons of [bar] are switched and put in order. [buttons] are
/// those this screen has; one it lacks keeps its place for another.
Future<void> showBarButtonsSheet(
  BuildContext context,
  BarOf bar,
  List<ShioriBarAction> buttons,
) => showShioriSheet<void>(
  context,
  title: context.l10n.bar_buttons_title,
  scrollable: false,
  builder: (_) => _BarButtonsSheet(bar, buttons),
);

class _BarButtonsSheet extends ConsumerStatefulWidget {
  const _BarButtonsSheet(this.bar, this.buttons);

  final BarOf bar;
  final List<ShioriBarAction> buttons;

  @override
  ConsumerState<_BarButtonsSheet> createState() => _BarButtonsSheetState();
}

class _BarButtonsSheetState extends ConsumerState<_BarButtonsSheet> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode _) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final bar = widget.bar;
    final buttons = ref.watch(barButtonsProvider(bar));
    final chosen = ref.read(barButtonsProvider(bar).notifier);
    final byId = {for (final button in widget.buttons) button.id: button};
    final listed = [
      for (final id in buttons.order)
        if (byId.containsKey(id)) id,
    ];
    // Arrows for whoever has no finger to drag with.
    final arrows =
        isTv ||
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return ReorderableListView.builder(
      shrinkWrap: true,
      buildDefaultDragHandles: false,
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + ShioriSpace.s8,
      ),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            child: Text(switch (bar) {
              // The readers' menu holds what is left out, the players'
              // settings.
              BarOf.player || BarOf.audio => l10n.bar_buttons_help_player,
              _ when isTv => l10n.bar_buttons_help_remote,
              _ => l10n.bar_buttons_help,
            }, style: tokens.caption),
          ),
          ShioriSwitchRow(
            autofocus: isTv,
            title: l10n.bar_names,
            value: ref.watch(barNamesProvider),
            onChanged: ref.read(barNamesProvider.notifier).set,
          ),
          const Divider(height: 1, indent: ShioriSpace.s16),
        ],
      ),
      footer: Center(
        child: Padding(
          padding: const EdgeInsets.only(top: ShioriSpace.s8),
          child: ShioriButton.quiet(label: l10n.reset, onPressed: chosen.reset),
        ),
      ),
      itemCount: listed.length,
      onReorderItem: (from, to) => chosen.move(listed, from, to),
      itemBuilder: (context, index) {
        final id = listed[index];
        return _ButtonRow(
          key: ValueKey(id),
          button: byId[id]!,
          index: index,
          last: listed.length - 1,
          on: !buttons.off.contains(id),
          onShown: fixedBarButtons.contains(id)
              ? null
              : (shown) => chosen.show(id, shown),
          onMove: arrows ? (to) => chosen.move(listed, index, to) : null,
        );
      },
    );
  }
}

class _ButtonRow extends StatelessWidget {
  const _ButtonRow({
    super.key,
    required this.button,
    required this.index,
    required this.last,
    required this.on,
    required this.onShown,
    required this.onMove,
  });

  final ShioriBarAction button;
  final int index, last;
  final bool on;

  /// Null for a button that is always in the bar.
  final ValueChanged<bool>? onShown;

  /// Null where rows are dragged only.
  final ValueChanged<int>? onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final onShown = this.onShown;
    final onMove = this.onMove;

    // At an end an arrow only dims: disabled, a remote would lose its place.
    Widget arrow(IconData icon, String name, int to) {
      final useless = to < 0 || to > last;
      return IconButton(
        tooltip: name,
        color: useless ? c.fg.withValues(alpha: Alphas.disabled) : c.fgMuted,
        onPressed: () {
          if (!useless) onMove!(to);
        },
        icon: Icon(icon),
      );
    }

    Widget tile = ListTile(
      // The sleep timer's glyph is wider than an icon.
      leading: SizedBox(
        width: tokens.scaled(40),
        height: tokens.scaled(24),
        child: Center(child: ShioriBarGlyph(button)),
      ),
      // As the bar has it, and what it does where that says more.
      title: Text(button.label),
      subtitle: button.name == button.label ? null : Text(button.name),
      minTileHeight: tokens.density.minTarget,
      onTap: onShown == null ? null : () => onShown(!on),
      trailing: onShown == null
          ? Text(l10n.bar_always_there)
          : ExcludeFocus(
              // The painted size alone: a TV's type is a third larger.
              child: Transform.scale(
                scale: isTv ? tokens.density.typeScale : 1,
                child: Switch(value: on, onChanged: onShown),
              ),
            ),
    );
    if (onShown != null) tile = MergeSemantics(child: tile);

    return Material(
      type: MaterialType.transparency,
      child: Row(
        children: [
          if (!isTv) RowHandle(index),
          Expanded(child: tile),
          if (onMove != null) ...[
            arrow(
              Symbols.keyboard_arrow_up_rounded,
              WidgetsLocalizations.of(context).reorderItemUp,
              index - 1,
            ),
            arrow(
              Symbols.keyboard_arrow_down_rounded,
              WidgetsLocalizations.of(context).reorderItemDown,
              index + 1,
            ),
          ],
        ],
      ),
    );
  }
}
