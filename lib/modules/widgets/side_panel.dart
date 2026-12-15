import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Opens [child] in a panel from the side, over a screen wider than tall: the
/// page or the video stays in sight beside it, where a sheet from the bottom
/// would cover most of it. [dimBehind] darkens what is beside it.
Future<void> showSidePanel(
  BuildContext context, {
  required Widget child,
  bool dimBehind = true,
}) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: dimBehind ? ShioriScrim.onImage : Colors.transparent,
  transitionDuration: ShioriMotion.of(context, ShioriMotion.enter),
  pageBuilder: (context, _, _) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: SizedBox(
      width: (MediaQuery.sizeOf(context).width * 0.45).clamp(320.0, 460.0),
      height: double.infinity,
      child: Material(
        color: context.shiori.color.ink1,
        borderRadius: const BorderRadiusDirectional.horizontal(
          start: Radius.circular(ShioriShape.sheet),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(left: false, child: child),
      ),
    ),
  ),
  transitionBuilder: (context, animation, _, child) => SlideTransition(
    position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: animation, curve: ShioriMotion.enterCurve),
    ),
    child: child,
  ),
);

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
