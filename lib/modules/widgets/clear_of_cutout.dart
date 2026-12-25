import 'package:material_ui/material_ui.dart';

/// App bars and list tiles keep clear of the side cutout by themselves; other
/// things would start under it.
class ClearOfCutout extends StatelessWidget {
  const ClearOfCutout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: SafeArea(top: false, bottom: false, child: child),
  );
}
