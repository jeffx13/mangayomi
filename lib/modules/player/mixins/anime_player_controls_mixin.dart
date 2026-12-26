import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/modules/player/widgets/player_title.dart';
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/mixins/anime_mpv_bridge_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_settings_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/always_on_top.dart';
import 'package:mangayomi/modules/player/utils/player_shortcuts.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/player/utils/seek_clamp.dart';
import 'package:mangayomi/modules/player/utils/track_list_builder.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_controls.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_bar_title.dart';
import 'package:mangayomi/services/opened_videos.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/modules/widgets/skip_seconds_icon.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/modules/player/widgets/desktop_volume_button.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';
import 'package:shiori/shiori.dart';

/// Builds the top, bottom, TV, and mobile HUD control bars, seek/chapter pills,
/// and keyboard/TV-remote shortcut bindings for the anime player.
mixin AnimePlayerControlsMixin<T extends riv.ConsumerStatefulWidget>
    on
        riv.ConsumerState<T>,
        AlwaysOnTopStateMixin<T>,
        AnimeMpvBridgeMixin<T>,
        AnimeTrackSelectionMixin<T>,
        AnimePlaybackFailureMixin<T>,
        AnimePlayerSettingsMixin<T> {
  VideoController get controlsVideoController;
  ValueNotifier<Duration?> get controlsTempPosition;
  ValueNotifier<bool> get controlsIsLocked;

  /// Whether the player's buttons show.
  ValueNotifier<bool> get controlsShown;
  ValueNotifier<int> get controlsReveal;
  FocusNode get controlsTvPanelFocus;
  bool get controlsHasNextEpisode => mpvStreamController.hasNextEpisode;
  VoidCallback get controlsGoBackToDetail;
  void openTitle();
  VoidCallback get controlsChangeFit;
  VoidCallback get controlsEnterPip;
  Future<void> Function(bool isFullscreen) get controlsToggleFullscreen;
  VoidCallback get controlsOpenTvSettingsPanel;
  Widget castButton();

  bool _playAfterOverlay = false;

  /// Plays on afterwards only if it was playing and no other episode was
  /// picked: that one's player takes over.
  void pauseWhileOpen(bool closed) {
    if (!closed || ReaderChapterNavigation.isNavigatingToChapter) {
      _playAfterOverlay = mpvBridgePlayer.state.playing;
      mpvBridgePlayer.pause();
    } else if (_playAfterOverlay) {
      _playAfterOverlay = false;
      mpvBridgePlayer.play();
    }
  }

  /// What Previous or Next does, by chapter in a sound-only file that has
  /// them and then by episode; null where there is neither.
  VoidCallback? previousOrNext({required bool next}) {
    final episode = next
        ? controlsHasNextEpisode
        : mpvStreamController.hasPreviousEpisode;
    if (!episode && !fileChapters.has(next: next)) return null;
    return () {
      if (fileChapters.go(next: next) || !episode) return;
      mpvPushToNewEpisode(
        context,
        next
            ? mpvStreamController.getNextEpisode()
            : mpvStreamController.getPrevEpisode(),
      );
    };
  }

  /// The outer button of the desktop bar, faint where it leads nowhere, so
  /// that the others stay where they are.
  Widget previousOrNextButton({required bool next}) => ListenableBuilder(
    listenable: fileChapters.changes,
    builder: (context, _) {
      final inFile = fileChapters.has(next: next);
      final l10n = context.l10n;
      return ShioriOverlayIconButton(
        tooltip: inFile
            ? (next ? l10n.next_chapter : l10n.previous_chapter)
            : !controlsHasPicture
            ? (next ? l10n.next_file : l10n.previous_file)
            : (next ? l10n.next_episode : l10n.previous_episode),
        size: 22,
        onPressed: previousOrNext(next: next),
        icon: Icon(
          next ? Symbols.skip_next_rounded : Symbols.skip_previous_rounded,
          fill: 1,
        ),
      );
    },
  );

  Widget chapterMarkWidget() {
    return ValueListenableBuilder(
      valueListenable: mpvCurrentChapterMark,
      builder: (context, value, child) {
        // The marks of the previous video can be gone while the index stays.
        final chapter = value == null
            ? null
            : mpvChapterMarks.value.elementAtOrNull(value);
        if (chapter == null) return const SizedBox.shrink();
        // A chapter with no title of its own is named by its start alone,
        // not " - 00:00".
        final start = Duration(milliseconds: chapter.$2).label();
        final label = chapter.$1.trim().isEmpty
            ? start
            : "${chapter.$1} · $start";
        void onPressed() =>
            openPlayerSettings(context, section: PlayerSection.chapters);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s4),
          child: PlayerPillButton(
            icon: Symbols.bookmark_rounded,
            label: label,
            tooltip: label,
            onTap: onPressed,
          ),
        );
      },
    );
  }

  /// The episode as the series' list names it: its title, or "Episode 3".
  String episodeLabel() {
    final episode = settingsEpisode;
    final manga = episode.manga.value;
    if (manga == null) return episode.name ?? '';
    return chapterDisplayName(
      episode,
      manga,
      context.l10n,
      byNumber: ref.watch(
        chapterNumberDisplayProvider.select((ids) => ids.contains(manga.id)),
      ),
      web: ref.episodeDetail(manga, episode),
    );
  }

  Widget tvControls() {
    final label = episodeLabel();
    return ListenableBuilder(
      listenable: fileChapters.changes,
      builder: (context, _) =>
          _tvControls(fileChapters.name(context.l10n) ?? label),
    );
  }

  Widget _tvControls(String label) {
    return TvPlayerControls(
      shown: controlsShown,
      player: mpvBridgePlayer,
      revealControls: controlsReveal,
      title: settingsEpisode.manga.value?.name ?? '',
      episodeLabel: label,
      sound: !controlsHasPicture,
      // pop, not maybePop: the on-screen arrow goes past the PopScope that has
      // the remote's Back hide the panel first.
      onBack: controlsGoBackToDetail,
      onTitle: openTitle,
      onRestart: () => mpvBridgePlayer.seek(Duration.zero),
      skip: ref.watch(defaultDoubleTapToSkipLengthStateProvider),
      onSkip: (seconds) => unawaited(mpvSeekBy(seconds)),
      onSettings: () {
        if (isTv) {
          controlsOpenTvSettingsPanel();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) controlsTvPanelFocus.requestFocus();
          });
        } else {
          openPlayerSettings(context);
        }
      },
      onPrevious: previousOrNext(next: false),
      onNext: previousOrNext(next: true),
      qualityListenable: selectedVideoPrefs,
      buildQualityOptions: buildTvQualityOptions,
      speedListenable: settingsPlaybackSpeed,
      onSetSpeed: settingsSetPlaybackSpeed,
      onPickSubtitle: (track) => unawaited(pickSubtitleTrack(track)),
    );
  }

  /// The qualities a TV's settings panel lists.
  List<TrackOption> tvQualityOptions() {
    final videoQuality = buildVideoQualityOptions(
      player: trackPlayer,
      videos: trackVideos,
      isLocal: isLocalForTracks,
    );
    return videoQuality.map((quality) {
      final selected =
          selectedVideoPrefs.value!.videoTrack!.title ==
              quality.videoTrack!.title ||
          isLocalForTracks;
      return (
        label: isLocalForTracks
            ? firstVideoForTracks.quality
            : quality.videoTrack!.title!,
        selected: selected,
        onTap: () {
          if (selectedVideoPrefs.value?.videoTrack?.id ==
              quality.videoTrack?.id) {
            return;
          }
          switchVideo(quality);
        },
      );
    }).toList();
  }

  /// The same under short names, for the TV's buttons; none for a local file.
  List<TrackOption> buildTvQualityOptions() => [
    if (!isLocalForTracks)
      for (final option in tvQualityOptions())
        (
          label: shortQualityLabel(option.label),
          selected: option.selected,
          onTap: option.onTap,
        ),
  ];

  List<TrackOption> tvSubtitleOptions() {
    final uniqueSubtitle = buildUniqueSubtitleOptions(
      player: trackPlayer,
      video: firstVideoForTracks,
      isLocal: isLocalForTracks,
    );
    final effective = effectiveSubtitleTrack;
    return uniqueSubtitle.map((sub) {
      final isNone = sub.subtitle?.id == 'no';
      final title = isNone ? context.l10n.off : sub.title!;
      final selected = isNone
          ? (effective == null || effective.id == 'no')
          : isSubtitleTrackSelected(sub.subtitle, effective);
      return (
        label: title,
        selected: selected,
        onTap: () {
          try {
            unawaited(pickSubtitleTrack(sub.subtitle!));
          } catch (_) {}
        },
      );
    }).toList();
  }

  List<TrackOption> tvAudioOptions() {
    final uniqueAudio = buildUniqueAudioOptions(
      player: trackPlayer,
      video: firstVideoForTracks,
      numbered: context.l10n.track_number,
    );
    final effective = effectiveAudioTrack;
    return uniqueAudio.map((aud) {
      final isNone = aud.audio?.id == "no";
      final title = isNone ? context.l10n.off : aud.title!;
      final selected = isNone
          ? (effective == null || effective.id == "no")
          : isAudioTrackSelected(aud.audio, effective);
      return (
        label: title,
        selected: selected,
        onTap: () {
          try {
            unawaited(pickAudioTrack(aud.audio!));
          } catch (_) {}
        },
      );
    }).toList();
  }

  bool usesCompactPortraitControls(BuildContext context) {
    return !isDesktop &&
        !isTv &&
        usesCompactPortraitPlayerControls(
          orientation: MediaQuery.orientationOf(context),
          width: MediaQuery.sizeOf(context).width,
        );
  }

  /// Seeks [seconds] back (negative) or on, the count drawn in the arrow.
  Widget desktopSeekButton(BuildContext context, int seconds) {
    final back = seconds < 0;
    final count = seconds.abs();
    return ShioriOverlayIconButton(
      tooltip: back
          ? context.l10n.shortcut_seek_back(count)
          : context.l10n.shortcut_seek_forward(count),
      size: 26,
      onPressed: () => mpvSeekBy(seconds),
      icon: SkipSecondsIcon(seconds: count, forward: !back),
    );
  }

  Widget btnToShowShareScreenshot(
    Chapter episode, {
    void Function(bool)? onChanged,
  }) {
    return IconButton(
      tooltip: context.l10n.share,
      onPressed: () async {
        onChanged?.call(false);
        await settingsShareScreenshot(context, episode);
        onChanged?.call(true);
      },
      icon: Icon(Icons.adaptive.share, color: Colors.white),
    );
  }

  /// [instead] stands where the name does and [last] ends the row, for a page
  /// of sound whose text shows.
  Widget topButtonBar(BuildContext context, {Widget? instead, Widget? last}) {
    final compactPortrait = usesCompactPortraitControls(context);
    // A file of sound names itself on its page, and lists from its bar.
    final sound = !isTv && !controlsHasPicture;

    Widget episodesButton() {
      return btnToShowChapterListDialog(
        context,
        context.l10n.episodes,
        settingsEpisode,
        // Wider than tall, the list opens beside the video, which keeps
        // playing; the sheet from the bottom covers it, so that pauses.
        onChanged: (closed) {
          final size = MediaQuery.sizeOf(context);
          if (closed || size.width <= size.height) pauseWhileOpen(closed);
        },
        iconColor: Colors.white,
      );
    }

    // The series and the episode, as the readers' bars and the loading
    // state name them.
    final title = Padding(
      padding: EdgeInsetsDirectional.only(
        start: compactPortrait ? 0 : ShioriSpace.s8,
        end: ShioriSpace.s8,
      ),
      child: sound
          ? instead ?? const SizedBox.shrink()
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: PlayerTitle(
                onTap: isOpenedVideo(settingsEpisode.manga.value)
                    ? null
                    : openTitle,
                child: ChapterBarTitle(chapter: settingsEpisode, onImage: true),
              ),
            ),
    );

    Widget pipButton() => IconButton(
      tooltip: context.l10n.picture_in_picture,
      icon: const Icon(
        Symbols.picture_in_picture_alt_rounded,
        color: Colors.white,
      ),
      onPressed: controlsEnterPip,
    );

    // Who and where at the top; what changes while watching is at the foot.
    return MobilePlayerTopSafeArea(
      isDesktop: isDesktop,
      child: MobilePlayerTopControlsLayout(
        compactPortrait: compactPortrait,
        backButton: ShioriOverlayIconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          size: 24,
          onPressed: controlsGoBackToDetail,
          icon: const BackButtonIcon(),
        ),
        title: title,
        wideActions: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (supportsAlwaysOnTop)
              IconButton(
                tooltip: context.l10n.always_on_top,
                icon: const Icon(
                  fill: 1,
                  Symbols.push_pin_rounded,
                  color: Colors.white,
                ),
                onPressed: toggleAlwaysOnTop,
              ),
            if (isMobile && !isTv && controlsHasPicture) pipButton(),
            if (!sound) episodesButton(),
            castButton(),
            // A phone shares from the settings.
            if (isDesktop && !sound)
              btnToShowShareScreenshot(
                settingsEpisode,
                onChanged: pauseWhileOpen,
              ),
            ?last,
          ],
        ),
        portraitActions: MobilePlayerPortraitActionTheme(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isMobile && !isTv && controlsHasPicture) pipButton(),
              if (!sound)
                KeyedSubtree(
                  key: const ValueKey('mobile-player-portrait-episodes'),
                  child: episodesButton(),
                ),
              castButton(),
              ?last,
            ],
          ),
        ),
      ),
    );
  }

  /// The keys of a phone's keyboard or a TV remote, which media_kit binds for
  /// a desktop only.
  Widget wrapWithPlayerShortcuts(Widget child) {
    void seekBy(int seconds) {
      mpvBridgePlayer.seekClamped(Duration(seconds: seconds));
    }

    int skip() => ref.read(defaultDoubleTapToSkipLengthStateProvider);
    final bindings = ref.watch(keyBindingsStateProvider);
    final actions = <PlayerShortcut, VoidCallback>{
      PlayerShortcut.playPause: mpvBridgePlayer.playOrPause,
      PlayerShortcut.seekBackLong: () => seekBy(-playerLongSeekSeconds),
      PlayerShortcut.seekForwardLong: () => seekBy(playerLongSeekSeconds),
      PlayerShortcut.skipIntro: () => seekBy(
        seriesPicks.introLength ??
            ref.read(defaultSkipIntroLengthStateProvider),
      ),
      PlayerShortcut.mute: () => toggleMute(mpvBridgePlayer),
      PlayerShortcut.previousEpisode: () => previousOrNext(next: false)?.call(),
      PlayerShortcut.nextEpisode: () => previousOrNext(next: true)?.call(),
      // No window to leave full screen here, so Esc goes back.
      PlayerShortcut.exitFullScreen: () => Navigator.maybePop(context),
      if (ref.watch(learningProvider.select((o) => o.lineButtons)))
        for (final (shortcut, by) in const [
          (PlayerShortcut.lineBack, -1),
          (PlayerShortcut.lineAgain, 0),
          (PlayerShortcut.lineNext, 1),
        ])
          shortcut: () =>
              unawaited(PlayerLines.of(mpvBridgePlayer)?.stepLine(by)),
    };
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        for (final MapEntry(key: shortcut, value: action) in actions.entries)
          for (final combo in bindings[shortcut]!) combo.activator: action,
        const SingleActivator(LogicalKeyboardKey.mediaPlayPause): () {
          mpvBridgePlayer.playOrPause();
        },
        const SingleActivator(LogicalKeyboardKey.mediaPlay): () {
          mpvBridgePlayer.play();
        },
        const SingleActivator(LogicalKeyboardKey.mediaPause): () {
          mpvBridgePlayer.pause();
        },
        // The arrows stay unbound: they move d-pad focus on a TV.
        const SingleActivator(LogicalKeyboardKey.mediaRewind): () =>
            seekBy(-skip()),
        const SingleActivator(LogicalKeyboardKey.mediaFastForward): () =>
            seekBy(skip()),
        const SingleActivator(LogicalKeyboardKey.mediaTrackNext): () {
          if (mounted) previousOrNext(next: true)?.call();
        },
        const SingleActivator(LogicalKeyboardKey.mediaTrackPrevious): () {
          if (mounted) previousOrNext(next: false)?.call();
        },
      },
      child: MouseRegion(
        // A mouse has no d-pad, so hover and clicks reveal the controls.
        onEnter: (_) => controlsReveal.value++,
        onHover: (_) => controlsReveal.value++,
        child: Listener(
          // Not on touch: the controls toggle on tap, and a reveal here
          // would make that tap hide them again.
          onPointerDown: (event) {
            if (event.kind == PointerDeviceKind.mouse) controlsReveal.value++;
          },
          child: Focus(autofocus: true, onKeyEvent: onPlayerKey, child: child),
        ),
      ),
    );
  }

  // A d-pad press reveals the controls; ignored, so that focus still moves.
  KeyEventResult onPlayerKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      final k = event.logicalKey;
      final isNav =
          k == LogicalKeyboardKey.arrowUp ||
          k == LogicalKeyboardKey.arrowDown ||
          k == LogicalKeyboardKey.arrowLeft ||
          k == LogicalKeyboardKey.arrowRight ||
          k == LogicalKeyboardKey.select ||
          k == LogicalKeyboardKey.enter ||
          k == LogicalKeyboardKey.numpadEnter ||
          k == LogicalKeyboardKey.gameButtonA;
      if (isNav) controlsReveal.value++;
    }
    return KeyEventResult.ignored;
  }
}
