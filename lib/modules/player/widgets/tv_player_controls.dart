import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/providers/auto_play_next_provider.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/modules/player/utils/track_list_builder.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_focusable.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_pills.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_seek_bar.dart';
import 'package:mangayomi/modules/widgets/skip_seconds_icon.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The TV's controls, for a d-pad: play, episodes, seek and tracks, the rest
/// behind the gear. [revealControls] shows them.
class TvPlayerControls extends StatefulWidget {
  const TvPlayerControls({
    super.key,
    required this.player,
    required this.revealControls,
    required this.title,
    required this.episodeLabel,
    required this.onBack,
    required this.onRestart,
    required this.onSettings,
    required this.skip,
    required this.onSkip,
    required this.onPrevious,
    required this.onNext,
    required this.qualityListenable,
    required this.buildQualityOptions,
    required this.speedListenable,
    required this.onSetSpeed,
    required this.onPickSubtitle,
    this.shown,
    this.sound = false,
    this.onTitle,
  });

  /// Opens the title's page, from the name at the top.
  final VoidCallback? onTitle;

  /// Whether what plays is a file of sound.
  final bool sound;

  /// Told whether the buttons show.
  final ValueNotifier<bool>? shown;

  final Player player;
  final ValueNotifier<int> revealControls;
  final String title;
  final String episodeLabel;
  final VoidCallback onBack;
  final VoidCallback onRestart;
  final VoidCallback onSettings;

  /// The seconds [onSkip] is given, back or on.
  final int skip;
  final ValueChanged<int> onSkip;

  /// Null where there is no such episode.
  final VoidCallback? onPrevious, onNext;
  // The source's videos, which are the dub or sub choice here.
  final Listenable qualityListenable;
  final List<TrackOption> Function() buildQualityOptions;
  // The player's own speed, which the held 2x goes back to.
  final ValueListenable<double> speedListenable;
  final ValueChanged<double> onSetSpeed;
  final ValueChanged<SubtitleTrack> onPickSubtitle;

  @override
  State<TvPlayerControls> createState() => _TvPlayerControlsState();
}

