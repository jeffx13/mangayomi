import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/cast/cast_button.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_texts.dart';
import 'package:mangayomi/modules/widgets/skip_seconds_icon.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';
import 'package:shiori/shiori.dart';

/// The player while its video is on a TV: the title's cover in the picture's
/// place, and controls that drive the TV.
class CastScreen extends StatelessWidget {
  const CastScreen({
    super.key,
    required this.cast,
    required this.title,
    required this.cover,
    required this.skipSeconds,
    required this.onBack,
    required this.onDevices,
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
  final Widget cover;
  final int skipSeconds;
  final VoidCallback onBack;
  final VoidCallback onDevices;

  /// Null where there is no such episode.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool previousIsChapter;
  final bool nextIsChapter;

  /// Over the timeline, such as to skip the opening.
  final Widget? offer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
              skip(-skipSeconds),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              skip(skipSeconds),
          const SingleActivator(LogicalKeyboardKey.escape): onBack,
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
                      onPressed: onBack,
                      icon: const BackButtonIcon(),
                    ),
                    Expanded(child: title),
                    CastButton(cast: cast, onPressed: onDevices),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(ShioriSpace.s16),
                    child: LayoutBuilder(
                      builder: (context, room) {
                        final picture = ClipRRect(
                          borderRadius: BorderRadius.circular(
                            ShioriShape.cover,
                          ),
                          child: cover,
                        );
                        // Short, as a phone on its side: beside each other.
                        return room.maxHeight < 240
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  picture,
                                  const SizedBox(width: ShioriSpace.s16),
                                  Flexible(child: state),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(child: picture),
                                  const SizedBox(height: ShioriSpace.s16),
                                  state,
                                ],
                              );
                      },
                    ),
                  ),
                ),
                ?offer,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ShioriSpace.s16,
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: _SeekBar(cast: cast, enabled: ready),
                  ),
                ),
                Row(
                  textDirection: TextDirection.ltr,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: ShioriSpace.s16,
                  children: [
                    ShioriOverlayIconButton(
                      tooltip: previousIsChapter
                          ? l10n.previous_chapter
                          : sound
                          ? l10n.previous_file
                          : l10n.previous_episode,
                      icon: const Icon(Symbols.skip_previous_rounded, fill: 1),
                      onPressed: ready ? onPrevious : null,
                    ),
                    ShioriOverlayIconButton(
                      tooltip: l10n.shortcut_seek_back(skipSeconds),
                      icon: SkipSecondsIcon(
                        seconds: skipSeconds,
                        forward: false,
                      ),
                      size: 32,
                      onPressed: ready ? () => skip(-skipSeconds) : null,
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
                      tooltip: l10n.shortcut_seek_forward(skipSeconds),
                      icon: SkipSecondsIcon(
                        seconds: skipSeconds,
                        forward: true,
                      ),
                      size: 32,
                      onPressed: ready ? () => skip(skipSeconds) : null,
                    ),
                    ShioriOverlayIconButton(
                      tooltip: nextIsChapter
                          ? l10n.next_chapter
                          : sound
                          ? l10n.next_file
                          : l10n.next_episode,
                      icon: const Icon(Symbols.skip_next_rounded, fill: 1),
                      onPressed: ready ? onNext : null,
                    ),
                  ],
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(44, 44),
                  ),
                  onPressed: () => cast.stop(),
                  child: Text(l10n.cast_stop),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
    final total = widget.cast.duration ?? Duration.zero;
    final length = total.inMilliseconds.toDouble();
    final at = (_held ?? widget.cast.position.inMilliseconds.toDouble()).clamp(
      0.0,
      length,
    );
    String time(double ms) =>
        Duration(milliseconds: ms.round()).label(reference: total);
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
