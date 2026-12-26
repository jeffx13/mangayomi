import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga_reader/widgets/navigation_overlay.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_gesture_handler.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_top_bar.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_interactive_region.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';

/// The tap zones, the flash and the map of the zones, over the page.
class ReaderOverlays extends ConsumerWidget {
  final bool isReverseHorizontal;
  final VoidCallback onToggleUI;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final ScrollController? strip;

  /// Whether the reader's bars are up.
  final bool barsShown;

  final bool isFlashing;
  final Color flashOverlayColor;

  final bool showNavigationOverlay;
  final VoidCallback onCloseNavigationOverlay;

  const ReaderOverlays({
    super.key,
    required this.isReverseHorizontal,
    required this.onToggleUI,
    required this.onPreviousPage,
    required this.onNextPage,
    this.strip,
    this.barsShown = false,
    required this.isFlashing,
    required this.flashOverlayColor,
    required this.showNavigationOverlay,
    required this.onCloseNavigationOverlay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usePageTapZones = ref.watch(usePageTapZonesStateProvider);
    return Stack(
      children: [
        Consumer(
          builder: (context, ref, child) {
            final navigationLayout = ref.watch(
              readerNavigationLayoutStateProvider,
            );
            final tappingInversion = ref.watch(tappingInversionStateProvider);
            final locked = readerLock.locked.value;
            final zones = ReaderGestureHandler(
              usePageTapZones: usePageTapZones,
              navigationLayout: navigationLayout,
              tappingInversion: tappingInversion,
              isRTL: isReverseHorizontal,
              onToggleUI: onToggleUI,
              onPreviousPage: onPreviousPage,
              onNextPage: onNextPage,
              onLongPress: locked ? readerLock.showPadlock : null,
              strip: strip,
              // A screen reader's columns keep clear of the bars.
              namedPadding: barsShown
                  ? EdgeInsets.only(
                      top:
                          MediaQuery.paddingOf(context).top +
                          ReaderTopBar.height +
                          ShioriSpace.s8,
                      bottom: ReaderBottomBar.heightAbove(
                        context,
                        names: ref.watch(barNamesProvider),
                      ),
                    )
                  : EdgeInsets.zero,
            );
            // Locked, the zones take what the page's own buttons would.
            return locked
                ? zones
                : ReaderInteractiveHitTestBlocker(child: zones);
          },
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: isFlashing ? 1.0 : 0.0,
              duration: ShioriMotion.fast,
              curve: Curves.easeInOut,
              child: Container(color: flashOverlayColor),
            ),
          ),
        ),
        if (showNavigationOverlay)
          Positioned.fill(
            child: ReaderNavigationOverlay(
              // With tap zones off every tap only toggles the bars.
              navigationLayout: usePageTapZones
                  ? ref.watch(readerNavigationLayoutStateProvider)
                  : 5,
              tappingInversion: ref.watch(tappingInversionStateProvider),
              isRTL: isReverseHorizontal,
              onClose: onCloseNavigationOverlay,
            ),
          ),
      ],
    );
  }
}
