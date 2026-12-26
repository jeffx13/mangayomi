// ignore_for_file: depend_on_referenced_packages
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/widgets/loading_note.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/player/utils/scrub_preview.dart';
import 'package:mangayomi/modules/player/utils/seek_clamp.dart';
import 'package:mangayomi/modules/player/utils/slow_buffering.dart';
import 'package:mangayomi/modules/player/widgets/custom_seekbar.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/widgets/mobile_primary_button_bar.dart';
import 'package:mangayomi/modules/player/widgets/mobile_seek_indicator.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/player/widgets/player_gestures.dart';
import 'package:mangayomi/modules/player/widgets/player_levels.dart';
import 'package:mangayomi/modules/player/widgets/player_lock.dart';
import 'package:mangayomi/modules/player/widgets/player_overlay_surface.dart';
import 'package:mangayomi/modules/player/widgets/player_panel.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/widgets/raised_subtitles.dart';
import 'package:mangayomi/modules/player/widgets/seek_indicator_text.dart';
import 'package:mangayomi/modules/player/widgets/sound_page.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_view.dart';
import 'package:mangayomi/modules/player/widgets/temporary_playback_speed_selector.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:shiori/shiori.dart';

class MobileControllerWidget extends ConsumerStatefulWidget {
  final AnimeStreamController streamController;
  final VideoController videoController;
  final Widget topButtonBarWidget;
  final GlobalKey<VideoState> videoStatekey;
  final Widget bottomButtonBarWidget;
  final ValueNotifier<List<(String, int)>> chapterMarks;

  /// The opening and the ending AniSkip knows, marked on the timeline.
  final ValueListenable<List<(int, int)>>? skipRanges;

  /// Pictures of the places the timeline or a swipe is dragged to.
  final ScrubPreview? scrubPreview;

  // Bumped by the player on each d-pad key so the controls reveal on a TV remote.
  final ValueNotifier<int> revealControls;
  final ValueNotifier<bool> isLocked;

  /// How the video is fitted to the screen.
  final ValueListenable<BoxFit> fit;

  /// Opens another episode the way the player switches episodes.
  final void Function(Chapter episode) openEpisode;

  /// Those of a sound-only file, for the outer buttons.
  final ChapterSteps? chapters;

  /// Another file is on its way into this player: the spinner waits for it.
  final ValueListenable<bool>? fetching;

  /// Opens the other servers; null where there is none.
  final VoidCallback? onServers;

  /// Fills the screen with the picture, or fits it again.
  final void Function({required bool fill})? onPinch;

  /// Told whether the buttons show.
  final ValueNotifier<bool>? shown;

  /// The page of a file of sound, in place of the controls over a video.
  final SoundPageBuilder? soundPage;

  /// While true the controls stay up.
  final ValueListenable<bool>? held;

  /// What a panel of the picture's settings takes of the player.
  final ValueListenable<PanelRoom>? panel;

  /// Set while the failure card is over the video.
  final ValueListenable<Object?>? failure;

  /// Whether the page was closed meanwhile, while the sound went on.
  final bool cameBack;
  const MobileControllerWidget({
    super.key,
    required this.videoController,
    required this.topButtonBarWidget,
    required this.bottomButtonBarWidget,
    required this.streamController,
    required this.videoStatekey,
    required this.chapterMarks,
    required this.revealControls,
    required this.openEpisode,
    required this.isLocked,
    required this.fit,
    this.shown,
    this.skipRanges,
    this.scrubPreview,
    this.chapters,
    this.fetching,
    this.onServers,
    this.onPinch,
    this.soundPage,
    this.held,
    this.panel,
    this.failure,
    this.cameBack = false,
  });

  @override
  ConsumerState<MobileControllerWidget> createState() =>
      _MobileControllerWidgetState();
}

