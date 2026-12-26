import 'dart:async';
import 'dart:math';

import 'package:mangayomi/utils/platform_utils.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/player/utils/scrub_preview.dart';
import 'package:mangayomi/modules/player/widgets/custom_track_shape.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';

class CustomSeekBar extends StatefulWidget {
  final Player player;
  final Duration? delta;
  final Function(Duration)? onSeekStart;
  final Function(Duration)? onSeekEnd;
  final ValueNotifier<List<(String, int)>> chapterMarks;
  final ValueChanged<bool>? onHoverChanged;

  /// The opening and the ending, in milliseconds, marked on the track.
  final ValueListenable<List<(int, int)>>? skipRanges;

  /// Pictures of the places the bar, or a swipe's [delta], is dragged to.
  final ScrubPreview? preview;

  const CustomSeekBar({
    super.key,
    this.onSeekStart,
    this.onSeekEnd,
    required this.player,
    this.delta,
    required this.chapterMarks,
    this.onHoverChanged,
    this.skipRanges,
    this.preview,
  });

  @override
  CustomSeekBarState createState() => CustomSeekBarState();
}

class CustomSeekBarState extends State<CustomSeekBar> {
  Duration? tempPosition;
  late Player player = widget.player;
  Duration position = Duration.zero;
  late Duration duration = player.state.duration;
  Duration buffer = Duration.zero;

  bool _dragging = false;

  static final _noPicture = ValueNotifier<Uint8List?>(null);

  // Whether the right-hand figure is the time left; kept while the app runs.
  static bool _showRemaining = true;
  bool _hovering = false;
  double? _hoverFraction;
  Duration? _hoverPosition;

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<Duration>? _bufferSubscription;

  @override
  void initState() {
    super.initState();
    _positionSubscription = player.stream.position.listen((event) {
      if (mounted) {
        setState(() {
          position = event;
        });
      }
    });
    _durationSubscription = player.stream.duration.listen((event) {
      if (mounted) {
        setState(() {
          duration = event;
        });
      }
    });
    _bufferSubscription = player.stream.buffer.listen((event) {
      if (mounted) {
        setState(() {
          buffer = event;
        });
      }
    });
    position = player.state.position;
    duration = player.state.duration;
    buffer = player.state.buffer;
    if (widget.delta case final at?) widget.preview?.show(at);
  }

