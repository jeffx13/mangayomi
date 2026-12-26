import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/cast/cast_button.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_texts.dart';
import 'package:mangayomi/modules/player/widgets/player_panel.dart';
import 'package:mangayomi/modules/widgets/over_bar.dart';
import 'package:mangayomi/modules/widgets/skip_seconds_icon.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/speed_text.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';
import 'package:shiori/shiori.dart';

/// The player while its video is on a TV: a remote for the TV, with the
/// episode's picture in the video's place.
class CastScreen extends StatefulWidget {
  const CastScreen({
    super.key,
    required this.cast,
    required this.title,
    required this.picture,
    required this.skipSeconds,
    required this.onBack,
    required this.onDevices,
    this.onEpisodes,
    this.skip,
    this.sleepGlyph,
    this.sleepPanel,
    this.speedPanel,
    this.onPrevious,
    this.onNext,
    this.previousIsChapter = false,
    this.nextIsChapter = false,
    this.offer,
    this.sound = false,
  });

  /// Whether what the TV plays is a file of sound.
  final bool sound;

  final CastController cast;
  final Widget title;
  final Widget picture;
  final int skipSeconds;
  final VoidCallback onBack;
  final VoidCallback onDevices;

  /// Opens the list of episodes, or of the file's chapters.
  final VoidCallback? onEpisodes;

  /// What the player's skip button does, for the TV.
  final ShioriBarAction? skip;

  /// The sleep timer's button and panel; the panel is asked for as it opens.
  final Widget? sleepGlyph;
  final Widget Function()? sleepPanel;
  final Widget Function()? speedPanel;

  /// Null where there is no such episode.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool previousIsChapter;
  final bool nextIsChapter;

  /// Over the timeline, such as to skip the opening.
  final Widget? offer;

  @override
  State<CastScreen> createState() => _CastScreenState();
}

class _CastScreenState extends State<CastScreen> {
  final _bar = GlobalKey();

  CastController get _cast => widget.cast;

