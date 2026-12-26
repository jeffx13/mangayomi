import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/player/widgets/speed_slider.dart';
import 'package:mangayomi/modules/player/utils/temporary_playback_speed.dart';
import 'package:mangayomi/modules/player/utils/track_list_builder.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_focusable.dart';
import 'package:mangayomi/utils/speed_text.dart';

/// Quality first: it is the dub or sub choice here.
class TvPlayerPillBar extends StatelessWidget {
  const TvPlayerPillBar({
    super.key,
    required this.player,
    required this.accent,
    required this.qualityListenable,
    required this.buildQualityOptions,
    required this.onSettings,
    required this.speedListenable,
    required this.onSetSpeed,
    required this.onPickSubtitle,
  });

  final Player player;
  final Color accent;
  final Listenable qualityListenable;
  final List<TrackOption> Function() buildQualityOptions;
  final VoidCallback onSettings;
  final ValueListenable<double> speedListenable;
  final ValueChanged<double> onSetSpeed;

  /// Sets a subtitle track picked by hand.
  final ValueChanged<SubtitleTrack> onPickSubtitle;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: qualityListenable,
      builder: (context, _) {
        final quality = buildQualityOptions();
        return StreamBuilder<Tracks>(
          stream: player.stream.tracks,
          initialData: player.state.tracks,
          builder: (context, tracksSnap) {
            final tracks = tracksSnap.data ?? player.state.tracks;
            return StreamBuilder<Track>(
              stream: player.stream.track,
              initialData: player.state.track,
              builder: (context, trackSnap) {
                final current = trackSnap.data ?? player.state.track;
                final subs = tracks.subtitle
                    .where((t) => t.id != 'auto' && t.id != 'no')
                    .toList();
                // A "sub" quality already bakes subtitles into the stream, so
                // hide the subtitle group when one is selected.
                final subQualitySelected = quality.any(
                  (q) => q.selected && q.label.toLowerCase().contains('sub'),
                );

                final groups = <List<Widget>>[];

                if (quality.isNotEmpty) {
                  groups.add([
                    for (final q in quality)
                      _TrackPill(
                        accent: accent,
                        icon: Symbols.hd_rounded,
                        label: q.label,
                        selected: q.selected,
                        onTap: q.onTap,
                      ),
                  ]);
                }

                // No "off": the chosen track pressed again is off.
                if (!subQualitySelected && subs.isNotEmpty) {
                  groups.add([
                    for (final s in subs)
                      _TrackPill(
                        accent: accent,
                        icon: Symbols.closed_caption_rounded,
                        label: _trackLabel(s.title, s.language, s.id),
                        selected: s.id == current.subtitle.id,
                        onTap: () => onPickSubtitle(
                          s.id == current.subtitle.id ? SubtitleTrack.no() : s,
                        ),
                      ),
                  ]);
                }

                final children = <Widget>[];
                for (var i = 0; i < groups.length; i++) {
                  if (i > 0) children.add(const _PillDivider());
                  children.addAll(groups[i]);
                }
                if (children.isNotEmpty) children.add(const _PillDivider());
                children.add(
                  _SpeedPill(
                    accent: accent,
                    speedListenable: speedListenable,
                    onSetSpeed: onSetSpeed,
                  ),
                );
                children.add(const _PillDivider());
                children.add(
                  _TrackPill(
                    accent: accent,
                    icon: Symbols.settings_rounded,
                    label: context.l10n.settings,
                    selected: false,
                    onTap: onSettings,
                  ),
                );
                return Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: children,
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Playback-speed pill: shows the current rate, opens a d-pad-focusable list of
/// presets. Highlighted (like a selected track) whenever it isn't 1×.
class _SpeedPill extends StatelessWidget {
  const _SpeedPill({
    required this.accent,
    required this.speedListenable,
    required this.onSetSpeed,
  });

  final Color accent;
  final ValueListenable<double> speedListenable;
  final ValueChanged<double> onSetSpeed;

  void _showMenu(BuildContext context, double current) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _SpeedMenu(
        accent: accent,
        presets: speedChoices(current),
        current: current,
        onPick: onSetSpeed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: speedListenable,
      builder: (context, rate, _) => _TrackPill(
        accent: accent,
        icon: Symbols.slow_motion_video_rounded,
        label: speedText(rate),
        selected: (rate - 1.0).abs() > 0.001,
        onTap: () => _showMenu(context, rate),
      ),
    );
  }
}

/// Up and Down are always taken, or focus would leave the dialog and could
/// open a second one.
class _SpeedMenu extends StatefulWidget {
  const _SpeedMenu({
    required this.accent,
    required this.presets,
    required this.current,
    required this.onPick,
  });

  final Color accent;
  final List<double> presets;
  final double current;
  final ValueChanged<double> onPick;

  @override
  State<_SpeedMenu> createState() => _SpeedMenuState();
}

class _SpeedMenuState extends State<_SpeedMenu> {
  late final List<FocusNode> _nodes = List.generate(
    widget.presets.length,
    (_) => FocusNode(),
  );
  late int _index;
  late double _speed = widget.current;

  @override
  void initState() {
    super.initState();
    final sel = widget.presets.indexWhere(
      (s) => (s - widget.current).abs() < 0.001,
    );
    _index = sel >= 0 ? sel : widget.presets.length ~/ 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[_index].requestFocus();
    });
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _move(int delta) {
    final next = (_index + delta).clamp(0, _nodes.length - 1);
    if (next != _index) {
      setState(() => _index = next);
      _nodes[next].requestFocus();
      if (_nodes[next].context case final row?) Scrollable.ensureVisible(row);
    } else if (delta > 0) {
      _nodes[next].nextFocus();
    }
  }

  /// The slider below the last preset takes Left and Right itself.
  KeyEventResult _onSliderKey(FocusNode node, KeyEvent event) {
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowUp) {
      if (event is! KeyUpEvent) _nodes[_index].requestFocus();
      return KeyEventResult.handled;
    }
    return k == LogicalKeyboardKey.arrowDown
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  void _pick(int i) {
    widget.onPick(widget.presets[i]);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.playback_speed),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: SizedBox(
        width: 300,
        child: FocusTraversalGroup(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.presets.length; i++)
                  Focus(
                    focusNode: _nodes[i],
                    onKeyEvent: (node, event) {
                      if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
                        return KeyEventResult.ignored;
                      }
                      final k = event.logicalKey;
                      if (k == LogicalKeyboardKey.arrowDown) {
                        _move(1);
                        return KeyEventResult.handled;
                      }
                      if (k == LogicalKeyboardKey.arrowUp) {
                        _move(-1);
                        return KeyEventResult.handled;
                      }
                      // Swallow Left/Right too, so neither can escape sideways.
                      if (k == LogicalKeyboardKey.arrowLeft ||
                          k == LogicalKeyboardKey.arrowRight) {
                        return KeyEventResult.handled;
                      }
                      if (event is KeyDownEvent && isTvPlayerSelectKey(k)) {
                        _pick(i);
                        return KeyEventResult.handled;
                      }
                      return KeyEventResult.ignored;
                    },
                    child: Padding(
                      // Inset, or it clashes with the round corner.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: InkWell(
                        onTap: () => _pick(i),
                        borderRadius: BorderRadius.circular(ShioriShape.card),
                        child: Ink(
                          decoration: BoxDecoration(
                            color: i == _index
                                ? widget.accent.withValues(alpha: 0.18)
                                : null,
                            borderRadius: BorderRadius.circular(
                              ShioriShape.card,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(speedText(widget.presets[i])),
                              ),
                              if ((widget.presets[i] - widget.current).abs() <
                                  0.001)
                                Icon(
                                  Symbols.check_rounded,
                                  fill: 1,
                                  color: widget.accent,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onKeyEvent: _onSliderKey,
                  child: SpeedSlider(
                    speed: _speed,
                    onSelect: (speed) {
                      setState(() => _speed = speed);
                      widget.onPick(speed);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A thin vertical "|" separator between pill groups.
class _PillDivider extends StatelessWidget {
  const _PillDivider();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Colors.white.withValues(alpha: 0.3),
    );
  }
}

/// A compact YouTube-style "Autoplay" labelled switch, focusable for the d-pad.
class TvAutoplayToggle extends StatefulWidget {
  const TvAutoplayToggle({
    super.key,
    required this.accent,
    required this.on,
    required this.onToggle,
  });

  final Color accent;
  final bool on;
  final VoidCallback onToggle;

  @override
  State<TvAutoplayToggle> createState() => _AutoplayToggleState();
}

class _AutoplayToggleState extends State<TvAutoplayToggle> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && isTvPlayerSelectKey(event.logicalKey)) {
          widget.onToggle();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onToggle,
        child: AnimatedContainer(
          duration: ShioriMotion.fast,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ShioriShape.sheet),
            color: _focused
                ? widget.accent.withValues(alpha: 0.25)
                : Colors.transparent,
          ),
          child: AutoplaySwitch(on: widget.on, accent: widget.accent),
        ),
      ),
    );
  }
}

/// The autoplay switch: the knob slides and shows play or pause.
class AutoplaySwitch extends StatelessWidget {
  const AutoplaySwitch({super.key, required this.on, required this.accent});

  final bool on;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    const w = 52.0;
    const h = 28.0;
    const trackH = 22.0;
    const knob = 28.0;
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: ShioriMotion.standard,
            width: w - 4,
            height: trackH,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(trackH / 2),
              color: on
                  ? accent.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.22),
            ),
          ),
          AnimatedAlign(
            duration: ShioriMotion.standard,
            curve: Curves.easeOut,
            alignment: on ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: knob,
              height: knob,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(
                fill: 1,
                on ? Symbols.play_arrow_rounded : Symbols.pause_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _trackLabel(String? title, String? language, String id) {
  final t = (title ?? '').trim();
  if (t.isNotEmpty) return t;
  final l = (language ?? '').trim();
  if (l.isNotEmpty) return l;
  return id;
}

/// A small focusable track pill: accent when focused, faded accent when it's the
/// current track (with a check), else a translucent fill.
class _TrackPill extends StatefulWidget {
  const _TrackPill({
    required this.accent,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color accent;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TrackPill> createState() => _TrackPillState();
}

class _TrackPillState extends State<_TrackPill> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bg = _focused
        ? widget.accent
        : widget.selected
        ? widget.accent.withValues(alpha: 0.4)
        : Colors.white.withValues(alpha: 0.15);
    // Read on the accent once focused; white on the video otherwise.
    final fg = _focused ? ShioriColors.onFill(widget.accent) : Colors.white;
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && isTvPlayerSelectKey(event.logicalKey)) {
          widget.onTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: ShioriMotion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          // A pill, as the phone's: the panel's choices read as one family.
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ShioriShape.pill),
            color: bg,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                fill: 1,
                widget.selected ? Symbols.check_rounded : widget.icon,
                color: fg,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  color: fg,
                  fontSize: ShioriType.reference.meta.fontSize,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
