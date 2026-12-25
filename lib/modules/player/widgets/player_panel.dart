import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The ground of the controls at the foot of the player: dark glass over the
/// video, in either theme. The TV keeps its solid panel.
class PlayerPanel extends ConsumerWidget {
  const PlayerPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      ShioriSpace.s12,
      ShioriSpace.s8,
      ShioriSpace.s12,
      ShioriSpace.s4,
    ),
    this.maxWidth = 960,
    this.opacity = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;

  /// Of the glass and what is on it, as the panel comes and goes.
  final double opacity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isTv) {
      return ShioriOverlayPanel(
        padding: padding,
        maxWidth: maxWidth,
        child: child,
      );
    }
    return Theme(
      data: ref.watch(darkThemeProvider),
      child: Builder(
        builder: (context) => Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Behind rather than around: the glass clips, and the bubble
                // over the timeline stands above the panel.
                Positioned.fill(
                  child: ShioriGlass(
                    opacity: opacity,
                    child: const SizedBox.expand(),
                  ),
                ),
                Opacity(
                  opacity: opacity,
                  child: IconTheme.merge(
                    data: const IconThemeData(color: Colors.white),
                    child: DefaultTextStyle.merge(
                      style: context.shiori.text.meta.copyWith(
                        color: Colors.white,
                      ),
                      child: Padding(padding: padding, child: child),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
