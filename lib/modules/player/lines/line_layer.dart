import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/lines/word_at.dart';
import 'package:mangayomi/modules/player/utils/player_lock.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_view.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';
import 'package:mangayomi/services/subtitles/plain_subtitle.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// The second line's color.
const secondLineColor = Color(0xFFFFE9A8); // shiori: read over any video
const _secondSize = 0.75;

/// The subtitle lines as the app draws them: the first, the second under it,
/// and their words to be tapped. Over a paused picture a held word is read
/// from the picture itself.
class LineLayer extends ConsumerStatefulWidget {
  const LineLayer({
    super.key,
    required this.lines,
    required this.episode,
    required this.controlsShown,
    required this.panelOpen,
    required this.fit,
    required this.contained,
  });

  final PlayerLines lines;
  final Chapter episode;

  /// With the phone's controls up, the lines stand above their bar, which a
  /// panel takes away.
  final ValueListenable<bool> controlsShown;
  final bool panelOpen;

  /// How the picture fills its place; [contained] where it is whole in it.
  final ValueListenable<BoxFit> fit;
  final bool contained;

  @override
  ConsumerState<LineLayer> createState() => _LineLayerState();
}

class _LineLayerState extends ConsumerState<LineLayer> {
  /// Where the finger is while the picture's words are read.
  Offset? _reading;

  PlayerLines get lines => widget.lines;

  @override
  void initState() {
    super.initState();
    lines.holdPicture = _hold;
  }

  @override
  void didUpdateWidget(LineLayer old) {
    super.didUpdateWidget(old);
    lines.holdPicture = _hold;
  }

  @override
  void dispose() {
    if (lines.holdPicture == _hold) lines.holdPicture = null;
    super.dispose();
  }

  /// Where the whole picture stands in [box], past its edges where it is cut.
  Rect _picture(Size box) {
    final PlayerState(:width, :height) = lines.player.state;
    final video = Size((width ?? 16).toDouble(), (height ?? 9).toDouble());
    final FittedSizes(:source, :destination) = applyBoxFit(
      widget.contained ? BoxFit.contain : widget.fit.value,
      video,
      box,
    );
    return Rect.fromCenter(
      center: box.center(Offset.zero),
      width: video.width * destination.width / source.width,
      height: video.height * destination.height / source.height,
    );
  }

  bool _hold(Offset global) {
    if (!ref.read(learningProvider).tapSubtitle ||
        playerLocked.value ||
        !lines.appDraws ||
        lines.player.state.playing) {
      return false;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox) return false;
    final local = box.globalToLocal(global);
    final picture = _picture(box.size);
    if (!picture.contains(local)) return false;
    if (_reading == null) {
      unawaited(
        _read(
          local,
          Offset(
            (local.dx - picture.left) / picture.width,
            (local.dy - picture.top) / picture.height,
          ),
        ),
      );
    }
    return true;
  }

