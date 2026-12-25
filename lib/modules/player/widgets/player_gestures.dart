import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/player/utils/temporary_playback_speed.dart';
import 'package:mangayomi/modules/player/widgets/player_levels.dart';
import 'package:mangayomi/modules/player/widgets/player_overlay_surface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

/// Where a swipe over the video, or a drag of the timeline, is taking it.
class SwipeSeek extends ChangeNotifier {
  SwipeSeek(this._player);

  final Player _player;

  /// How far that is, zero while nothing is dragged.
  Duration by = Duration.zero;

  /// Where a swipe leads; the timeline shows a drag of its own.
  Duration? to;
  bool shown = false;

  Offset? _from;
  Duration _start = Duration.zero;

  /// Where the swipe or drag began, which [by] counts from: the video goes on
  /// under a finger held still.
  Duration get from => shown ? _start : _player.state.position;

  static const _sensitivity = 7500;

  /// [by] is counted from the position now.
  void timeline(Duration by) {
    final position = _player.state.position;
    if (!shown) _start = position;
    this.by = position + by - _start;
    shown = true;
    notifyListeners();
  }

  void drag(Offset at) {
    final from = _from;
    if (from == null) {
      _from = at;
      _start = Duration(seconds: _player.state.position.inSeconds);
      by = Duration.zero;
      return;
    }

    final duration = _player.state.duration.inSeconds;
    final position = _start.inSeconds;
    if (duration == 0) return;

    // A long recording's whole length would make a small slip minutes.
    final span = min(duration, 30 * 60);
    final seconds = -((from.dx - at.dx) * span / _sensitivity).round();
    // A swipe past the start or the end stops there.
    final target = (position + seconds).clamp(0, duration);
    by = Duration(seconds: target - position);
    to = Duration(seconds: target);
    shown = true;
    notifyListeners();
  }

  void end({bool seek = true}) {
    if (to case final to? when seek) _player.seek(to);
    _from = null;
    clear();
  }

  /// The drag of the timeline is over, which seeks by itself.
  void clear() {
    by = Duration.zero;
    to = null;
    shown = false;
    notifyListeners();
  }
}

/// What a finger does on the video: a tap, a double tap on a side, a hold, a
/// swipe along it and a slide up or down.
class PlayerGestures extends StatefulWidget {
  const PlayerGestures({
    super.key,
    required this.speed,
    required this.swipe,
    required this.levels,
    required this.locked,
    required this.scrimFade,
    required this.scrimHeight,
    required this.onTap,
    required this.onDoubleTap,
    required this.onSwipeStart,
    required this.onSwipeEnd,
  });

  final HeldSpeed speed;
  final SwipeSeek swipe;
  final PlayerLevels levels;

  /// Locked, a swipe and a slide do nothing.
  final ValueListenable<bool> locked;
  final Animation<double> scrimFade;
  final double scrimHeight;
  final VoidCallback onTap;
  final void Function({required bool forward}) onDoubleTap;
  final VoidCallback onSwipeStart;
  final VoidCallback onSwipeEnd;

  @override
  State<PlayerGestures> createState() => _PlayerGesturesState();
}

class _PlayerGesturesState extends State<PlayerGestures> {
  /// Kept clear of the edges, where the phone's own swipes start.
  static const double _inset = 16;
  static const _slideSensitivity = 500;

  Offset? _tapPosition;

  bool _onRightHalf(Offset position) =>
      position.dx > (MediaQuery.sizeOf(context).width - _inset * 2) / 2;

  void _endSwipe({bool seek = true}) {
    widget.swipe.end(seek: seek);
    widget.onSwipeEnd();
  }

  @override
  Widget build(BuildContext context) {
    final speed = widget.speed;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onLongPressStart: (d) => speed.start(d.localPosition.dy),
            onLongPressMoveUpdate: (d) => speed.move(d.localPosition.dy),
            onLongPressEnd: (_) => speed.end(),
            onLongPressCancel: speed.end,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: widget.scrimHeight,
                  child: IgnorePointer(
                    child: FadeTransition(
                      opacity: widget.scrimFade,
                      child: const PlayerTopScrim(),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerCancel: (_) => speed.end(),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          left: _inset,
          top: _inset,
          right: _inset,
          bottom: _inset,
          child: GestureDetector(
            excludeFromSemantics: true,
            onTap: widget.onTap,
            onDoubleTapDown: (d) => _tapPosition = d.localPosition,
            onDoubleTap: () => widget.onDoubleTap(
              forward: _tapPosition != null && _onRightHalf(_tapPosition!),
            ),
            // On top, so it takes the hold too, or a slide would win it.
            onLongPressStart: (d) => speed.start(d.localPosition.dy),
            onLongPressMoveUpdate: (d) => speed.move(d.localPosition.dy),
            onLongPressEnd: (_) => speed.end(),
            onLongPressCancel: speed.end,
            onHorizontalDragUpdate: (details) {
              if (widget.locked.value) return;
              if (!widget.swipe.shown) widget.onSwipeStart();
              widget.swipe.drag(details.localPosition);
            },
            onHorizontalDragEnd: (details) {
              if (widget.locked.value) return;
              _endSwipe();
            },
            onHorizontalDragCancel: () => _endSwipe(seek: false),
            onVerticalDragDown: (d) =>
                widget.levels.dragDown(onVolume: _onRightHalf(d.localPosition)),
            onVerticalDragUpdate: (d) {
              if (widget.locked.value) return;
              widget.levels.drag(d.delta.dy / _slideSensitivity);
            },
            child: Listener(
              // A platform interruption can cancel the pointer after Flutter
              // has accepted the long press.
              behavior: HitTestBehavior.translucent,
              onPointerCancel: (_) => speed.end(),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
      ],
    );
  }
}

/// The speed a held finger plays at, twice the one set, which sliding up or
/// down over a video changes; the value is null while none is held.
class HeldSpeed extends ValueNotifier<double?> {
  HeldSpeed(this._player, {required this.slides}) : super(null);

  final Player _player;
  final bool Function() slides;

  /// What plays again once the finger lifts.
  double? _before;
  double _initial = 0;
  double _originY = 0;

  /// Holding still speeds up while locked, as a double tap still seeks.
  void start(double y) {
    if (_before != null) return;
    _before = _player.state.rate;
    _initial = heldPlaybackSpeed(_before!);
    _originY = y;
    value = _initial;
    HapticFeedback.mediumImpact();
    unawaited(_player.setRate(_initial));
  }

  void move(double y) {
    if (_before == null || !slides()) return;
    final speed = slidPlaybackSpeed(_initial, y - _originY);
    if (speed == value) return;
    value = speed;
    HapticFeedback.selectionClick();
    unawaited(_player.setRate(speed));
  }

  void end() {
    final before = _before;
    if (before == null) return;
    _before = null;
    unawaited(_player.setRate(before));
    value = null;
  }
}