  /// [child] on glass over the buttons, which stay, as far from the sides as
  /// over a picture.
  Future<void> _over(Widget child) => showOverBar(
    context,
    bar: (screen) => switch (placeOf(_bar, screen)) {
      null => null,
      final bar => const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s8,
      ).deflateRect(bar),
    },
    glass: (context, shown, child) => PlayerPanel(
      maxWidth: 420,
      padding: EdgeInsets.zero,
      opacity: shown,
      child: child,
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cast = _cast;
    final ready = cast.phase == CastPhase.casting && !cast.loading;
    void skip(int seconds) => cast.skip(Duration(seconds: seconds));
    final state = Semantics(
      liveRegion: true,
      child: Text(
        castStateText(l10n, cast),
        textAlign: TextAlign.center,
        style: context.shiori.text.section.copyWith(color: Colors.white),
      ),
    );

    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?widget.offer,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: _SeekBar(cast: cast, enabled: ready),
          ),
        ),
        // Smaller rather than off a narrow screen.
        ClearOfPanel(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisSize: MainAxisSize.min,
              spacing: ShioriSpace.s16,
              children: [
                ShioriOverlayIconButton(
                  tooltip: widget.previousIsChapter
                      ? l10n.previous_chapter
                      : widget.sound
                      ? l10n.previous_file
                      : l10n.previous_episode,
                  icon: const Icon(Symbols.skip_previous_rounded, fill: 1),
                  onPressed: ready ? widget.onPrevious : null,
                ),
                ShioriOverlayIconButton(
                  tooltip: l10n.shortcut_seek_back(widget.skipSeconds),
                  icon: SkipSecondsIcon(
                    seconds: widget.skipSeconds,
                    forward: false,
                  ),
                  size: 32,
                  onPressed: ready ? () => skip(-widget.skipSeconds) : null,
                ),
                ShioriOverlayIconButton(
                  tooltip: cast.playing ? l10n.pause : l10n.play,
                  emphasized: true,
                  size: 32,
                  icon: Icon(
                    cast.playing
                        ? Symbols.pause_rounded
                        : Symbols.play_arrow_rounded,
                    fill: 1,
                  ),
                  onPressed: ready ? cast.toggle : null,
                ),
                ShioriOverlayIconButton(
                  tooltip: l10n.shortcut_seek_forward(widget.skipSeconds),
                  icon: SkipSecondsIcon(
                    seconds: widget.skipSeconds,
                    forward: true,
                  ),
                  size: 32,
                  onPressed: ready ? () => skip(widget.skipSeconds) : null,
                ),
                ShioriOverlayIconButton(
                  tooltip: widget.nextIsChapter
                      ? l10n.next_chapter
                      : widget.sound
                      ? l10n.next_file
                      : l10n.next_episode,
                  icon: const Icon(Symbols.skip_next_rounded, fill: 1),
                  onPressed: ready ? widget.onNext : null,
                ),
              ],
            ),
          ),
        ),
        if (cast.volume case final volume?)
          ClearOfPanel(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: _Volume(volume: volume, onChanged: cast.setVolume),
            ),
          ),
        ShioriActionBar(key: _bar, actions: _actions(context, ready)),
      ],
    );

    final picture = Padding(
      padding: const EdgeInsets.all(ShioriSpace.s16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: widget.picture),
          const SizedBox(height: ShioriSpace.s16),
          state,
        ],
      ),
    );

    return Material(
      color: Colors.black,
      // A keyboard's keys are for the TV, not the video waiting behind.
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.space): cast.toggle,
          const SingleActivator(LogicalKeyboardKey.mediaPlayPause): cast.toggle,
          const SingleActivator(LogicalKeyboardKey.mediaPlay): cast.play,
          const SingleActivator(LogicalKeyboardKey.mediaPause): cast.pause,
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              skip(-widget.skipSeconds),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              skip(widget.skipSeconds),
          const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
        },
        child: Focus(
          autofocus: true,
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    ShioriOverlayIconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      size: 24,
                      onPressed: widget.onBack,
                      icon: const BackButtonIcon(),
                    ),
                    Expanded(child: widget.title),
                    if (widget.onEpisodes case final onEpisodes?)
                      ShioriOverlayIconButton(
                        tooltip: widget.sound ? l10n.chapters : l10n.episodes,
                        size: 24,
                        onPressed: onEpisodes,
                        icon: const Icon(Symbols.format_list_numbered_rounded),
                      ),
                    CastButton(cast: cast, onPressed: widget.onDevices),
                  ],
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, room) {
                      // Short, as a phone on its side: beside each other.
                      if (room.maxHeight < 420 &&
                          room.maxWidth > room.maxHeight) {
                        return Row(
                          children: [
                            Expanded(child: picture),
                            Expanded(
                              child: SingleChildScrollView(child: controls),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Expanded(child: picture),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: room.maxHeight * 0.7,
                            ),
                            child: SingleChildScrollView(child: controls),
                          ),
                        ],
                      );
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

  /// What the TV can't do has no button.
  List<ShioriBarAction> _actions(BuildContext context, bool ready) {
    final l10n = context.l10n;
    final cast = _cast;
    final skip = widget.skip;
    return [
      if (skip != null)
        ShioriBarAction(
          id: skip.id,
          icon: skip.icon,
          value: skip.value,
          label: skip.label,
          tooltip: skip.tooltip,
          onPressed: ready ? skip.onPressed : null,
          onHold: skip.onHold,
        ),
      if (cast.subtitles.isNotEmpty)
        ShioriBarAction(
          id: 'subtitle',
          icon: const Icon(Symbols.closed_caption_rounded),
          label: l10n.video_subtitle,
          onPressed: ready ? () => _over(_Subtitles(cast: cast)) : null,
        ),
      if (cast.takesRate && widget.speedPanel != null)
        ShioriBarAction(
          id: 'speed',
          icon: const Icon(Symbols.slow_motion_video_rounded),
          value: speedText(cast.rate),
          label: l10n.speed,
          tooltip: l10n.playback_speed,
          onPressed: ready ? () => _over(widget.speedPanel!()) : null,
        ),
      if (widget.sleepPanel case final panel?)
        ShioriBarAction(
          id: 'sleep',
          icon: widget.sleepGlyph ?? const Icon(Symbols.bedtime_rounded),
          label: l10n.player_sleep,
          tooltip: l10n.book_sleep_timer,
          onPressed: ready ? () => _over(panel()) : null,
        ),
      ShioriBarAction(
        id: 'stop',
        icon: const Icon(Symbols.stop_circle_rounded),
        label: l10n.stop,
        tooltip: l10n.cast_stop,
        onPressed: () => cast.stop(),
      ),
    ];
  }
}