  @override
  void didUpdateWidget(CustomSeekBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.delta == oldWidget.delta) return;
    if (widget.delta case final at?) {
      widget.preview?.show(at);
    } else {
      _endPreview();
    }
  }

  /// After the frame: the tree takes no rebuild while it is built or taken
  /// down.
  void _endPreview() {
    if (widget.preview case final preview?) scheduleMicrotask(preview.end);
  }

  @override
  void dispose() {
    if (_dragging || widget.delta != null) _endPreview();
    if (_hovering) widget.onHoverChanged?.call(false);
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _bufferSubscription?.cancel();
    super.dispose();
  }

  void _onTrackHover(double localDx, double trackWidth) {
    if (trackWidth <= 0 || duration <= Duration.zero) return;
    final wasHovering = _hovering;
    if (!wasHovering) widget.onHoverChanged?.call(true);
    final fraction = (localDx / trackWidth).clamp(0.0, 1.0);
    final target = Duration(
      milliseconds: (fraction * duration.inMilliseconds).round(),
    );
    setState(() {
      _hovering = true;
      _hoverFraction = fraction;
      _hoverPosition = target;
    });
  }

  void _onTrackHoverExit() {
    if (_hovering) widget.onHoverChanged?.call(false);
    if (!mounted) return;
    setState(() {
      _hovering = false;
      _hoverFraction = null;
      _hoverPosition = null;
    });
  }

  String? _chapterLabelAt(int positionMs) {
    final marks = widget.chapterMarks.value;
    if (marks.isEmpty) return null;
    (String, int)? current;
    for (final mark in marks) {
      if (mark.$2 <= positionMs) {
        current = mark;
      } else {
        break;
      }
    }
    return current?.$1;
  }

  /// Time runs from left to right in every language, as the track, the tap
  /// and the swipe count it.
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Builder(builder: _bar),
  );

  Widget _bar(BuildContext context) {
    final maxValue = max(duration.inMilliseconds.toDouble(), 0).toDouble();
    final rawValue = (widget.delta ?? tempPosition ?? position).inMilliseconds
        .toDouble();
    final clampedValue = rawValue.clamp(0, maxValue).toDouble();
    final previewPosition = widget.delta ?? tempPosition ?? position;
    final fraction = maxValue > 0 ? (clampedValue / maxValue) : 0.0;
    // A drag wins over a hover: a mouse can be in both.
    final bubbleFraction = _dragging ? fraction : (_hoverFraction ?? fraction);
    final bubblePosition = _dragging
        ? previewPosition
        : (_hoverPosition ?? previewPosition);
    final showBubble = _dragging || _hovering;
    final timeStyle = context.shiori.text.meta.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    String at(Duration place) =>
        '${place.label(reference: duration)} / '
        '${duration.label(reference: duration)}';
    Duration stepped(int seconds) {
      final to = previewPosition + Duration(seconds: seconds);
      if (to < Duration.zero) return Duration.zero;
      return to > duration ? duration : to;
    }

    void step(Duration to) {
      widget.onSeekEnd?.call(to - position);
      widget.player.seek(to);
    }

    final height = isDesktop
        ? 20.0
        : max(32.0, 8 + MediaQuery.textScalerOf(context).scale(16));
    // Clear of the glass it stands on, which reaches a little higher.
    final above = height + ShioriSpace.s12;
    return SizedBox(
      height: height,
      child: Row(
        children: [
          if (!isDesktop)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s8),
              child: Text(
                previewPosition.label(reference: duration),
                style: timeStyle,
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => MouseRegion(
                opaque: true,
                hitTestBehavior: HitTestBehavior.opaque,
                onHover: (event) =>
                    _onTrackHover(event.localPosition.dx, constraints.maxWidth),
                onExit: (_) {
                  _onTrackHoverExit();
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 4.0,
                        activeTrackColor: context.shiori.color.accent,
                        inactiveTrackColor: Colors.white.withValues(
                          alpha: 0.22,
                        ),
                        secondaryActiveTrackColor: Colors.white.withValues(
                          alpha: 0.45,
                        ),
                        overlayColor: context.shiori.color.accentInk.withValues(
                          alpha: 0.20,
                        ),
                        thumbShape: const _M3SliderThumbShape(),
                        trackShape: CustomTrackShape(
                          currentPosition: clampedValue,
                          bufferPosition: max(
                            buffer.inMilliseconds.toDouble(),
                            0,
                          ),
                          maxValue: maxValue < 1 ? 1 : maxValue,
                          chapterMarks: widget.chapterMarks.value,
                          chapterMarkWidth: 2.5,
                          highlights: widget.skipRanges?.value ?? const [],
                        ),
                      ),
                      // Its own steps are a tenth of the whole.
                      child: Semantics(
                        slider: true,
                        textDirection: TextDirection.ltr,
                        value: at(previewPosition),
                        increasedValue: at(stepped(10)),
                        decreasedValue: at(stepped(-10)),
                        onIncrease: () => step(stepped(10)),
                        onDecrease: () => step(stepped(-10)),
                        excludeSemantics: true,
                        child: Slider(
                          max: maxValue,
                          value: clampedValue,
                          secondaryTrackValue: max(
                            buffer.inMilliseconds.toDouble(),
                            0,
                          ),
                          onChangeStart: (value) {
                            setState(() => _dragging = true);
                          },
                          onChanged: (value) {
                            widget.preview?.show(
                              Duration(milliseconds: value.toInt()),
                            );
                            widget.onSeekStart?.call(
                              Duration(
                                milliseconds:
                                    value.toInt() - position.inMilliseconds,
                              ),
                            );
                            if (mounted) {
                              setState(() {
                                tempPosition = Duration(
                                  milliseconds: value.toInt(),
                                );
                              });
                            }
                          },
                          onChangeEnd: (value) async {
                            widget.preview?.end();
                            widget.onSeekEnd?.call(
                              Duration(
                                milliseconds:
                                    value.toInt() - position.inMilliseconds,
                              ),
                            );
                            widget.player.seek(
                              Duration(milliseconds: value.toInt()),
                            );
                            setState(() {
                              _dragging = false;
                              // Otherwise the thumb and times stayed where it was
                              // dropped.
                              tempPosition = null;
                            });
                          },
                        ),
                      ),
                    ),
                    ValueListenableBuilder<Uint8List?>(
                      valueListenable: widget.preview?.picture ?? _noPicture,
                      builder: (context, picture, _) {
                        // A swipe on the video has a bubble for its picture
                        // alone: its time is under the finger already.
                        if (!showBubble &&
                            (widget.delta == null || picture == null)) {
                          return const SizedBox.shrink();
                        }
                        final bubble = IgnorePointer(
                          child: _ScrubPreviewBubble(
                            label: bubblePosition.label(reference: duration),
                            chapterLabel: _chapterLabelAt(
                              bubblePosition.inMilliseconds,
                            ),
                            picture: picture,
                          ),
                        );
                        if (picture == null) {
                          return Positioned(
                            bottom: above,
                            left: 0,
                            right: 0,
                            child: Align(
                              alignment: Alignment(
                                (bubbleFraction * 2 - 1).clamp(-1.0, 1.0),
                                0,
                              ),
                              child: bubble,
                            ),
                          );
                        }
                        // Over the thumb, as far as the track reaches.
                        const width = _ScrubPreviewBubble.pictureWidth;
                        return Positioned(
                          bottom: above,
                          width: width,
                          left:
                              (bubbleFraction * constraints.maxWidth -
                                      width / 2)
                                  .clamp(
                                    0,
                                    max(0, constraints.maxWidth - width),
                                  )
                                  .toDouble(),
                          child: bubble,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!isDesktop)
            Semantics(
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(ShioriShape.pill),
                onTap: () => setState(() => _showRemaining = !_showRemaining),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ShioriSpace.s8,
                    vertical: ShioriSpace.s4,
                  ),
                  child: Text(
                    _showRemaining
                        ? '−${(duration - previewPosition).clamp(Duration.zero, duration).label(reference: duration)}'
                        : duration.label(reference: duration),
                    style: timeStyle.copyWith(
                      color: Colors.white.withValues(alpha: Alphas.secondary),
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

/// The floating bubble shown above the thumb while scrubbing: shows the
/// target timecode (and the chapter it falls in, if any) styled as an M3 Tooltip.
class _ScrubPreviewBubble extends StatelessWidget {
  final String label;
  final String? chapterLabel;
  final Uint8List? picture;

  const _ScrubPreviewBubble({
    required this.label,
    this.chapterLabel,
    this.picture,
  });

  static const pictureWidth = 168.0;

  @override
  Widget build(BuildContext context) {
    // On the scrim: white text on a light theme surface was unreadable.
    final text = context.shiori.text;
    return Container(
      padding: picture == null
          ? const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s12,
              vertical: ShioriSpace.s4,
            )
          : const EdgeInsets.all(ShioriSpace.s4),
      decoration: BoxDecoration(
        color: ShioriScrim.underText,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        boxShadow: const [
          BoxShadow(
            color: ShioriScrim.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (picture case final picture?)
            ClipRRect(
              borderRadius: BorderRadius.circular(ShioriShape.cover),
              child: SizedBox(
                width: pictureWidth - 2 * ShioriSpace.s4,
                height: (pictureWidth - 2 * ShioriSpace.s4) * 9 / 16,
                child: ColoredBox(
                  color: Colors.black,
                  child: Image.memory(
                    picture,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          Text(
            label,
            style: text.row.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (chapterLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                chapterLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.meta.copyWith(
                  color: Colors.white.withValues(alpha: Alphas.secondary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Material Design 3 thumb with smooth activation halo.
class _M3SliderThumbShape extends SliderComponentShape {
  const _M3SliderThumbShape();

  static const double _thumbRadius = 5.0;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(_thumbRadius * 2, _thumbRadius * 2);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final accentColor = sliderTheme.activeTrackColor ?? Colors.white;

    final double haloRadius = _thumbRadius + (6.0 * activationAnimation.value);
    if (activationAnimation.value > 0.05) {
      canvas.drawCircle(
        center,
        haloRadius,
        Paint()
          ..color = accentColor.withValues(
            alpha: 0.28 * activationAnimation.value,
          ),
      );
    }

    canvas.drawCircle(center, _thumbRadius, Paint()..color = Colors.white);
  }
}