  Future<void> _read(Offset local, Offset at) async {
    final manga = widget.episode.manga.value;
    if (manga == null) return;
    final l10n = context.l10n;
    final position = lines.player.state.position;
    // Played on or gone to another file, the finger's picture is gone.
    bool gone() =>
        !mounted ||
        lines.player.state.playing ||
        lines.player.state.position != position;
    setState(() => _reading = local);
    try {
      HapticFeedback.mediumImpact();
      await ref.read(deviceReadsPicturesProvider.future);
      final frame = await lines.frame();
      if (frame == null || gone()) return;
      final language = lines.player.state.track.subtitle.language;
      final said = language == null || language == 'auto'
          ? manga.lang ?? ''
          : language;
      final read = await ref.read(pictureReadProvider)(
        frame,
        by: ref.read(pictureReaderProvider),
        language: said,
        at: at,
      );
      final point = Offset(at.dx * read.size.width, at.dy * read.size.height);
      final bubble = bubbleAt(
        read.bubbles,
        point,
        reach: read.size.height * 0.03,
      );
      final found = bubble == null
          ? null
          : await _wordAt(bubble.text, bubble.letterAt(point));
      if (gone()) return;
      if (bubble == null || found == null) {
        botToast(l10n.learning_no_words);
        return;
      }
      final (start, end) = found;
      final sentence = bubble.text.replaceAll('\n', ' ');
      lines.open(
        BookLookup(
          text: bubble.text.substring(start, end),
          manga: manga,
          chapter: widget.episode,
          place: placeOfTime(position),
          lang: said,
          sentence: sentence,
          sentenceAt: start,
          paragraph: sentence,
          picture: () async => frame,
        ),
        marks: [
          for (final box in bubble.boxesOf(start, end))
            Rect.fromLTRB(
              box.left / read.size.width,
              box.top / read.size.height,
              box.right / read.size.width,
              box.bottom / read.size.height,
            ),
        ],
      );
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'words of a picture');
      if (!gone()) botToast(l10n.learning_read_failed);
    } finally {
      if (mounted) setState(() => _reading = null);
    }
  }

  Future<(int, int)?> _wordAt(String text, int at) => wordAt(
    text,
    at,
    segment: (line, at) => lookupChannel<String>('wordAt', {
      'text': line,
      'at': at,
    }).then<String?>((word) => word, onError: (Object _) => null),
  );

  @override
  Widget build(BuildContext context) {
    final (tappable, hidden, plain) = ref.watch(
      learningProvider.select(
        (o) => (o.tapSubtitle, o.hiddenLine, o.plainSubtitles),
      ),
    );
    // Asked for early, so that a held finger does not wait for it.
    if (tappable) ref.watch(pictureReaderProvider);
    final style = subtitleTextStyle(ref);
    final chosen = context.shiori.color.chosen;
    return ListenableBuilder(
      listenable: Listenable.merge([
        lines,
        widget.controlsShown,
        widget.fit,
        playerLocked,
      ]),
      builder: (context, _) => !lines.appDraws
          ? const SizedBox.shrink()
          : StreamBuilder<List<String>>(
              stream: lines.player.stream.subtitle,
              initialData: lines.player.state.subtitle,
              builder: (context, snapshot) {
                final said = snapshot.data ?? const <String>[];
                String at(int i) {
                  if (i >= said.length) return '';
                  final text = [
                    for (final row in said[i].split('\n'))
                      if (row.trim().isNotEmpty) row.trim(),
                  ].join('\n');
                  return plain ? plainSubtitle(text) : text;
                }

                final first = lines.firstByMpv ? '' : at(0);
                final second = lines.second == null ? '' : at(1);
                final lift =
                    widget.controlsShown.value &&
                        !widget.panelOpen &&
                        !isDesktop &&
                        !isTv
                    ? MediaQuery.viewPaddingOf(context).bottom + 128
                    : 0.0;
                // A TV's remote has nothing to hold a line with.
                final covers = hidden && !isTv;
                return LayoutBuilder(
                  builder: (context, box) {
                    final scale = TextScaler.linear(
                      subtitleScaleFor(box.biggest),
                    );
                    // mpv draws into the picture, so the app's lines stand
                    // there too; without libass they stay where they were.
                    final below = lines.useLibass
                        ? math.max(
                                0.0,
                                box.maxHeight - _picture(box.biggest).bottom,
                              ) +
                              ShioriSpace.s8
                        : ShioriSpace.s24;
                    Widget line(String text, {required bool second}) {
                      final word = lines.word;
                      return _Line(
                        text,
                        style: second
                            ? style.copyWith(
                                color: secondLineColor,
                                fontSize: style.fontSize! * _secondSize,
                                fontWeight: FontWeight.w500,
                              )
                            : style,
                        scale: scale,
                        mark:
                            word != null &&
                                word.second == second &&
                                word.line == text
                            ? (word.start, word.end)
                            : null,
                        markColor: chosen,
                        onWord: !tappable || isTv || playerLocked.value
                            ? null
                            : (at) => unawaited(
                                _look(context, text, at, second: second),
                              ),
                      );
                    }

                    final Widget words =
                        covers &&
                            !lines.revealed &&
                            lines.card.value == null &&
                            (first.isNotEmpty || second.isNotEmpty)
                        ? const _Plate()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (first.isNotEmpty) line(first, second: false),
                              if (second.isNotEmpty) line(second, second: true),
                            ],
                          );
                    // No Material: it would take the taps of the buttons under.
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final mark in lines.marks)
                          _Mark(mark, _picture(box.biggest), chosen),
                        Align(
                          alignment: Alignment.bottomCenter,
                          // The picture's place is followed at once; only the
                          // step over the controls moves.
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              ShioriSpace.s16,
                              0,
                              ShioriSpace.s16,
                              below,
                            ),
                            child: AnimatedPadding(
                              duration: ShioriMotion.of(
                                context,
                                ShioriMotion.fast,
                              ),
                              padding: EdgeInsets.only(
                                bottom: math.max(0.0, lift - below),
                              ),
                              child: covers ? _Held(lines, words) : words,
                            ),
                          ),
                        ),
                        if (_reading case final finger?)
                          Positioned(
                            left: finger.dx - ShioriSpace.s16,
                            top: finger.dy - ShioriSpace.s16,
                            width: ShioriSpace.s32,
                            height: ShioriSpace.s32,
                            child: const IgnorePointer(
                              child: CircularProgressIndicator(strokeWidth: 3),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
    );
  }

  Future<void> _look(
    BuildContext context,
    String text,
    int at, {
    required bool second,
  }) async {
    final found = await _wordAt(text, at);
    final manga = widget.episode.manga.value;
    if (found == null || manga == null || !context.mounted) return;
    final (start, end) = found;
    final language = second
        ? lines.second?.language
        : lines.player.state.track.subtitle.language;
    final sentence = text.replaceAll('\n', ' ');
    var around = lines.around(text, second: second);
    if (ref.read(learningProvider).plainSubtitles) {
      around = plainSubtitle(around);
    }
    lines.open(
      BookLookup(
        text: text.substring(start, end),
        manga: manga,
        chapter: widget.episode,
        place: placeOfTime(lines.player.state.position),
        lang: language == null || language == 'auto' ? '' : language,
        sentence: sentence,
        sentenceAt: start,
        paragraph: around,
        picture: lines.frame,
      ),
      word: (second: second, start: start, end: end, line: text),
    );
  }
}

