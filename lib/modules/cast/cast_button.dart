import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// Opens the list of TVs, and shows whether one is being cast to.
class CastButton extends StatelessWidget {
  const CastButton({super.key, required this.cast, required this.onPressed});

  final CastController cast;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cast,
    builder: (context, _) => IconButton(
      tooltip: context.l10n.cast,
      icon: Icon(
        cast.active ? Symbols.cast_connected_rounded : Symbols.cast_rounded,
        color: Colors.white,
      ),
      onPressed: onPressed,
    ),
  );
}
