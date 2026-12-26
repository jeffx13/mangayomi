import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_ground_box.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/services/reader/page_ground.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

typedef ReaderBarBuilder = Widget Function(
  BuildContext context,
  double opacity,
);

/// The manga reader's bars, over the page: they come and go together with a
/// small way, share one blur, and are dark over a dark page.
class ReaderBars extends ConsumerWidget {
  const ReaderBars({
    super.key,
    required this.shown,
    required this.turned,
    required this.page,
    required this.top,
    required this.bottom,
  });

  final bool shown;

  /// Changes as the page under the bars does.
  final Listenable turned;

  /// The colors of the page on screen; null where they aren't known.
  final ValueListenable<PageGround?>? Function() page;
  final ReaderBarBuilder top;
  final ReaderBarBuilder bottom;

  /// The widest the bars get, so they stay bars in a wide window.
  static const maxWidth = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: shown ? 1 : 0),
      duration: ShioriMotion.of(context, ShioriMotion.enter),
      curve: shown ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
      builder: (context, t, _) {
        if (!shown && t == 0) return const SizedBox.shrink();
        return Positioned.fill(
          child: PageGroundListener(
            turned: turned,
            ground: page,
            builder: (context, ground, _) => _bars(context, ref, t, ground),
          ),
        );
      },
    );
  }

  Widget _bars(
    BuildContext context,
    WidgetRef ref,
    double t,
    PageGround? ground,
  ) {
    final wide = MediaQuery.orientationOf(context) == Orientation.landscape;
    final insets = MediaQuery.paddingOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    Widget bar(int? under, ReaderBarBuilder builder, double way) {
      final overDark =
          under != null &&
          ThemeData.estimateBrightnessForColor(Color(under)) == Brightness.dark;
      Widget child = Builder(builder: (context) => builder(context, t));
      if (overDark && !dark) {
        child = Theme(data: ref.watch(darkThemeProvider), child: child);
      }
      // A remote's Up and Down move past the page slider instead of sliding
      // it.
      if (isTv) {
        child = MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(navigationMode: NavigationMode.directional),
          child: child,
        );
      }
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: Transform.translate(
            offset: Offset(0, way * (1 - t)),
            child: ReaderChromeGate(
              shown: shown,
              child: ExcludeSemantics(excluding: !shown, child: child),
            ),
          ),
        ),
      );
    }

    return BackdropGroup(
      child: Stack(
        children: [
          Positioned(
            left: insets.left + ShioriSpace.s12,
            right: insets.right + ShioriSpace.s12,
            top: insets.top + ShioriSpace.s4,
            child: bar(
              wide ? ground?.color : ground?.top,
              top,
              -ShioriSpace.s16,
            ),
          ),
          Positioned(
            left: insets.left + ReaderBottomBar.margin,
            right: insets.right + ReaderBottomBar.margin,
            bottom: readerBarGap(context),
            child: MessagesAbove(
              shown: shown,
              gap: readerBarGap(context),
              child: bar(
                wide ? ground?.color : ground?.bottom,
                bottom,
                ShioriSpace.s16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
