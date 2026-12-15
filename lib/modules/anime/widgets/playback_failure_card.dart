import 'package:mangayomi/modules/anime/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Why the video can't be played, in the middle of the player until it plays
/// again. It is opaque: the player still counts as buffering then, and turns
/// its ring behind it.
class PlaybackFailureCard extends StatelessWidget {
  const PlaybackFailureCard({super.key, required this.failure});

  final PlaybackFailure failure;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ShioriSpace.s24),
        child: Material(
          color: context.shiori.color.ink1,
          borderRadius: BorderRadius.circular(ShioriShape.card),
          child: ErrorState(
            compact: true,
            detail: failure.reason,
            onRetry: failure.retry,
            secondaryLabel: failure.other,
            secondaryIcon: Symbols.dns_rounded,
            onSecondary: failure.playOther,
          ),
        ),
      ),
    ),
  );
}
