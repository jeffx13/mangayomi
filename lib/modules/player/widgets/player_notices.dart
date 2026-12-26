import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/modules/player/mixins/anime_stall_mixin.dart';
import 'package:mangayomi/modules/player/providers/auto_play_next_provider.dart';
import 'package:mangayomi/modules/player/utils/player_lock.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/widgets/playback_failure_card.dart';
import 'package:mangayomi/modules/player/widgets/skip_pill.dart';
import 'package:mangayomi/modules/player/widgets/stall_card.dart';
import 'package:mangayomi/modules/player/widgets/up_next_card.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

// What the player shows over its video, each while there is something to say.

/// The dark page while nothing yet says whether the file is a picture or
/// sound alone: no controls of either, and only the way back.
class PlayerWaiting extends StatelessWidget {
  const PlayerWaiting({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.black,
    child: Stack(
      children: [
        Center(child: ShioriLoading(label: context.l10n.loading)),
        SafeArea(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              color: Colors.white,
              autofocus: isTv,
              icon: const BackButtonIcon(),
              onPressed: onBack,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Offers to skip the part playing now, or to go back to the one that was
/// just skipped by itself.
class SkipOfferPill extends riv.ConsumerWidget {
  const SkipOfferPill({
    super.key,
    required this.offer,
    required this.undo,
    required this.onSkip,
    required this.onUndo,
  });

  final ValueListenable<SkipSpan?> offer;
  final ValueNotifier<({SkipSpan span, Duration from})?> undo;
  final ValueChanged<SkipSpan> onSkip;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context, riv.WidgetRef ref) => ListenableBuilder(
    listenable: Listenable.merge([playerLocked, offer, undo]),
    builder: (context, _) {
      if (playerLocked.value) return const SizedBox.shrink();
      final l10n = context.l10n;
      final seconds = ref.read(aniSkipTimeoutLengthStateProvider);
      if (offer.value case final span?) {
        return SkipPill(
          key: ValueKey(span),
          label: switch (span.part) {
            SkipPart.opening => l10n.skip_opening,
            SkipPart.ending => l10n.skip_ending,
            SkipPart.recap => l10n.skip_recap,
          },
          seconds: seconds,
          onTap: () => onSkip(span),
        );
      }
      if (undo.value case final skip?) {
        final skipped = switch (skip.span.part) {
          SkipPart.opening => l10n.opening_skipped,
          SkipPart.ending => l10n.ending_skipped,
          SkipPart.recap => l10n.recap_skipped,
        };
        return SkipPill(
          key: ValueKey(skip),
          label: '$skipped · ${l10n.undo}',
          seconds: seconds,
          onTap: onUndo,
          onTimeout: () => undo.value = null,
        );
      }
      return const SizedBox.shrink();
    },
  );
}

/// The next episode over the last seconds, when the player is set to roll on:
/// says so, and lets the viewer stay.
class UpNextOffer extends riv.ConsumerWidget {
  const UpNextOffer({
    super.key,
    required this.stay,
    required this.endsIn,
    required this.goesOn,
    required this.onPlayNow,
    required this.onStay,
    required this.next,
    this.sound = false,
  });

  final bool sound;

  final Listenable stay;
  final ValueListenable<int?> endsIn;
  final bool Function() goesOn;
  final VoidCallback onPlayNow;
  final VoidCallback onStay;

  /// The episode that comes.
  final Chapter Function() next;

  @override
  Widget build(BuildContext context, riv.WidgetRef ref) {
    if (!ref.watch(autoPlayNextOf(sound: sound))) {
      return const SizedBox.shrink();
    }
    return ListenableBuilder(
      listenable: Listenable.merge([playerLocked, stay, playerSleep]),
      builder: (context, _) => playerLocked.value || !goesOn()
          ? const SizedBox.shrink()
          : ValueListenableBuilder<int?>(
              valueListenable: endsIn,
              builder: (context, seconds, _) => seconds == null
                  ? const SizedBox.shrink()
                  : riv.Consumer(builder: (_, ref, _) => _card(ref, seconds)),
            ),
    );
  }

  Widget _card(riv.WidgetRef ref, int seconds) {
    final chapter = next();
    final manga = chapter.manga.value!;
    final web = ref.episodeDetail(manga, chapter);
    final url = episodePicture(chapter, manga, web).url;
    return Builder(
      builder: (context) => UpNextCard(
        sound: sound,
        secondsLeft: seconds,
        name: chapterDisplayName(
          chapter,
          manga,
          context.l10n,
          byNumber: ref.read(chapterNumberDisplayProvider).contains(manga.id),
          web: web,
        ),
        // The title's cover again is no picture of the episode.
        picture: url == null || url == manga.imageUrl
            ? null
            : coverProvider(toImgUrl(url)),
        blurred:
            !(chapter.isRead ?? false) &&
            ref.watch(blurUnwatchedPicturesStateProvider),
        onPlayNow: onPlayNow,
        onCancel: onStay,
      ),
    );
  }
}

/// The card over a video that can't be played.
class PlaybackFailureNotice extends StatelessWidget {
  const PlaybackFailureNotice({
    super.key,
    required this.failure,
    required this.offline,
    this.source,
    this.onOtherSources,
  });

  final ValueListenable<PlaybackFailure?> failure;
  final ValueListenable<bool> offline;
  final String? source;

  /// Looks for the episode elsewhere; null where there is nowhere else.
  final VoidCallback? onOtherSources;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([failure, offline]),
    builder: (_, _) => switch (failure.value) {
      null => const SizedBox.shrink(),
      final failed => PlaybackFailureCard(
        failure: failed,
        offline: offline.value,
        source: source,
        onOtherSources: onOtherSources,
      ),
    },
  );
}

/// What to say of a video that stands still, or of a lost connection.
class PlaybackStallNotice extends StatelessWidget {
  const PlaybackStallNotice({
    super.key,
    required this.stall,
    required this.offline,
    required this.failure,
    this.onOtherSources,
  });

  final VoidCallback? onOtherSources;
  final ValueListenable<Stall?> stall;
  final ValueListenable<bool> offline;
  final ValueListenable<PlaybackFailure?> failure;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([stall, offline, failure, playerLocked]),
    builder: (_, _) => switch (stall.value) {
      _ when playerLocked.value => const SizedBox.shrink(),
      _ when offline.value && failure.value == null => const OfflineNotice(),
      final stall? => StallNotice(stall: stall, onOtherSources: onOtherSources),
      _ => const SizedBox.shrink(),
    },
  );
}
