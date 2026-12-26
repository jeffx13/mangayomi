import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/widgets/seek_indicator_text.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/widgets/loading_note.dart';
import 'package:mangayomi/modules/player/utils/slow_buffering.dart';
import 'package:mangayomi/modules/player/utils/player_focus.dart';
import 'package:mangayomi/modules/player/utils/scrub_preview.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/widgets/custom_seekbar.dart';
import 'package:mangayomi/modules/player/widgets/desktop_player_keys.dart';

export 'package:mangayomi/modules/player/widgets/desktop_position_indicator.dart';
export 'package:mangayomi/modules/player/widgets/desktop_volume_button.dart';
import 'package:mangayomi/modules/player/widgets/player_gestures.dart';
import 'package:mangayomi/modules/player/widgets/player_overlay_surface.dart';
import 'package:mangayomi/modules/player/widgets/mobile_primary_button_bar.dart';
import 'package:mangayomi/modules/player/widgets/player_panel.dart';
import 'package:mangayomi/modules/player/widgets/sound_page.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_view.dart';
import 'package:mangayomi/modules/player/widgets/temporary_playback_speed_selector.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';

class DesktopControllerWidget extends ConsumerStatefulWidget {
  final Function(Duration?) tempDuration;
  final AnimeStreamController streamController;
  final VideoController videoController;
  final Widget topButtonBarWidget;
  final GlobalKey<VideoState> videoStatekey;
  final Widget bottomButtonBarWidget;
  final Widget seekToWidget;

  /// The opening and the ending, in milliseconds, marked on the timeline.
  final ValueListenable<List<(int, int)>>? skipRanges;

  /// Pictures of the places the timeline is dragged to.
  final ScrubPreview? scrubPreview;

  /// The length the skip-intro key skips, read when it is pressed.
  final int Function() skipIntroLength;
  final void Function(bool) desktopFullScreenPlayer;
  final ValueNotifier<List<(String, int)>> chapterMarks;
  // Bumped by the player on each d-pad key so the desktop controls can reveal on
  // a TV remote — they otherwise only appear on mouse hover. Null off-TV.
  final ValueNotifier<int>? revealControls;
  final void Function(Chapter episode) openEpisode;

  /// Those of a sound-only file, for the media keys.
  final ChapterSteps? chapters;

  /// Another file is on its way into this player: the spinner waits for it.
  final ValueListenable<bool>? fetching;

  /// Opens the other servers; null where there is none.
  final VoidCallback? onServers;

  /// While true the controls stay up.
  final ValueListenable<bool>? held;

  /// The page of a file of sound, in place of the controls over a video.
  final SoundPageBuilder? soundPage;
  const DesktopControllerWidget({
    super.key,
    required this.videoController,
    required this.topButtonBarWidget,
    required this.bottomButtonBarWidget,
    required this.streamController,
    required this.videoStatekey,
    required this.seekToWidget,
    this.skipRanges,
    this.scrubPreview,
    required this.tempDuration,
    required this.skipIntroLength,
    required this.desktopFullScreenPlayer,
    required this.chapterMarks,
    this.revealControls,
    required this.openEpisode,
    this.chapters,
    this.fetching,
    this.onServers,
    this.shown,
    this.held,
    this.soundPage,
  });

  /// Told whether the buttons show.
  final ValueNotifier<bool>? shown;

  @override
  ConsumerState<DesktopControllerWidget> createState() =>
      _DesktopControllerWidgetState();
}