class _MobileControllerWidgetState extends ConsumerState<MobileControllerWidget>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  bool mount = true;
  bool visible = true;
  // Focused on reveal, so the d-pad lands on a real button.
  final FocusScopeNode _controlsScope = FocusScopeNode(
    debugLabel: 'playerControls',
  );
  // Focused first, before the top bar's back button.
  final FocusNode _playPauseFocus = FocusNode(debugLabel: 'playerPlayPause');
  Duration controlsTransitionDuration = ShioriMotion.enter;
  Timer? _timer;
  late final PlayerLevels _levels = PlayerLevels(
    rememberVolume: ref.read(rememberPlayerVolumeStateProvider),
    rememberBrightness: ref.read(rememberPlayerBrightnessStateProvider),
  );
  late final _swipe = SwipeSeek(widget.videoController.player)
    ..addListener(_rebuild);
  late final _speed = HeldSpeed(
    widget.videoController.player,
    slides: () => widget.soundPage == null,
  )..addListener(_rebuild);
  final _doubleTap = DoubleTapSeek();
  final _turns = SkipTurns();

  late final SlowBuffering _waiting;
  bool get buffering => _waiting.value;
  final controlsHoverDuration = const Duration(seconds: 3);

  final List<StreamSubscription> subscriptions = [];

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  void _rebuild() => setState(() {});

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.revealControls.addListener(_onRevealRequest);
    widget.isLocked.addListener(_onLockChanged);
    widget.held?.addListener(_onHeld);
    widget.panel?.addListener(_rebuild);
    widget.failure?.addListener(_onFailure);
    _levels.start(again: widget.cameBack);
    _waiting = SlowBuffering(
      widget.videoController.player,
      also: widget.fetching,
    )..addListener(_rebuild);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (subscriptions.isEmpty) {
      subscriptions.addAll([
        widget.videoController.player.stream.playing.listen((playing) {
          if (playing && visible) _restartHideTimer();
        }),
      ]);
      _restartHideTimer();
    }
  }

  void _onRevealRequest() {
    if (!mounted) return;
    if (!visible || _locked) {
      setState(() {
        mount = true;
        visible = true;
        _unlockShown = _locked;
      });
    }
    _restartHideTimer();
    // A FocusScope focuses its first control, which directional
    // traversal from the player never reached.
    if (!_controlsScope.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_playPauseFocus.canRequestFocus) {
          _playPauseFocus.requestFocus();
        } else {
          _controlsScope.requestFocus();
        }
      });
    }
  }

  /// The panel over the bar needs that to stand on.
  void _onHeld() => setState(() {
    if (widget.held!.value) mount = visible = true;
    _restartHideTimer();
  });

  bool get _locked => widget.isLocked.value;

  /// The card covers the middle only: the buttons there go, and the bar with
  /// its way back stays.
  bool get _failed => widget.failure?.value != null;

  /// A panel of the picture's settings is up, which nothing stands with.
  bool get _underPanel =>
      (widget.panel?.value ?? PanelRoom.zero) != PanelRoom.zero;

  void _onFailure() => setState(() {
    if (_failed && !_locked) mount = visible = true;
    _restartHideTimer();
  });

  late final _lockMotion = PlayerLockMotion(this, locked: _locked)
    ..addStatusListener(_onLockTurned);

  /// Whether the locked page of sound, which stays, has its padlock up.
  bool _unlockShown = false;

  void _onLockChanged() {
    if (!mounted) return;
    _timer?.cancel();
    setState(() {
      mount = visible = true;
      _unlockShown = _locked && MediaQuery.accessibleNavigationOf(context);
    });
    _lockMotion.turn(context, locked: _locked);
    if (!_locked) _restartHideTimer();
  }

  /// Locked, all is gone until a tap brings the padlock up; a screen reader
  /// has to find it there.
  void _onLockTurned(AnimationStatus status) => setState(() {
    if (!status.isCompleted ||
        widget.soundPage != null ||
        MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    mount = visible = false;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  });

  void _turnLock() => widget.isLocked.value = !_locked;

  @override
  void dispose() {
    _speed.removeListener(_rebuild);
    _speed.end();
    widget.revealControls.removeListener(_onRevealRequest);
    widget.isLocked.removeListener(_onLockChanged);
    widget.held?.removeListener(_onHeld);
    widget.panel?.removeListener(_rebuild);
    widget.failure?.removeListener(_onFailure);
    _lockMotion.dispose();
    _controlsScope.dispose();
    _playPauseFocus.dispose();
    for (final subscription in subscriptions) {
      subscription.cancel();
    }
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _levels.dispose();
    _speed.dispose();
    _waiting.dispose();
    _swipe.dispose();
    _doubleTap.dispose();
    _turns.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _levels.lifecycleChanged(state);

  void onTap() {
    // The page of a file of sound stays, but for the padlock of a locked one.
    if (widget.soundPage != null) {
      if (!_locked) return;
      setState(() => _unlockShown = !_unlockShown);
      _restartHideTimer();
    } else if (!visible) {
      setState(() {
        mount = true;
        visible = true;
      });
      _restartHideTimer();
    } else if (!_failed || _locked) {
      setState(() {
        visible = false;
      });
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      _timer?.cancel();
    }
  }

  /// Not over a paused video unless locked, as play would go with them, nor
  /// under a screen reader, which needs longer to reach them.
  void _restartHideTimer() {
    _timer?.cancel();
    _timer = Timer(controlsHoverDuration, () {
      if (mounted && (widget.held?.value ?? false)) return _restartHideTimer();
      if (!mounted || MediaQuery.accessibleNavigationOf(context)) return;
      if (widget.soundPage != null) {
        setState(() => _unlockShown = false);
        return;
      }
      if (!_locked &&
          (_failed || !widget.videoController.player.state.playing)) {
        return;
      }
      setState(() {
        visible = false;
      });
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    });
  }

  int get _skip => ref.read(defaultDoubleTapToSkipLengthStateProvider);

  void _seek({required bool forward}) => unawaited(
    widget.videoController.player.seekClamped(
      Duration(seconds: forward ? _skip : -_skip),
    ),
  );

  /// The button for it turns where it shows; else the side tapped says it.
  void _onDoubleTap({required bool forward}) {
    if (_controlsShown) {
      _turns.turn(forward: forward);
      _seek(forward: forward);
      _restartHideTimer();
      return;
    }
    _timer?.cancel();
    setState(() => mount = visible = widget.soundPage != null);
    _doubleTap.start(forward: forward);
    _seek(forward: forward);
    if (widget.soundPage == null) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    }
  }

  bool get _controlsShown => visible && !_locked;

  /// What the player was last told of that.
  bool _shownTold = false;

  Widget _primaryButtons(BuildContext context) => AnimatedOpacity(
    curve: Curves.easeInOut,
    opacity: _swipe.shown ? 0.0 : 1.0,
    duration: controlsTransitionDuration,
    // A brighter focus on the dark, for a TV.
    child: Theme(
      data: Theme.of(context)
          .copyWith(focusColor: Colors.white.withValues(alpha: 0.45)),
      child: MobilePrimaryButtons(
        videoStatekey: widget.videoStatekey,
        streamController: widget.streamController,
        controller: widget.videoController,
        openEpisode: widget.openEpisode,
        skip: ref.watch(defaultDoubleTapToSkipLengthStateProvider),
        turns: _turns,
        buffering: buffering,
        playPauseFocus: _playPauseFocus,
        chapters: widget.chapters,
      ),
    ),
  );

  /// How much of the screen the picture takes, wide until its shape is known.
  double _pictureHeight(BuildContext context, BoxFit fit) {
    final PlayerState(:width, :height) = widget.videoController.player.state;
    return shownSize(
      fit,
      Size((width ?? 1920).toDouble(), (height ?? 1080).toDouble()),
      MediaQuery.sizeOf(context),
    ).height;
  }

  Widget _timeline({bool draggable = false}) => CustomSeekBar(
    delta: _swipe.to,
    onSeekStart: !draggable
        ? null
        : (by) {
            _swipe.timeline(by);
            _timer?.cancel();
          },
    onSeekEnd: !draggable
        ? null
        : (_) {
            _restartHideTimer();
            _swipe.clear();
          },
    player: widget.videoController.player,
    chapterMarks: widget.chapterMarks,
    skipRanges: widget.skipRanges,
    preview: widget.scrubPreview,
  );

  static const _panelMargin = EdgeInsets.fromLTRB(
    ShioriSpace.s8,
    0,
    ShioriSpace.s8,
    ShioriSpace.s8,
  );

  Widget _overPicture(BuildContext context, {required bool compactPortrait}) =>
      Listener(
        onPointerDown: (_) => _restartHideTimer(),
        child: ValueListenableBuilder(
          valueListenable: widget.fit,
          builder: (context, fit, _) => MobilePlayerControlsOverlayLayout(
            compactPortrait: compactPortrait,
            safeInsets: mobilePlayerControlInsets(context),
            // A tap on them would only close the panel.
            topControls: Visibility(
              visible: !_underPanel,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: widget.topButtonBarWidget,
            ),
            primaryControls: Visibility(
              visible: !_failed && !_underPanel,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: _primaryButtons(context),
            ),
            bottomControls: MessagesAbove(
              shown: _controlsShown && !_underPanel,
              gap: mobilePlayerControlInsets(context).bottom,
              child: Visibility(
                visible: !_underPanel,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: Padding(
                  padding: _panelMargin,
                  child: PlayerPanel(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _timeline(draggable: true),
                        widget.bottomButtonBarWidget,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            motion: _lockMotion,
            locked: _locked,
            onLock: _turnLock,
            pictureHeight: _pictureHeight(context, fit),
            covered:
                (widget.held?.value ?? false) ||
                _underPanel ||
                _failed && !_locked,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final compactPortrait = usesCompactPortraitPlayerControls(
      orientation: MediaQuery.orientationOf(context),
      width: MediaQuery.sizeOf(context).width,
    );
    final shown = _controlsShown;
    if (shown != _shownTold) {
      _shownTold = shown;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.shown?.value = _shownTold;
      });
    }
    return Stack(
      children: [
        Positioned.fill(
          child: RaisedSubtitles(
            controller: widget.videoController,
            raised: shown && !_underPanel,
            drawn: widget.soundPage == null,
            fit: widget.fit,
          ),
        ),
        FocusScope(
          node: _controlsScope,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // The picture, for a screen reader: outside what fades, so it
              // can bring the controls back. The page of sound never hides.
              if (widget.soundPage == null)
                Positioned.fill(
                  child: Semantics(
                    container: true,
                    button: true,
                    label: visible
                        ? context.l10n.hide_controls
                        : context.l10n.show_controls,
                    onTap: onTap,
                  ),
                ),
              AnimatedOpacity(
                curve: Curves.easeInOut,
                opacity: visible ? 1.0 : 0.0,
                duration: _locked
                    ? ShioriMotion.standard
                    : controlsTransitionDuration,
                onEnd: () {
                  setState(() {
                    if (!visible) {
                      mount = false;
                    }
                  });
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: PlayerGestures(
                        speed: _speed,
                        swipe: _swipe,
                        levels: _levels,
                        locked: widget.isLocked,
                        scrimFade: _lockMotion.controls,
                        scrimHeight: compactPortrait ? 200 : 140,
                        onTap: onTap,
                        onDoubleTap: _onDoubleTap,
                        onHold: (at) =>
                            PlayerLines.of(widget.videoController.player)
                                ?.holdPicture
                                ?.call(at) ??
                            false,
                        onPinch: widget.soundPage == null
                            ? widget.onPinch
                            : null,
                        onSwipeStart: () => _timer?.cancel(),
                        onSwipeEnd: () {
                          if (visible) _restartHideTimer();
                        },
                      ),
                    ),
                    if (mount)
                      if (widget.soundPage case final page?)
                        Positioned.fill(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            // On its words too, which would keep the tap.
                            onTap: _locked ? onTap : null,
                            child: page(
                              widget.topButtonBarWidget,
                              _primaryButtons(context),
                              widget.bottomButtonBarWidget,
                              captions: soundCaptions(
                                context,
                                widget.videoController,
                              ),
                              locked: _locked,
                            ),
                          ),
                        ),
                    if (mount)
                      if (widget.soundPage != null)
                        // The page has words at its sides, and room where its
                        // bar was.
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom:
                              MediaQuery.viewPaddingOf(context).bottom +
                              ShioriSpace.s16,
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: ShioriMotion.of(
                                context,
                                ShioriMotion.standard,
                              ),
                              child: _unlockShown
                                  ? PlayerLockButton(
                                      key: const ValueKey('player-lock'),
                                      motion: _lockMotion,
                                      locked: _locked,
                                      onPressed: _turnLock,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        )
                      else
                        _overPicture(context, compactPortrait: compactPortrait),
                  ],
                ),
              ),
              if (!mount && _swipe.shown)
                Padding(
                  padding: mobilePlayerControlInsets(context),
                  child: Column(
                    children: [
                      const Spacer(),
                      Padding(
                        padding: _panelMargin,
                        child: PlayerPanel(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ShioriSpace.s12,
                            vertical: ShioriSpace.s8,
                          ),
                          child: _timeline(),
                        ),
                      ),
                    ],
                  ),
                ),
              // The bar of a file of sound says it itself.
              if (_speed.value case final speed? when widget.soundPage == null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: TemporaryPlaybackSpeedSelector(speed: speed),
                  ),
                ),
              // While the controls are up, play shows it instead.
              PlayerBufferingLayer(
                shown: buffering && !_controlsShown,
                fade: controlsTransitionDuration,
                padding: isFullscreen(context)
                    ? MediaQuery.of(context).padding
                    : EdgeInsets.zero,
              ),
              if (widget.soundPage == null)
                Positioned.fill(
                  child: LoadingNote(
                    shown: buffering && !_failed && !_underPanel && !_locked,
                    player: widget.videoController.player,
                    fetching: widget.fetching,
                    onServers: widget.onServers,
                  ),
                ),
              PlayerLevelIndicator(
                shown: _levels.volumeShown,
                value: _levels.volume,
                isVolume: true,
                fade: controlsTransitionDuration,
              ),
              PlayerLevelIndicator(
                shown: _levels.brightnessShown,
                value: _levels.brightness,
                isVolume: false,
                fade: controlsTransitionDuration,
              ),
              IgnorePointer(
                child: AnimatedOpacity(
                  duration: controlsTransitionDuration,
                  opacity: _swipe.shown ? 1 : 0,
                  child: seekIndicatorTextWidget(
                    _swipe.by,
                    _swipe.from,
                    instead: _swipe.cancelling
                        ? context.l10n.player_release_to_cancel
                        : null,
                  ),
                ),
              ),
              Positioned.fill(
                child: DoubleTapSeekLayer(
                  seek: _doubleTap,
                  skipDuration: ref.watch(
                    defaultDoubleTapToSkipLengthStateProvider,
                  ),
                  compactPortrait: compactPortrait,
                  onTap: _seek,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