class _TvPlayerControlsState extends State<TvPlayerControls> {
  bool _visible = true;
  bool _toldShown = false;
  Timer? _hideTimer;
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'tvPlayer');
  final FocusNode _playFocus = FocusNode(debugLabel: 'tvPlayerPlayPause');
  // Focus parks here while hidden, or no key could wake the panel.
  final FocusNode _rootFocus = FocusNode(debugLabel: 'tvPlayerRoot');
  static const _hideAfter = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    widget.revealControls.addListener(_reveal);
    // A control consumes its key, so only a keyboard handler sees every press.
    HardwareKeyboard.instance.addHandler(_onAnyKey);
    _startHideTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onAnyKey);
    widget.revealControls.removeListener(_reveal);
    _hideTimer?.cancel();
    _scope.dispose();
    _playFocus.dispose();
    _rootFocus.dispose();
    super.dispose();
  }

  // False, so the key still reaches the focused control.
  bool _onAnyKey(KeyEvent event) {
    if (mounted && _visible && _isTopRoute) _startHideTimer();
    return false;
  }

  // Under a dialog the panel must not hide or take the focus out of it.
  bool get _isTopRoute => ModalRoute.of(context)?.isCurrent ?? true;

  void _reveal() {
    if (!mounted) return;
    final wasHidden = !_visible;
    if (wasHidden) setState(() => _visible = true);
    // Focus is taken only as they appear, not on every mouse move.
    _startHideTimer();
    if (wasHidden && !_scope.hasFocus && _isTopRoute) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        (_playFocus.canRequestFocus ? _playFocus : _scope).requestFocus();
      });
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_hideAfter, _onHideTimer);
  }

  void _onHideTimer() {
    if (!mounted) return;
    // Armed again, to hide once the dialog is gone.
    if (!_isTopRoute) {
      _startHideTimer();
      return;
    }
    // A screen reader needs longer than this to reach them.
    if (MediaQuery.accessibleNavigationOf(context)) return;
    _hideNow();
  }

  void _hideNow() {
    _hideTimer?.cancel();
    if (!mounted || !_visible) return;
    setState(() => _visible = false);
    _rootFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (_visible != _toldShown) {
      _toldShown = _visible;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.shown?.value = _toldShown;
      });
    }
    final accent = context.shiori.color.accentInk;
    // Overscan margins, about 5% a side; the scrim stays full.
    final size = MediaQuery.of(context).size;
    final safeH = size.width * 0.08;
    final safeV = size.height * 0.05;
    final l10n = context.l10n;
    Widget transport(String label, Widget icon, VoidCallback? onPressed) =>
        MergeSemantics(
          child: Semantics(
            button: true,
            enabled: onPressed != null,
            label: label,
            child: TvFocusable(
              accent: accent,
              onPressed: onPressed,
              child: icon,
            ),
          ),
        );
    // Back hides the panel first; a second one leaves.
    return PopScope(
      canPop: !_visible,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _visible) _hideNow();
      },
      child: Focus(
        focusNode: _rootFocus,
        // Hidden, a key only wakes the panel; Back still leaves.
        onKeyEvent: (node, event) {
          if (_visible) return KeyEventResult.ignored;
          if (event is KeyDownEvent || event is KeyRepeatEvent) {
            final k = event.logicalKey;
            // A blind OK also plays or pauses.
            if (event is KeyDownEvent && isTvPlayerSelectKey(k)) {
              _reveal();
              widget.player.playOrPause();
              return KeyEventResult.handled;
            }
            final wake =
                k == LogicalKeyboardKey.arrowUp ||
                k == LogicalKeyboardKey.arrowDown ||
                k == LogicalKeyboardKey.arrowLeft ||
                k == LogicalKeyboardKey.arrowRight;
            if (wake) {
              _reveal();
              return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
        child: FocusScope(
          node: _scope,
          // Hidden, nothing is built: the time streams made a Fire TV stutter.
          child: !_visible
              ? const SizedBox.expand()
              : Stack(
                  children: [
                    // Shaded at the top only: the foot's panel has its ground.
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: size.height * 0.3,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [ShioriScrim.underText, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: safeV,
                      left: safeH,
                      right: safeH,
                      child: Row(
                        children: [
                          TvFocusable(
                            accent: accent,
                            onPressed: widget.onBack,
                            child: const Icon(
                              Symbols.arrow_back_rounded,
                              fill: 1,
                            ),
                          ),
                          const SizedBox(width: ShioriSpace.s16),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TvFocusable(
                                accent: accent,
                                wide: true,
                                onPressed: widget.onTitle,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (widget.title.isNotEmpty)
                                            Text(
                                              widget.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: ShioriType
                                                    .reference
                                                    .seriesTitle
                                                    .fontSize,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          if (widget.episodeLabel.isNotEmpty)
                                            Text(
                                              widget.episodeLabel,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white.withValues(
                                                  alpha: Alphas.secondary,
                                                ),
                                                fontSize: ShioriType
                                                    .reference
                                                    .row
                                                    .fontSize,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Symbols.chevron_right_rounded),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          TvFocusable(
                            accent: accent,
                            onPressed: widget.onRestart,
                            child: const Icon(Symbols.replay_rounded),
                          ),
                          const SizedBox(width: ShioriSpace.s8),
                          Consumer(
                            builder: (context, ref, _) {
                              final next = autoPlayNextOf(sound: widget.sound);
                              final on = ref.watch(next);
                              return TvAutoplayToggle(
                                accent: accent,
                                on: on,
                                onToggle: () =>
                                    ref.read(next.notifier).toggle(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: safeH,
                      right: safeH,
                      bottom: safeV,
                      child: ShioriOverlayPanel(
                        maxWidth: double.infinity,
                        padding: const EdgeInsets.fromLTRB(
                          ShioriSpace.s24,
                          ShioriSpace.s12,
                          ShioriSpace.s24,
                          ShioriSpace.s12,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              textDirection: TextDirection.ltr,
                              children: [
                                TvPositionText(player: widget.player),
                                const SizedBox(width: ShioriSpace.s12),
                                Expanded(
                                  child: TvSeekBar(
                                    player: widget.player,
                                    accent: accent,
                                  ),
                                ),
                                const SizedBox(width: ShioriSpace.s12),
                                TvRemainingText(player: widget.player),
                              ],
                            ),
                            const SizedBox(height: ShioriSpace.s8),
                            Row(
                              textDirection: TextDirection.ltr,
                              children: [
                                transport(
                                  widget.sound
                                      ? l10n.previous_file
                                      : l10n.previous_episode,
                                  const Icon(
                                    Symbols.skip_previous_rounded,
                                    fill: 1,
                                    size: 30,
                                  ),
                                  widget.onPrevious,
                                ),
                                const SizedBox(width: ShioriSpace.s12),
                                transport(
                                  l10n.shortcut_seek_back(widget.skip),
                                  IconTheme.merge(
                                    data: const IconThemeData(size: 30),
                                    child: SkipSecondsIcon(
                                      seconds: widget.skip,
                                      forward: false,
                                    ),
                                  ),
                                  () => widget.onSkip(-widget.skip),
                                ),
                                const SizedBox(width: ShioriSpace.s12),
                                TvPlayPauseButton(
                                  player: widget.player,
                                  accent: accent,
                                  focusNode: _playFocus,
                                ),
                                const SizedBox(width: ShioriSpace.s12),
                                transport(
                                  l10n.shortcut_seek_forward(widget.skip),
                                  IconTheme.merge(
                                    data: const IconThemeData(size: 30),
                                    child: SkipSecondsIcon(
                                      seconds: widget.skip,
                                      forward: true,
                                    ),
                                  ),
                                  () => widget.onSkip(widget.skip),
                                ),
                                const SizedBox(width: ShioriSpace.s12),
                                transport(
                                  widget.sound
                                      ? l10n.next_file
                                      : l10n.next_episode,
                                  const Icon(
                                    Symbols.skip_next_rounded,
                                    fill: 1,
                                    size: 30,
                                  ),
                                  widget.onNext,
                                ),
                                const SizedBox(width: ShioriSpace.s24),
                                Expanded(
                                  child: Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: TvPlayerPillBar(
                                      player: widget.player,
                                      accent: accent,
                                      qualityListenable:
                                          widget.qualityListenable,
                                      buildQualityOptions:
                                          widget.buildQualityOptions,
                                      onSettings: widget.onSettings,
                                      speedListenable: widget.speedListenable,
                                      onSetSpeed: widget.onSetSpeed,
                                      onPickSubtitle: widget.onPickSubtitle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
