import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The app's tabs, each kept as left and shown at once; on a TV, where a kept
/// one holds some 14 MB of pictures, only the one shown.
class ShellTabs extends ConsumerWidget {
  const ShellTabs({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watched from the start, so that it follows the library one turns to.
    ref.watch(currentKindProvider);
    if (isTv) return children[index];
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, child) in children.indexed)
          _Tab(shown: i == index, child: child),
      ],
    );
  }
}

/// Lets go of the focus as it goes out of sight: a search field that kept it,
/// or was only remembered, would have the keyboard up over what comes next.
class _Tab extends StatefulWidget {
  const _Tab({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  final _within = FocusNode(canRequestFocus: false, skipTraversal: true);

  @override
  void didUpdateWidget(_Tab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.shown && _within.hasFocus) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  void dispose() {
    _within.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Offstage(
    offstage: !widget.shown,
    child: TickerMode(
      enabled: widget.shown,
      child: Focus(
        focusNode: _within,
        includeSemantics: false,
        descendantsAreFocusable: widget.shown,
        child: widget.child,
      ),
    ),
  );
}
