import 'package:material_ui/material_ui.dart';

/// A page under another, or of a tab not in reach, stays as the screen last had
/// it: turning the phone builds only what is in sight.
class StillWhileHidden extends StatefulWidget {
  const StillWhileHidden({super.key, required this.child});

  final Widget child;

  @override
  State<StillWhileHidden> createState() => _StillWhileHiddenState();
}

class _StillWhileHiddenState extends State<StillWhileHidden> {
  MediaQueryData? _seen;

  @override
  Widget build(BuildContext context) {
    final now = MediaQuery.of(context);
    if (TickerMode.valuesOf(context).enabled) _seen = now;
    return MediaQuery(data: _seen ??= now, child: widget.child);
  }
}
