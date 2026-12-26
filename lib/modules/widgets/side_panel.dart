import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A panel from the side on a wide screen, keeping the page or video in sight.
Future<void> showSidePanel(
  BuildContext context, {
  required Widget child,
  bool dimBehind = true,
}) {
  // As a sheet does: what is dark over a video stays dark beside it.
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: dimBehind ? ShioriScrim.onImage : Colors.transparent,
    transitionDuration: ShioriMotion.of(context, ShioriMotion.enter),
    pageBuilder: (_, _, _) => themes.wrap(
      Builder(
        builder: (context) => Align(
          alignment: AlignmentDirectional.centerEnd,
          child: SizedBox(
            width: (MediaQuery.sizeOf(context).width * 0.45).clamp(
              320.0,
              460.0,
            ),
            height: double.infinity,
            child: Material(
              color: context.shiori.color.ink1,
              borderRadius: const BorderRadiusDirectional.horizontal(
                start: Radius.circular(ShioriShape.sheet),
              ),
              clipBehavior: Clip.antiAlias,
              // Its rows leave no room for a cutout on the screen's other side.
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: Directionality.of(context) == TextDirection.ltr,
                removeRight: Directionality.of(context) == TextDirection.rtl,
                child: SafeArea(child: child),
              ),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      textDirection: Directionality.of(context),
      position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: ShioriMotion.enterCurve),
      ),
      child: child,
    ),
  );
}

/// Closes the panel it sits in.
class SidePanelCloseButton extends StatelessWidget {
  const SidePanelCloseButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    onPressed: () => Navigator.pop(context),
    icon: const Icon(Symbols.close_rounded),
  );
}
