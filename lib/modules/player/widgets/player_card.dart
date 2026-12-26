import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What the player has to say, on a card in the middle of the video.
class PlayerCard extends StatefulWidget {
  const PlayerCard({super.key, required this.child, this.takesFocus = false});

  final Widget child;

  /// On a TV, whether the remote goes to the card's first button: the
  /// controls hold their focus to themselves, out of the arrows' reach.
  final bool takesFocus;

  @override
  State<PlayerCard> createState() => _PlayerCardState();
}

class _PlayerCardState extends State<PlayerCard> {
  final _scope = FocusScopeNode(debugLabel: 'playerCard');

  @override
  void initState() {
    super.initState();
    if (!widget.takesFocus || !isTv) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scope.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final low = isSideways(MediaQuery.sizeOf(context));
    return Align(
      // The bar at the foot is the higher one.
      alignment: low ? const Alignment(0, -0.5) : Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: low ? 560 : 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ShioriSpace.s24),
          child: FocusScope(
            node: _scope,
            child: Material(
              color: context.shiori.color.ink1,
              borderRadius: BorderRadius.circular(ShioriShape.card),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