/// The tracks the TV can show, and none.
class _Subtitles extends StatelessWidget {
  const _Subtitles({required this.cast});

  final CastController cast;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cast,
    builder: (context, _) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, name) in [
          (null, context.l10n.off),
          for (final (i, (name, _)) in cast.subtitles.indexed) (i, name),
        ])
          Semantics(
            selected: cast.track == i,
            child: ShioriSettingRow(
              title: name,
              arrow: false,
              trailing: cast.track == i
                  ? const Icon(Symbols.check_rounded)
                  : null,
              onTap: () {
                cast.showTrack(i);
                Navigator.pop(context);
              },
            ),
          ),
      ],
    ),
  );
}

/// How loud the TV is.
class _Volume extends StatefulWidget {
  const _Volume({required this.volume, required this.onChanged});

  final double volume;
  final ValueChanged<double> onChanged;

  @override
  State<_Volume> createState() => _VolumeState();
}

class _VolumeState extends State<_Volume> {
  /// Where the thumb is while a finger holds it.
  double? _held;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
    child: Row(
      children: [
        const Icon(Symbols.volume_down_rounded, color: Colors.white),
        Expanded(
          child: Slider(
            value: (_held ?? widget.volume).clamp(0, 1),
            inactiveColor: Colors.white.withValues(alpha: 0.3),
            semanticFormatterCallback: (v) =>
                '${context.l10n.cast_volume}: ${(v * 100).round()}%',
            onChanged: (v) => setState(() => _held = v),
            // The TV is told where the finger left it, not all the way there.
            onChangeEnd: (v) {
              setState(() => _held = null);
              widget.onChanged(v);
            },
          ),
        ),
        const Icon(Symbols.volume_up_rounded, color: Colors.white),
      ],
    ),
  );
}

class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.cast, required this.enabled});

  final CastController cast;
  final bool enabled;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  /// Where the thumb is while a finger holds it, in milliseconds.
  double? _held;

  @override
  Widget build(BuildContext context) {
    final between = widget.cast.between;
    final total = between
        ? Duration.zero
        : widget.cast.duration ?? Duration.zero;
    final length = total.inMilliseconds.toDouble();
    final at = (_held ?? widget.cast.position.inMilliseconds.toDouble()).clamp(
      0.0,
      length,
    );
    // Times of the video before would read as the next one's.
    String time(double ms) => between
        ? '--:--'
        : Duration(milliseconds: ms.round()).label(reference: total);
    final style = context.shiori.text.meta.copyWith(
      color: Colors.white,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      children: [
        Text(time(at), style: style),
        Expanded(
          child: Slider(
            value: at,
            max: length,
            inactiveColor: Colors.white.withValues(alpha: 0.3),
            semanticFormatterCallback: time,
            onChanged: widget.enabled && length > 0
                ? (value) => setState(() => _held = value)
                : null,
            onChangeEnd: (value) {
              setState(() => _held = null);
              widget.cast.seek(Duration(milliseconds: value.round()));
            },
          ),
        ),
        Text(time(length), style: style),
      ],
    );
  }
}
