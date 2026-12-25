import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/modules/player/widgets/book_chapters.dart';
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/cast/anime_cast_mixin.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/downloads/download_ahead.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/player/player_session.dart';
import 'package:mangayomi/modules/player/providers/state_provider.dart';
import 'package:mangayomi/modules/player/mixins/anime_episode_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_kept_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_mpv_bridge_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_background_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_bar_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_controls_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_orientation_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_session_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_settings_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_sleep_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_stall_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/always_on_top.dart';
import 'package:mangayomi/modules/player/utils/player_lifecycle.dart';
import 'package:mangayomi/modules/player/utils/player_lock.dart';
import 'package:mangayomi/modules/player/utils/player_setup.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/desktop.dart';
import 'package:mangayomi/modules/player/widgets/gesture_hint_overlay.dart';
import 'package:mangayomi/modules/player/widgets/mobile.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/widgets/player_notices.dart';
import 'package:mangayomi/modules/player/widgets/series_end_card.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_view.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_settings_panel.dart';
import 'package:mangayomi/modules/player/widgets/video_layers.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:shiori/shiori.dart';

/// The player of one episode, once its videos are here.
class AnimeStreamPage extends riv.ConsumerStatefulWidget {
  final List<vid.Video> videos;
  final Chapter episode;
  final String defaultSubtitle;
  final bool isLocal;
  final bool isTorrent;
  final Directory? mpvDirectory;
  final void Function(bool) desktopFullScreenPlayer;
  final VoidCallback onEpisodeReplacement;

  /// Told the episode the player went on to while the page was off screen.
  final void Function(Chapter episode) onEpisodeChanged;

  /// Opened in place of the previous or next episode's player.
  final bool continuing;

  final PlayerSession session;

  /// Without a page: a book plays on, and nothing of it is drawn.
  final bool kept;
  const AnimeStreamPage({
    super.key,
    required this.session,
    required this.kept,
    required this.defaultSubtitle,
    required this.isLocal,
    required this.videos,
    required this.episode,
    required this.isTorrent,
    required this.desktopFullScreenPlayer,
    required this.onEpisodeReplacement,
    required this.onEpisodeChanged,
    this.continuing = false,
    required this.mpvDirectory,
  });

  @override
  riv.ConsumerState<AnimeStreamPage> createState() => _AnimeStreamPageState();
}