class _DesktopControllerWidgetState
    extends ConsumerState<DesktopControllerWidget> {
  bool mount = true;
  bool visible = true;
  bool cursorVisible = true;
  Duration controlsTransitionDuration = ShioriMotion.enter;
  Timer? _timer;

  int swipeDuration = 0;
  bool showSwipeDuration = false;
  bool _toldShown = false;

  late final SlowBuffering _waiting;
  bool get buffering => _waiting.value;
  final controlsHoverDuration = const Duration(seconds: 3);
  final FocusNode _playerFocusNode = FocusNode(
    debugLabel: 'desktopPlayerShortcuts',
  );

  final _turns = SkipTurns();
  late final _speed = HeldSpeed(
    widget.videoController.player,
    slides: () => false,
  )..addListener(_rebuild);
  late final _volume = DesktopVolume(widget.videoController.player);
  late final _keys = DesktopPlayerKeys(
    widget.videoController.player,
    volume: _volume,
    skipIntroLength: () => widget.skipIntroLength(),
    previousEpisode: _previousEpisode,
    nextEpisode: _nextEpisode,
    chapters: () => widget.chapters,
    fullScreen: _fullScreen,
  );

  void _nextEpisode() {
    if (widget.streamController.hasNextEpisode) {
      widget.openEpisode(widget.streamController.getNextEpisode());
    }
  }

  void _previousEpisode() {
    if (widget.streamController.hasPreviousEpisode) {
      widget.openEpisode(widget.streamController.getPrevEpisode());
    }
  }

  Future<void> _fullScreen({bool? value}) async {
    final on = await setFullScreen(value: value);
    if (!mounted) return;
    ref.read(fullscreenProvider.notifier).state = on;
    widget.desktopFullScreenPlayer(on);
  }

  Timer? _click;

  /// Plays or pauses, and changes a video to full screen with a second click.
  /// Counted here: [GestureDetector.onDoubleTap] would take two quick clicks on
  /// a button over the picture, and hold back every single one.
  void _clicked() {
    final player = widget.videoController.player;
    if (widget.soundPage != null) {
      unawaited(player.playOrPause());
    } else if (_click?.isActive ?? false) {
      _click!.cancel();
      _fullScreen();
    } else {
      _click = Timer(kDoubleTapTimeout, player.playOrPause);
    }
  }

  // The bar must not hide from under a cursor resting on the seek bar.
  bool _hoveringSeekbar = false;

  /// Hides the controls, and the [cursor], after a while; not under a screen
  /// reader, which needs longer than that to reach them.
  void _hideLater({bool cursor = true}) {
    _timer?.cancel();
    _timer = Timer(controlsHoverDuration, () {
      if (mounted && (widget.held?.value ?? false)) {
        return _hideLater(cursor: cursor);
      }
      // The page of a file of sound stays.
      if (widget.soundPage != null) return;
      if (!mounted || MediaQuery.accessibleNavigationOf(context)) return;
      setState(() {
        visible = false;
        if (cursor) cursorVisible = false;
      });
    });
  }

  void _onSeekbarHoverChanged(bool hovering) {
    if (_hoveringSeekbar == hovering) return;
    setState(() => _hoveringSeekbar = hovering);
    _timer?.cancel();
    if (!hovering) {
      _hideLater();
    }
  }

  @override
  void initState() {
    super.initState();
    // A remote can't hover, so its d-pad keys reveal the controls.
    widget.revealControls?.addListener(_onRevealRequest);
    widget.held?.addListener(_onRevealRequest);
    _waiting = SlowBuffering(
      widget.videoController.player,
      also: widget.fetching,
    )..addListener(_rebuild);
    _hideLater(cursor: false);
  }

  void _rebuild() => setState(() {});

  void _onRevealRequest() {
    if (mounted) onEnter();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  @override
  void dispose() {
    widget.revealControls?.removeListener(_onRevealRequest);
    widget.held?.removeListener(_onRevealRequest);
    _waiting.dispose();
    _timer?.cancel();
    _click?.cancel();
    _playerFocusNode.dispose();
    _volume.dispose();
    _turns.dispose();
    _speed
      ..removeListener(_rebuild)
      ..end()
      ..dispose();
    _keys.dispose();
    super.dispose();
  }

  void _unmountHiddenControls() {
    if (visible) return;

    // Focus leaves a control about to go, or it falls to the root scope and the
    // shortcuts stop working.
    restorePlayerFocusBeforeUnmount(_playerFocusNode);
    setState(() => mount = false);
  }

  void onHover() {
    if (!mount || !visible || !cursorVisible) {
      setState(() {
        mount = true;
        visible = true;
        cursorVisible = true;
      });
    }

    _timer?.cancel();
    // The bar's hover also fires over the seek bar, which owns the timer then.
    if (_hoveringSeekbar) return;
    _hideLater();
  }

  void onEnter() {
    if (!mount || !visible || !cursorVisible) {
      setState(() {
        mount = true;
        visible = true;
        cursorVisible = true;
      });
    }

    _timer?.cancel();
    if (_hoveringSeekbar) return;
    _hideLater();
  }

  void onExit() {
    if (widget.soundPage != null || (widget.held?.value ?? false)) return;
    if (visible || !cursorVisible) {
      setState(() {
        visible = false;
        cursorVisible = true;
      });
    }

    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    if (visible != _toldShown) {
      _toldShown = visible;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.shown?.value = _toldShown;
      });
    }
    return CallbackShortcuts(
      bindings: _keys.bindings(
        context,
        keys: ref.watch(keyBindingsStateProvider),
        shaders: ref.watch(useMpvConfigStateProvider),
        stepLine: ref.watch(learningProvider.select((o) => o.lineButtons))
            ? (by) => unawaited(
                PlayerLines.of(widget.videoController.player)?.stepLine(by),
              )
            : null,
      ),
      child: Stack(
        children: [
          // The page of a file of sound shows them on its cover.
          if (widget.soundPage == null)
            Consumer(
              builder: (context, ref, _) => ref.read(useLibassStateProvider)
                  ? const SizedBox.shrink()
                  : Positioned(
                      child: CustomSubtitleView(
                        controller: widget.videoController,
                        configuration: SubtitleViewConfiguration(
                          style: subtitleTextStyle(ref),
                        ),
                      ),
                    ),
            ),
          Focus(
            autofocus: true,
            focusNode: _playerFocusNode,
            child: Listener(
              onPointerSignal: (e) {
                if (e is PointerScrollEvent) {
                  if (e.delta.dy > 0) {
                    _volume.change(-5.0);
                  } else if (e.delta.dy < 0) {
                    _volume.change(5.0);
                  }
                }
              },
              child: GestureDetector(
                onTap: _clicked,
                onLongPressStart: (d) {
                  final lines = PlayerLines.of(widget.videoController.player);
                  if (!(lines?.holdPicture?.call(d.globalPosition) ?? false)) {
                    _speed.start(0);
                  }
                },
                onLongPressEnd: (_) => _speed.end(),
                onLongPressCancel: _speed.end,
                child: MouseRegion(
                  onHover: (_) => onHover(),
                  onEnter: (_) => onEnter(),
                  onExit: (_) => onExit(),
                  cursor: cursorVisible
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.none,
                  child: Stack(
                    children: [
                      AnimatedOpacity(
                        curve: Curves.easeInOut,
                        opacity: visible ? 1.0 : 0.0,
                        duration: controlsTransitionDuration,
                        onEnd: () {
                          _unmountHiddenControls();
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            const Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: 140,
                              child: PlayerTopScrim(),
                            ),
                            if (widget.soundPage case final page?)
                              page(
                                widget.topButtonBarWidget,
                                MobilePrimaryButtons(
                                  videoStatekey: widget.videoStatekey,
                                  streamController: widget.streamController,
                                  controller: widget.videoController,
                                  openEpisode: widget.openEpisode,
                                  skip: ref.watch(
                                    defaultDoubleTapToSkipLengthStateProvider,
                                  ),
                                  turns: _turns,
                                  buffering: buffering,
                                  chapters: widget.chapters,
                                ),
                                widget.bottomButtonBarWidget,
                                captions: soundCaptions(
                                  context,
                                  widget.videoController,
                                ),
                              )
                            else if (mount)
                              Padding(
                                padding: (isFullscreen(context)
                                    ? MediaQuery.of(context).padding
                                    : EdgeInsets.zero),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    widget.topButtonBarWidget,
                                    Expanded(
                                      child: AnimatedOpacity(
                                        curve: Curves.easeInOut,
                                        opacity: buffering
                                            ? 0.0
                                            : !showSwipeDuration
                                            ? 0.0
                                            : 1.0,
                                        duration: controlsTransitionDuration,
                                        child: Center(
                                          child: seekIndicatorTextWidget(
                                            Duration(seconds: swipeDuration),
                                            widget
                                                .videoController
                                                .player
                                                .state
                                                .position,
                                          ),
                                        ),
                                      ),
                                    ),
                                    widget.seekToWidget,
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        ShioriSpace.s12,
                                        0,
                                        ShioriSpace.s12,
                                        ShioriSpace.s12,
                                      ),
                                      child: PlayerPanel(
                                        padding: const EdgeInsets.fromLTRB(
                                          ShioriSpace.s8,
                                          ShioriSpace.s8,
                                          ShioriSpace.s8,
                                          ShioriSpace.s4,
                                        ),
                                        maxWidth: double.infinity,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CustomSeekBar(
                                              onSeekStart: (value) {
                                                setState(() {
                                                  swipeDuration =
                                                      value.inSeconds;
                                                  showSwipeDuration = true;
                                                  widget.tempDuration(
                                                    widget
                                                            .videoController
                                                            .player
                                                            .state
                                                            .position +
                                                        value,
                                                  );
                                                });
                                                _timer?.cancel();
                                              },
                                              onSeekEnd: (value) {
                                                _hideLater(cursor: false);
                                                setState(() {
                                                  showSwipeDuration = false;
                                                });
                                                widget.tempDuration(null);
                                              },
                                              player:
                                                  widget.videoController.player,
                                              chapterMarks: widget.chapterMarks,
                                              onHoverChanged:
                                                  _onSeekbarHoverChanged,
                                              skipRanges: widget.skipRanges,
                                              preview: widget.scrubPreview,
                                            ),
                                            widget.bottomButtonBarWidget,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      PlayerBufferingLayer(
                        shown: buffering,
                        fade: controlsTransitionDuration,
                        padding: isFullscreen(context)
                            ? MediaQuery.of(context).padding
                            : EdgeInsets.zero,
                      ),
                      if (widget.soundPage == null)
                        Positioned.fill(
                          child: LoadingNote(
                            shown: buffering,
                            player: widget.videoController.player,
                            fetching: widget.fetching,
                            onServers: widget.onServers,
                          ),
                        ),
                      _volume.indicator(controlsTransitionDuration),
                      // The bar of a file of sound says it itself.
                      if (_speed.value case final speed?
                          when widget.soundPage == null)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: TemporaryPlaybackSpeedSelector(speed: speed),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
