import 'package:mangayomi/modules/player/mixins/anime_stall_mixin.dart';
import 'package:mangayomi/modules/player/widgets/player_card.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Says that the video stands still: with a way out, or for a torrent what it
/// waits for.
class StallNotice extends StatelessWidget {
  const StallNotice({super.key, required this.stall, this.onOtherSources});

  final VoidCallback? onOtherSources;

  final Stall stall;

  @override
  Widget build(BuildContext context) => switch (stall) {
    final StallOffer offer => _StallCard(offer, onOtherSources),
    final StallTorrent torrent => _TorrentWait(torrent),
  };
}

class _StallCard extends StatelessWidget {
  const _StallCard(this.offer, this.onOtherSources);

  final StallOffer offer;
  final VoidCallback? onOtherSources;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final circle = tokens.scaled(56);
    final other = offer.other;
    return PlayerCard(
      takesFocus: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s24,
          vertical: ShioriSpace.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: circle,
                height: circle,
                decoration: BoxDecoration(
                  color: c.ink2,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Symbols.hourglass_rounded,
                  size: circle * 0.5,
                  color: c.fg,
                ),
              ),
            ),
            const SizedBox(height: ShioriSpace.s12),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.stall_title,
                textAlign: TextAlign.center,
                style: tokens.text.section.copyWith(color: c.fg),
              ),
            ),
            const SizedBox(height: ShioriSpace.s16),
            Wrap(
              spacing: ShioriSpace.s8,
              runSpacing: ShioriSpace.s8,
              alignment: WrapAlignment.center,
              children: [
                ShioriButton.secondary(
                  onPressed: offer.go,
                  icon: other == null
                      ? Symbols.refresh_rounded
                      : Symbols.dns_rounded,
                  label: other == null
                      ? l10n.load_again
                      : l10n.try_server(other),
                  maxLines: 3,
                ),
                if (onOtherSources != null)
                  ShioriButton.quiet(
                    onPressed: onOtherSources,
                    icon: Symbols.travel_explore_rounded,
                    label: l10n.release_other_sources,
                  ),
                ShioriButton.quiet(
                  onPressed: offer.keepWaiting,
                  label: l10n.keep_waiting,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Says why a video stands still where there is no way out to offer.
class OfflineNotice extends StatelessWidget {
  const OfflineNotice({super.key});

  @override
  Widget build(BuildContext context) => _AboveRing(context.l10n.no_internet);
}

class _TorrentWait extends StatelessWidget {
  const _TorrentWait(this.wait);

  final StallTorrent wait;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final peers = wait.peers;
    final done = wait.done;
    final details = [
      if (peers != null) l10n.torrent_peers(peers),
      if (done != null) l10n.torrent_downloaded((done * 100).floor()),
    ].join(' · ');
    return _AboveRing(
      details.isEmpty
          ? l10n.torrent_waiting
          : '${l10n.torrent_waiting}\n$details',
    );
  }
}

/// Above the middle, clear of the ring that turns there and of the padlock,
/// which upright stands under the picture.
class _AboveRing extends StatelessWidget {
  const _AboveRing(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      // Sideways the buttons take more of the height.
      alignment: MediaQuery.orientationOf(context) == Orientation.portrait
          ? const Alignment(0, -0.4)
          : const Alignment(0, -0.55),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s24),
        child: Semantics(liveRegion: true, child: ShioriOverlayLabel(text)),
      ),
    ),
  );
}