/// A word read in the picture, marked where it stands.
class _Mark extends StatelessWidget {
  const _Mark(this.parts, this.picture, this.color);

  final Rect parts;
  final Rect picture;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
    left: picture.left + parts.left * picture.width,
    top: picture.top + parts.top * picture.height,
    width: parts.width * picture.width,
    height: parts.height * picture.height,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(ShioriShape.badge),
        ),
      ),
    ),
  );
}

/// What covers the line until it is held.
class _Plate extends StatelessWidget {
  const _Plate();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: ShioriSpace.s24),
      padding: const EdgeInsets.all(ShioriSpace.s8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(ShioriShape.cover),
      ),
      child: Text(
        context.l10n.learning_hold_to_see,
        textAlign: TextAlign.center,
        style: context.shiori.caption.copyWith(
          color: context.shiori.color.fgMuted,
        ),
      ),
    ),
  );
}

/// Opens the covered [child] while a finger rests on it. It stands whatever
/// it holds, so that the finger's lifting is still heard of; a tap or a swipe
/// stays the video's.
class _Held extends StatelessWidget {
  const _Held(this.lines, this.child);

  final PlayerLines lines;
  final Widget child;

  @override
  Widget build(BuildContext context) => _PassesThrough(
    child: RawGestureDetector(
      gestures: {
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(duration: ShioriMotion.fast),
              (hold) => hold
                ..onLongPressStart = ((_) =>
                    lines.reveal(locked: playerLocked.value))
                ..onLongPressEnd = ((_) => lines.letGo())
                ..onLongPressCancel = lines.letGo,
            ),
      },
      child: child,
    ),
  );
}

class _Line extends StatefulWidget {
  const _Line(
    this.text, {
    required this.style,
    required this.scale,
    required this.mark,
    required this.markColor,
    required this.onWord,
  });

  final String text;
  final TextStyle style;
  final TextScaler scale;
  final (int, int)? mark;
  final Color markColor;

  /// Told the letter tapped; null where a tap is the video's.
  final ValueChanged<int>? onWord;

  @override
  State<_Line> createState() => _LineState();
}

class _LineState extends State<_Line> {
  final _text = GlobalKey();

  /// The letter under [position], null beside them.
  int? _letterAt(Offset position) {
    final paragraph = _text.currentContext?.findRenderObject();
    if (paragraph is! RenderParagraph) return null;
    final at = paragraph.globalToLocal(position);
    final near = paragraph.getPositionForOffset(at).offset;
    for (final i in [near, near - 1]) {
      if (!isWordAt(widget.text, i)) continue;
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: i, extentOffset: i + 1),
      );
      if (boxes.any((b) => b.toRect().inflate(ShioriSpace.s4).contains(at))) {
        return i;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final onWord = widget.onWord;
    final mark = widget.mark;
    final child = Text.rich(
      key: _text,
      mark == null
          ? TextSpan(text: text)
          : TextSpan(
              children: [
                TextSpan(text: text.substring(0, mark.$1)),
                TextSpan(
                  text: text.substring(mark.$1, mark.$2),
                  style: TextStyle(backgroundColor: widget.markColor),
                ),
                TextSpan(text: text.substring(mark.$2)),
              ],
            ),
      style: widget.style,
      textScaler: widget.scale,
      textAlign: TextAlign.center,
      textDirection: directionOf(text),
    );
    if (onWord == null) return IgnorePointer(child: child);
    return _PassesThrough(
      child: RawGestureDetector(
        gestures: {
          _WordTap: GestureRecognizerFactoryWithHandlers<_WordTap>(
            _WordTap.new,
            (tap) => tap
              ..letterAt = _letterAt
              ..onLetter = onWord,
          ),
        },
        child: child,
      ),
    );
  }
}

/// A tap on a letter, won the moment the finger lifts, so that the video's
/// double tap does not hold it back; a hold and a swipe stay the video's.
class _WordTap extends TapGestureRecognizer {
  late int? Function(Offset position) letterAt;
  late ValueChanged<int> onLetter;
  int? _letter;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    _letter = letterAt(event.position);
    onTap = _letter == null ? null : () => onLetter(_letter!);
    return _letter != null && super.isPointerAllowed(event);
  }

  @override
  void handlePrimaryPointer(PointerEvent event) {
    super.handlePrimaryPointer(event);
    if (event is PointerUpEvent) resolve(GestureDisposition.accepted);
  }
}

/// Hears of a finger without keeping it from what lies under.
class _PassesThrough extends SingleChildRenderObjectWidget {
  const _PassesThrough({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderThrough();
}

class _RenderThrough extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) {
      hitTestChildren(result, position: position);
    }
    return false;
  }
}
