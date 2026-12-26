import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/modules/player/widgets/player_card.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Opaque: the player still counts as buffering and turns its ring behind.
class PlaybackFailureCard extends StatelessWidget {
  const PlaybackFailureCard({
    super.key,
    required this.failure,
    this.offline = false,
    this.source,
    this.onOtherSources,
  });

  final VoidCallback? onOtherSources;

  final PlaybackFailure failure;
  final bool offline;

  /// Who was asked for the video; null for a file of this device.
  final String? source;

  @override
  Widget build(BuildContext context) => PlayerCard(
    child: ErrorState(
      compact: true,
      who: source,
      message: offline
          ? context.l10n.no_internet
          : failure.said ?? _what(context),
      detail: failure.said == null ? failure.reason : null,
      onRetry: failure.retry,
      secondaryLabel: failure.other,
      secondaryIcon: Symbols.dns_rounded,
      onSecondary: failure.playOther,
      more: onOtherSources == null
          ? null
          : ShioriButton.quiet(
              label: context.l10n.release_other_sources,
              icon: Symbols.travel_explore_rounded,
              onPressed: onOtherSources,
            ),
    ),
  );

  /// What failed; null where the cause says who does not answer.
  String? _what(BuildContext context) =>
      switch (sourceProblem(failure.reason)) {
        SourceProblem.siteDown ||
        SourceProblem.timedOut ||
        SourceProblem.noConnection ||
        SourceProblem.siteNotFound when source != null => null,
        _ when source != null => context.l10n.player_video_failed_from(source!),
        _ => context.l10n.player_video_failed,
      };
}
