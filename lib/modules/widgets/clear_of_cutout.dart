import 'package:material_ui/material_ui.dart';

/// [child], a page or its body, clear of the camera cutout at the side of a
/// phone held sideways. App bars and list tiles keep clear of it by
/// themselves; a heading, a cover or a card would start under it.
class ClearOfCutout extends StatelessWidget {
  const ClearOfCutout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: SafeArea(top: false, bottom: false, child: child),
  );
}