class _AnimeStreamPageState extends riv.ConsumerState<AnimeStreamPage>
    with
        AlwaysOnTopStateMixin,
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        AnimePlayerSessionMixin,
        AnimeMpvBridgeMixin,
        AnimeTrackSelectionMixin,
        AnimePlaybackFailureMixin,
        AnimeStallMixin,
        AnimeSkipMixin,
        AnimeSleepMixin,
        AnimePlayerSettingsMixin,
        AnimeCastMixin,
        AnimePlayerControlsMixin,
        AnimePlayerBarMixin,
        AnimePlayerOrientationMixin,
        AnimePlayerBackgroundMixin,
        AnimeEpisodeMixin,
        AnimeKeptMixin {
  /// The gesture guide, over the first video on a phone only: a desktop
  /// has a pointer and a TV a remote, neither of which swipes.
  late bool _showGestureHint = !isDesktop && !isTv && shouldShowGestureHint();

  /// Whether its page was closed meanwhile.
  bool _cameBack = false;

  /// Runs while a file nothing tells of may still turn out to be sound: one
  /// that takes longer gets the buttons of a video, to change its server.
  Timer? _waits;
  riv.ProviderSubscription<PlayerSubtitleSettings>? _subSettingsSub;
  int lastRpcTimestampUpdate = DateTime.now().millisecondsSinceEpoch;

  late final StreamSubscription<Duration> _currentPositionSub;
  late final StreamSubscription<String> _playerErrorSub;
  StreamSubscription<Tracks>? _tracksSub;
  StreamSubscription<Track>? _trackSub;
  late final StreamSubscription<Duration> _currentTotalDurationSub;
  late final StreamSubscription<bool> _completed;

  // A TV docks the video left of its settings.
  bool _tvSettingsOpen = false;
  // Named, so that Left and Right cross the split.
  final FocusNode _tvVideoFocus = FocusNode(debugLabel: 'tvVideoFrame');
  final FocusNode _tvPanelFocus = FocusNode(debugLabel: 'tvPanelHeader');

  @override
  RemotePlayback? get backgroundRemote => cast.active ? cast : null;
  @override
  void castUpdateNowPlaying() => remoteMoved();
  @override
  Widget castOffer() => _skipOffer();
  @override
  VoidCallback get controlsGoBackToDetail => goBackToDetail;
  @override
  VoidCallback get controlsChangeFit => changeFit;
  @override
  VoidCallback get controlsEnterPip =>
      () => pip.enter(videoController, autoEnter: _pipOnLeave);
  @override
  Future<void> Function(bool isFullscreen) get controlsToggleFullscreen =>
      (isFullscreen) =>
          switchFullscreen(isFullscreen, widget.desktopFullScreenPlayer);
  @override
  VoidCallback get controlsOpenTvSettingsPanel =>
      () => setState(() => _tvSettingsOpen = true);
  @override
  FocusNode get controlsTvPanelFocus => _tvPanelFocus;

  void _updateRpcTimestamp() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (lastRpcTimestampUpdate + 5000 < now) {
      if (total.value != null) {
        discord?.updateChapterTimestamp(position.value, total.value!);
      }
      lastRpcTimestampUpdate = now;
    }
  }

  @override
  void initState() {
    super.initState();
    // Kept for the next episode, whichever control changed it.
    fit.addListener(
      () => ref.read(playerVideoFitStateProvider.notifier).set(fit.value),
    );
    // Only the viewer's pick changes it; the series' next episodes start with
    // it.
    video.addListener(() {
      if (!isLocal) seriesPicks.quality = video.value?.videoTrack?.title;
    });
    record.watched.start();
    videoController = setup.createController(player);
    try {
      final defaultSkipIntroLength = ref.read(
        defaultSkipIntroLengthStateProvider,
      );
      unawaited(
        setMpvInt(
          player.platform as NativePlayer,
          introLengthProperty,
          seriesPicks.introLength ?? defaultSkipIntroLength,
        ),
      );
    } catch (_) {}
    if (!widget.kept) {
      _setSystemUI();
      // A phone is not turned before it is known what for.
      if (isDesktop || sound != null) _startScreen(soundOnly);
    }
    if (sound == null) {
      _waits = Timer(const Duration(seconds: 3), () => setState(() {}));
    }
    _currentPositionSub = player.stream.position.listen(onPlayerPosition);
    _playerErrorSub = player.stream.error.listen(reportPlaybackError);
    startBackground();
    startSleep();
    startSkips();
    startStallWatch();
    (player as PlaysOnPlayer).playOn = playOnFromEnd;
    _tracksSub = player.stream.tracks.listen((tracks) {
      if (isSoundOnly(tracks) case final said?) _tracksSaid(said);
      unawaited(fileChapters.read());
      syncActiveAudioTrackFromMpv();
      syncActiveSubtitleTrackFromMpv();
    });
    _trackSub = player.stream.track.listen((_) {
      syncActiveAudioTrackFromMpv();
      syncActiveSubtitleTrackFromMpv();
    });
    _completed = player.stream.completed.listen(onCompleted);
    initCast();
    startKept();
    _currentTotalDurationSub = player.stream.duration.listen((duration) {
      total.value = duration;
      unawaited(fileChapters.read());
      discord?.updateChapterTimestamp(position.value, duration);
    });
    loadAndroidFont().then((_) {
      if (!mounted) return;
      openMedia(video.value!, from: position.value);
      if (widget.isTorrent) {
        Future.delayed(const Duration(seconds: 10)).then((_) {
          if (mounted) {
            openMedia(
              video.value!,
              from: startsAfresh
                  ? position.value
                  : streamController.getCurrentPosition(),
            );
          }
        });
      }
      setPlaybackSpeed(
        seriesPicks.speed ?? ref.read(defaultPlayBackSpeedStateProvider),
      );
      unawaited(lookUpSkips());
    });
    initCustomButton();
    discord?.showChapterDetails(ref, episode);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) downloadAhead(ref, episode);
    });
    position.addListener(_updateRpcTimestamp);
    subDelayController.addListener(onSubDelayChanged);
    subSpeedController.addListener(onSubSpeedChanged);
    audioDelayController.addListener(onAudioDelayChanged);
    if (setup.useLibass) {
      _subSettingsSub = ref.listenManual(subtitleSettingsStateProvider, (
        previous,
        next,
      ) {
        unawaited(applySubtitleSettingsToMpv(next));
      });
    }
    WidgetsBinding.instance.addObserver(this);
  }

  void _startScreen(bool sound) => startScreen(
    continuing: widget.continuing,
    onFullscreen: widget.desktopFullScreenPlayer,
    sound: sound,
  );

  void _setSystemUI() => setPlayerSystemUI(sound: soundOnly && !isTv);

  /// mpv's word on whether the file is sound only, which wins.
  void _tracksSaid(bool only) {
    seriesPicks.sound = only;
    SeriesPicks.keepSound(episode.manga.value?.sourceId, only);
    final before = sound;
    if (only == before || !mounted) return;
    final changed = only != (before ?? false);
    setState(() {
      sound = only;
      // The Video widget keeps the screen on, or not, for its whole life.
      if (changed) videoKey = GlobalKey<VideoState>();
    });
    if (player.state.playing) rememberHeard();
    if (changed) soundOnlyKnown();
    if (kept) {
      // A video needs a page.
      if (!only) widget.session.end();
      return;
    }
    if (changed) _setSystemUI();
    if (before == null && !isDesktop) {
      _startScreen(only);
    } else if (changed) {
      turnScreenFor(sound: only);
    }
    if (changed) unawaited(lookUpSkips());
  }

  @override
  void didUpdateWidget(AnimeStreamPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Else those of a Retry since would go.
    if (!identical(widget.videos, oldWidget.videos)) {
      episode = widget.episode;
      videos = widget.videos;
      isLocal = widget.isLocal;
    }
    if (kept) return;
    _setSystemUI();
    if (oldWidget.kept) {
      _cameBack = true;
      _startScreen(soundOnly);
      discord?.showChapterDetails(ref, episode);
    }
  }

  /// A TV has no such setting: leaving the app there leaves the video. Sound
  /// plays on without a window.
  bool get _pipOnLeave =>
      !isTv && !soundOnly && !cast.active && ref.read(pipOnLeaveStateProvider);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    handleAppLifecycle(state);
    if (state == AppLifecycleState.resumed) cast.resumed();
  }

  void _onPipEvent(PipEvent event) => pip.onEvent(
    event,
    onClosed: () {
      // Closed from outside the app: the viewer stopped watching.
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        record.watched.stop();
        saveProgress(history: true);
      }
    },
  );

  @override
  void dispose() {
    _waits?.cancel();
    playbackFailure.dispose();
    _tvVideoFocus.dispose();
    _tvPanelFocus.dispose();
    record.watched.stop();
    position.removeListener(_updateRpcTimestamp);
    subDelayController.removeListener(onSubDelayChanged);
    audioDelayController.removeListener(onAudioDelayChanged);
    subSpeedController.removeListener(onSubSpeedChanged);
    _subSettingsSub?.close();
    WidgetsBinding.instance.removeObserver(this);
    videosAhead.close();
    saveProgress(history: true);
    fileChapters.close();
    disposeCast();
    if (isDesktop && setup.rememberVolume) {
      final volume = player.state.volume;
      settingsRepository.update((s) => s.playerVolume = volume);
    }
    final playerCleanup = disposePlaybackSession(
      listenerCancellations: [
        _completed.cancel(),
        _currentPositionSub.cancel(),
        _playerErrorSub.cancel(),
        _currentTotalDurationSub.cancel(),
        if (_tracksSub != null) _tracksSub!.cancel(),
        if (_trackSub != null) _trackSub!.cancel(),
      ],
      beforeDisposePlayer: isWindows
          ? () => Future<void>.delayed(const Duration(milliseconds: 250))
          : null,
      disposePlayer: player.dispose,
    );
    // Once the player has let go of the file, which may be one to delete.
    unawaited(
      playerCleanup
          .catchError((_) {})
          .whenComplete(PendingDownloadDeletions.flush),
    );
    stopKept();
    disposeSkips();
    stopStallWatch();
    disposeEpisodes();
    disposeSession();
    if (!isDesktop && !widget.kept) stopOrientation();
    stopBackground(
      toNextVideo:
          !widget.kept && ReaderChapterNavigation.isNavigatingToChapter,
    );
    stopSleep();
    if (!widget.kept) idleOnDiscord();
    streamController.keepAliveLink?.close();
    super.dispose();
  }

  Widget _skipOffer() => SkipOfferPill(
    offer: skipOffer,
    undo: skipUndo,
    onSkip: skipPart,
    onUndo: undoSkip,
  );

  /// The buttons over the video: the TV's, a desktop's or a phone's.
  Widget _controls(int skipIntroLength) {
    if (sound == null && (_waits?.isActive ?? false)) {
      return PlayerWaiting(onBack: goBackToDetail);
    }
    if (isTv && ref.read(tvPlayerStyleProvider)) {
      return _tvSettingsOpen ? const SizedBox.shrink() : tvControls();
    }
    if (isDesktop || isTv) {
      return DesktopControllerWidget(
        shown: controlsShown,
        videoController: videoController,
        topButtonBarWidget: topButtonBar(context),
        videoStatekey: videoKey,
        bottomButtonBarWidget: desktopBottomButtonBar(context),
        streamController: streamController,
        // A desktop's skip button is in the bar.
        seekToWidget: isTv
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s12,
                ),
                child: Row(children: [seekToWidget()]),
              )
            : const SizedBox.shrink(),
        held: controlsHeld,
        soundPage: soundOnly && !isTv ? soundPage : null,
        tempDuration: (value) {
          tempPosition.value = value;
        },
        skipIntroLength: () => seriesPicks.introLength ?? skipIntroLength,
        desktopFullScreenPlayer: widget.desktopFullScreenPlayer,
        chapterMarks: chapterMarks,
        revealControls: revealControls,
        skipRanges: skipRanges,
        scrubPreview: scrubPreview,
        openEpisode: goToEpisode,
        chapters: fileChapters,
        fetching: fetchingFile,
      );
    }
    return MobileControllerWidget(
      shown: controlsShown,
      videoController: videoController,
      topButtonBarWidget: topButtonBar(context),
      videoStatekey: videoKey,
      bottomButtonBarWidget: mobileBottomButtonBar(context),
      streamController: streamController,
      revealControls: revealControls,
      chapterMarks: chapterMarks,
      isLocked: playerLocked,
      fit: fit,
      skipRanges: skipRanges,
      scrubPreview: scrubPreview,
      openEpisode: goToEpisode,
      chapters: fileChapters,
      fetching: fetchingFile,
      soundPage: soundOnly && !isTv ? soundPage : null,
      held: controlsHeld,
      cameBack: _cameBack,
    );
  }

  Widget _videoPlayer(BuildContext context) {
    final shownFit = fit.value;
    applyFit(shownFit);
    final skipIntroLength = ref.read(defaultSkipIntroLengthStateProvider);
    final docked = isTv && _tvSettingsOpen;
    final Widget stack = Stack(
      children: [
        if (videoTextureVisible)
          Video(
            pip: PipConfig(
              autoEnter: _pipOnLeave,
              skip: Duration(
                seconds: ref.watch(defaultDoubleTapToSkipLengthStateProvider),
              ),
            ),
            onPipEvent: _onPipEvent,
            pauseUponEnteringBackgroundMode: false,
            wakelock: !soundOnly,
            subtitleViewConfiguration: SubtitleViewConfiguration(
              visible: false,
              style: subtitleTextStyle(ref),
            ),
            // Contained when docked, or the narrower slot would crop it.
            fit: docked ? BoxFit.contain : shownFit,
            key: videoKey,
            controls: (state) => VideoLayers(
              controls: _controls(skipIntroLength),
              docked: docked,
              soundOnly: soundOnly,
              softwareOutput: setup.softwareVideoOutput,
              player: player,
              episode: episode,
              fit: fit,
              picks: seriesPicks,
              inPip: pip.shown,
              controlsShown: controlsShown,
            ),
            controller: videoController,
            // Docked, the row's slot rather than the whole screen.
            width: docked ? null : context.width(1),
            height: docked ? null : context.height(1),
          )
        else
          const SizedBox.expand(),
        Positioned.fill(
          // Out of the way of the picture over the thumb.
          child: ValueListenableBuilder(
            valueListenable: scrubPreview.picture,
            builder: (_, picture, offers) => Visibility(
              visible: picture == null,
              maintainState: true,
              maintainAnimation: true,
              child: offers!,
            ),
            child: PlayerOffers(
              besidePadlock: !isDesktop && !isTv,
              atTop: soundOnly && !isTv,
              skip: _skipOffer(),
              upNext: !hasNextEpisode
                  ? null
                  : UpNextOffer(
                      sound: soundOnly,
                      stay: stayOnEpisode,
                      endsIn: endsIn,
                      goesOn: () => goesOn,
                      onPlayNow: playOn,
                      onStay: () {
                        stayOnEpisode.value = true;
                        keepEnding();
                      },
                    ),
            ),
          ),
        ),
        PlaybackFailureNotice(failure: playbackFailure, offline: offline),
        Positioned.fill(
          child: ListenableBuilder(
            listenable: Listenable.merge([seriesOver, playerLocked]),
            builder: (context, _) => !seriesOver.value || playerLocked.value
                ? const SizedBox.shrink()
                : SeriesEndCard(
                    manga: episode.manga.value!,
                    onOpen: (next) => pushToNewEpisode(context, next),
                    onClose: () => seriesOver.value = false,
                  ),
          ),
        ),
        PlaybackStallNotice(
          stall: stall,
          offline: offline,
          failure: playbackFailure,
        ),
        Positioned.fill(child: castLayer()),
        // Its gestures are a video's, and it would cover the small window.
        if (_showGestureHint && sound == false)
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: pip.shown,
              builder: (_, inPip, hint) =>
                  inPip ? const SizedBox.shrink() : hint!,
              child: GestureHintOverlay(
                onDismiss: () {
                  markGestureHintSeen();
                  setState(() => _showGestureHint = false);
                },
              ),
            ),
          ),
      ],
    );
    if (!docked) return stack;
    // Docked left, the video is one focus stop beside the panel.
    return ColoredBox(
      color: Colors.black,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(ShioriSpace.s16),
              child: TvVideoFocusFrame(
                accent: context.shiori.color.accentInk,
                player: player,
                focusNode: _tvVideoFocus,
                onSelect: () => player.playOrPause(),
                onExitRight: () => _tvPanelFocus.requestFocus(),
                child: stack,
              ),
            ),
          ),
          TvPlayerSettingsPanel(
            player: player,
            speedListenable: playbackSpeed,
            onSetSpeed: settingsSetPlaybackSpeed,
            selectedShaderListenable: selectedShader,
            qualityOptions: tvQualityOptions,
            subtitleOptions: tvSubtitleOptions,
            audioOptions: tvAudioOptions,
            headerFocusNode: _tvPanelFocus,
            onExitLeft: () => _tvVideoFocus.requestFocus(),
            onClose: () => setState(() => _tvSettingsOpen = false),
            mpvConfig: setup.useMpvConfig,
            sound: soundOnly,
            chapterMarks: chapterMarks,
            currentChapterMark: currentChapterMark,
            onSeek: (to) => unawaited(player.seek(to)),
            sleepStops: sleepStops,
            onSleep: setSleep,
            files: soundOnly
                ? (row, onDone) => BookChapters(
                    episode: settingsEpisode,
                    chapters: fileChapters,
                    player: player,
                    onOpen: goToEpisode,
                    onDone: onDone,
                    row: row,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kept) return const SizedBox.shrink();
    final body = _videoPlayer(context);
    // media_kit binds keys for a desktop only; a phone's or TV's keyboard and
    // remote need them too.
    final content = Scaffold(
      body: isDesktop ? body : wrapWithPlayerShortcuts(body),
    );

    if (isDesktop) return content;

    return ValueListenableBuilder<bool>(
      valueListenable: playerLocked,
      builder: (context, isLocked, _) {
        return PopScope(
          canPop: !isLocked,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              revealControls.value++;
            }
          },
          child: content,
        );
      },
    );
  }
}
