import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// Play and pause for auto-scroll, in the vertical strips it runs in.
class ReaderAutoScrollButton extends StatelessWidget {
  final bool isContinuousMode;

  final bool isUiVisible;

  final ValueNotifier<bool> autoScrollPage;

  final ValueNotifier<bool> autoScroll;

  final VoidCallback onToggle;

  const ReaderAutoScrollButton({
    super.key,
    required this.isContinuousMode,
    required this.isUiVisible,
    required this.autoScrollPage,
    required this.autoScroll,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (!isContinuousMode) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 0,
      right: 0,
      child: isUiVisible
          ? const SizedBox.shrink()
          : ValueListenableBuilder(
              valueListenable: autoScrollPage,
              builder: (context, isEnabled, child) => isEnabled
                  ? ValueListenableBuilder(
                      valueListenable: autoScroll,
                      // On the scrim the page number uses, so it reads on a
                      // white page as on a black one, clear of the edges.
                      builder: (context, isPlaying, child) => Padding(
                        padding: EdgeInsets.fromLTRB(
                          0,
                          0,
                          ShioriSpace.s12,
                          MediaQuery.paddingOf(context).bottom +
                              ShioriSpace.s12,
                        ),
                        child: IconButton(
                          tooltip: isPlaying
                              ? context.l10n.pause
                              : context.l10n.play,
                          onPressed: onToggle,
                          style: IconButton.styleFrom(
                            backgroundColor: ShioriScrim.underText,
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(
                            fill: 1,
                            isPlaying
                                ? Symbols.pause_rounded
                                : Symbols.play_arrow_rounded,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
    );
  }
}
