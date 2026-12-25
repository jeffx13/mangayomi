import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/modules/player/widgets/player_card.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Opaque: the player still counts as buffering and turns its ring behind.
class PlaybackFailureCard extends StatelessWidget {
  const PlaybackFailureCard({
    super.key,
    required this.failure,
    this.offline = false,
  });

  final PlaybackFailure failure;
  final bool offline;

  @override
  Widget build(BuildContext context) => PlayerCard(
    child: ErrorState(
      compact: true,
      message: offline ? context.l10n.no_internet : failure.said,
      detail: failure.said == null ? failure.reason : null,
      onRetry: failure.retry,
      secondaryLabel: failure.other,
      secondaryIcon: Symbols.dns_rounded,
      onSecondary: failure.playOther,
    ),
  );
}
