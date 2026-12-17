import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/modules/anime/utils/player_labels.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/anime/widgets/settings/settings_rows.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// The episode's bullet comments over the video, under the controls. Where
/// each one is follows from the video's time alone: they stop with it, go
/// faster with it, and going back in it brings back what was on screen then.
class DanmakuLayer extends ConsumerStatefulWidget {
  const DanmakuLayer({
    super.key,
    required this.player,
    required this.episode,
    required this.fit,
    required this.picks,
  });

  final Player player;
  final Chapter episode;
  final BoxFit fit;

  /// The series' picks, whose comment delay shifts the comments.
  final SeriesPicks picks;

  @override
  ConsumerState<DanmakuLayer> createState() => _DanmakuLayerState();
}

class _DanmakuLayerState extends ConsumerState<DanmakuLayer>
    with SingleTickerProviderStateMixin {
  final _clock = VideoClock();
  final _redraw = _Redraw();
  late final Ticker _ticker;
  Duration _ticked = Duration.zero;

  List<Danmaku>? _all;
  Object? _filterKey;
  List<Danmaku> _shown = const [];
  Object? _painterKey;
  _DanmakuPainter? _painter;
  late final List<StreamSubscription> _subscriptions;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    widget.picks.addListener(_sync);
    final stream = widget.player.stream;
    void rebuild(_) {
      if (mounted) setState(() {});
    }

    _onPosition(widget.player.state.position);
    _subscriptions = [
      stream.position.listen(_onPosition),
      stream.playing.listen((_) => _sync()),
      stream.buffering.listen((_) => _sync()),
      stream.width.listen(rebuild),
      stream.height.listen(rebuild),
    ];
  }

  @override
  void dispose() {
    widget.picks.removeListener(_sync);
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _ticker.dispose();
    _painter?.dispose();
    _redraw.dispose();
    super.dispose();
  }

  void _onPosition(Duration position) {
    _clock.hear(position.inMicroseconds / 1e6);
    _sync();
  }

  /// Frames come only while the video plays with comments on screen; else each
  /// change draws once.
  void _sync() {
    final PlayerState(:playing, :buffering) = widget.player.state;
    final runs = playing && !buffering;
    if (_ticker.isActive) {
      if (runs) return;
      _ticker.stop();
    }
    _clock.step(0);
    final painter = _painter;
    if (painter == null) return;
    final showing = painter.showing;
    if (runs && showing) {
      _ticked = Duration.zero;
      _ticker.start();
    }
    if (showing || painter.showed) _redraw.now();
  }

  void _tick(Duration elapsed) {
    final passed = (elapsed - _ticked).inMicroseconds / 1e6;
    _ticked = elapsed;
    _clock.step(passed * widget.player.state.rate);
    _redraw.now();
    if (!(_painter?.showing ?? false)) _ticker.stop();
  }

  void _setPainter(_DanmakuPainter? painter) {
    _painter?.dispose();
    _painter = painter;
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(danmakuOptionsStateProvider);
    final all =
        ref.watch(getDanmakuProvider(episode: widget.episode)).value ??
        const <Danmaku>[];
    // None before the video has a size: it would lay them over the loading
    // screen, at the screen's size.
    final PlayerState(:width, :height) = widget.player.state;
    if (!options.enabled || all.isEmpty || width == null || height == null) {
      _setPainter(null);
      _painterKey = null;
      return const SizedBox.shrink();
    }
    final filterKey = (
      options.blockScroll,
      options.blockTop,
      options.blockBottom,
      options.blockColour,
      options.blockRepeat,
      options.minWeight,
    );
    if (!identical(all, _all) || filterKey != _filterKey) {
      _all = all;
      _filterKey = filterKey;
      _shown = filterDanmaku(all, options);
    }
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          // Only the video area, not the bars around it.
          final screen = box.biggest;
          final video = applyBoxFit(
            widget.fit,
            Size(width.toDouble(), height.toDouble()),
            screen,
          ).destination;
          final size = Size(
            min(video.width, screen.width),
            min(video.height, screen.height),
          );
          final key = (_shown, options, size, pixelRatio);
          if (key != _painterKey) {
            _painterKey = key;
            _setPainter(
              _DanmakuPainter(
                shown: _shown,
                options: options,
                size: size,
                pixelRatio: pixelRatio,
                clock: _clock,
                picks: widget.picks,
                redraw: _redraw,
              ),
            );
          }
          return Center(
            child: ClipRect(
              child: RepaintBoundary(
                child: CustomPaint(size: size, painter: _painter),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Redraw extends ChangeNotifier {
  void now() => notifyListeners();
}

/// How wide [text] is, in ems, near enough to keep comments apart. Each
/// character is measured once: laying out the thousands of comments of an
/// episode would hold the app for a second.
double _emsOf(String text, FontWeight weight) {
  final known = _ems[weight] ??= {};
  var ems = 0.0;
  for (final rune in text.runes) {
    ems += known[rune] ??= rune >= 0x2E80 && rune < 0xFFF0
        ? 1 // Chinese, Japanese and Korean are all square.
        : _measure(String.fromCharCode(rune), weight);
  }
  return ems;
}

final _ems = <FontWeight, Map<int, double>>{};

double _measure(String character, FontWeight weight) {
  // shiori: only measured
  final line = _line(character, ui.TextStyle(fontSize: 20), weight);
  final ems = line.maxIntrinsicWidth / 20;
  line.dispose();
  return ems;
}

ui.Paragraph _line(String text, ui.TextStyle style, FontWeight weight) =>
    (ui.ParagraphBuilder(
            ui.ParagraphStyle(
              textDirection: TextDirection.ltr,
              fontWeight: weight,
              maxLines: 1,
            ),
          )
          ..pushStyle(style)
          ..addText(text))
        .build()
      ..layout(const ui.ParagraphConstraints(width: double.infinity));

/// Draws the comments on screen at the clock's time. Each one's text is drawn
/// into a picture once, the first time it shows.
class _DanmakuPainter extends CustomPainter {
  _DanmakuPainter({
    required List<Danmaku> shown,
    required DanmakuOptions options,
    required Size size,
    required this.pixelRatio,
    required this.clock,
    required this.picks,
    required Listenable redraw,
  }) : weight = options.bold ? FontWeight.w700 : FontWeight.w400,
       outline = const [0.0, 1.5, 3.0][options.outline.clamp(0, 2)],
       // AoWave's 48 px at 1080p, kept readable on a phone held upright.
       fontSize =
           (size.height * 48 / 1080).clamp(14.0, 40.0) *
           options.fontScalePct /
           100,
       scrollSecs = 10 * 100 / options.speedPct,
       super(repaint: redraw) {
    _paint.color = Color.fromRGBO(0, 0, 0, options.opacityPct / 100);
    // All of the picture leaves the lowest lane to the subtitles.
    final lanes =
        (size.height * options.areaPct / 100 / laneHeight).floor() -
        (options.areaPct == 100 ? 1 : 0);
    placed = placeDanmaku(
      shown,
      width: size.width,
      // A small share of a small picture still has room for a line.
      lanes: max(1, lanes),
      scrollSecs: scrollSecs,
      most: options.maxOnScreen,
      // Half a character between one and the next.
      widthOf: (d) => (_emsOf(d.text, weight) + .5) * fontSize + outline,
    );
  }

  final double pixelRatio;
  final VideoClock clock;
  final SeriesPicks picks;
  final FontWeight weight;
  final double outline;
  final double fontSize;

  /// How long one takes to cross the picture, in the video's time.
  final double scrollSecs;

  late final List<PlacedDanmaku> placed;
  final _drawn = <PlacedDanmaku, (ui.Image, Size)>{};
  final _paint = Paint()..filterQuality = FilterQuality.low;

  double get laneHeight => fontSize * 1.6;

  /// Whether any was on screen when this last drew.
  bool get showed => _drawn.isNotEmpty;

  /// Whether any is on screen now.
  bool get showing => _onScreen().isNotEmpty;

  /// The comments' own time now.
  double get _now => clock.now - picks.commentDelaySecs;

  /// The share of its time on screen that [p] has behind it at [now]; it
  /// shows from 0 up to 1.
  double _passed(PlacedDanmaku p, double now) =>
      (now - p.comment.time) / (p.scrolls ? scrollSecs : danmakuStandSecs);

  Iterable<PlacedDanmaku> _onScreen() sync* {
    final now = _now;
    // The first one that may still be there.
    final since = now - max(scrollSecs, danmakuStandSecs);
    var i = 0, end = placed.length;
    while (i < end) {
      final mid = (i + end) >> 1;
      placed[mid].comment.time <= since ? i = mid + 1 : end = mid;
    }
    for (; i < placed.length && placed[i].comment.time <= now; i++) {
      if (_passed(placed[i], now) < 1) yield placed[i];
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final now = _now;
    double onPixel(double v) => (v * pixelRatio).roundToDouble() / pixelRatio;
    _drawn.removeWhere((p, drawn) {
      final passed = _passed(p, now);
      if (passed >= 0 && passed < 1) return false;
      drawn.$1.dispose();
      return true;
    });
    // Those that stand go over those that scroll.
    for (final scrolls in const [true, false]) {
      for (final p in _onScreen()) {
        if (p.scrolls != scrolls) continue;
        final (image, own) = _drawn[p] ??= _draw(p.comment);
        final x = scrolls
            ? size.width - _passed(p, now) * (size.width + own.width)
            : onPixel((size.width - own.width) / 2);
        final y = p.atBottom
            ? size.height - p.lane * laneHeight - own.height
            : p.lane * laneHeight;
        canvas.drawImageRect(
          image,
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
          Offset(x, onPixel(y)) & own,
          _paint,
        );
      }
    }
  }

  /// [d]'s text with its outline, and the size it has on screen.
  (ui.Image, Size) _draw(Danmaku d) {
    final color = Color(0xFF000000 | d.color);
    final text = _line(
      d.text,
      ui.TextStyle(color: color, fontSize: fontSize),
      weight,
    );
    final size = Size(
      // Some are made of characters without a width.
      max(1, text.maxIntrinsicWidth) + outline,
      text.height + outline,
    );
    // The largest picture an older phone can draw.
    final scale = min(pixelRatio, 8192 / size.width);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    final at = Offset(outline / 2, outline / 2);
    if (outline > 0) {
      final around = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = outline;
      if (d.colorful) {
        around.shader = const LinearGradient(
          // shiori: the site's colors for such comments
          colors: [Color(0xFFF2509E), Color(0xFF308BCD)],
        ).createShader(Offset.zero & size);
      } else {
        // White around a color that black would drown.
        around.color = color.computeLuminance() < 0.18
            ? Colors.white
            : Colors.black;
      }
      final line = _line(
        d.text,
        ui.TextStyle(foreground: around, fontSize: fontSize),
        weight,
      );
      canvas.drawParagraph(line, at);
      line.dispose();
    }
    canvas.drawParagraph(text, at);
    text.dispose();
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (size.width * scale).ceil(),
      (size.height * scale).ceil(),
    );
    picture.dispose();
    return (image, Size(image.width / scale, image.height / scale));
  }

  void dispose() {
    for (final (image, _) in _drawn.values) {
      image.dispose();
    }
    _drawn.clear();
  }

  @override
  bool shouldRepaint(_DanmakuPainter old) => old != this;
}

/// The player settings' Danmaku section, with AoWave's options, ranges and
/// defaults.
class DanmakuSettingsSection extends ConsumerWidget {
  const DanmakuSettingsSection({super.key, required this.picks});

  /// The series' picks, which keep the comment delay.
  final SeriesPicks picks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final o = ref.watch(danmakuOptionsStateProvider);
    final notifier = ref.read(danmakuOptionsStateProvider.notifier);
    String percent(int v) => '$v%';

    /// [control] beside its name, or below it where large text leaves the
    /// two no room on one line.
    Widget named(String label, Widget control, {String? value}) {
      final name = Text(
        label,
        style: tokens.text.row.copyWith(color: tokens.color.fgMuted),
      );
      final figure = value == null
          ? null
          : Text(
              value,
              textAlign: TextAlign.end,
              style: tokens.caption.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            );
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        child: MediaQuery.textScalerOf(context).scale(10) > 13
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: name),
                      ?figure,
                    ],
                  ),
                  control,
                ],
              )
            : Row(
                children: [
                  SizedBox(width: 96, child: name),
                  Expanded(child: control),
                  if (figure != null) SizedBox(width: 48, child: figure),
                ],
              ),
      );
    }

    Widget slider(
      String label,
      int value,
      int from,
      int to,
      int step,
      void Function(DanmakuOptions o, int v) apply, [
      String Function(int v)? text,
    ]) {
      final figure = (text ?? (v) => '$v')(value);
      return named(
        label,
        Slider(
          value: value.clamp(from, to).toDouble(),
          min: from.toDouble(),
          max: to.toDouble(),
          divisions: (to - from) ~/ step,
          label: figure,
          onChanged: (v) => notifier.set((o) => apply(o, v.round())),
        ),
        value: figure,
      );
    }

    Widget hide(
      String label,
      bool value,
      void Function(DanmakuOptions o, bool v) apply,
    ) => FilterChip(
      label: Text(label),
      selected: value,
      onSelected: (v) => notifier.set((o) => apply(o, v)),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShioriSwitchRow(
            title: l10n.show_danmaku,
            subtitle: l10n.show_danmaku_subtitle,
            value: o.enabled,
            onChanged: (v) => notifier.set((o) => o.enabled = v),
          ),
          ListenableBuilder(
            listenable: picks,
            builder: (context, _) {
              final halves = (picks.commentDelaySecs * 2).round();
              void set(int v) =>
                  picks.commentDelaySecs = v.clamp(-120, 120) / 2;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsStepperRow(
                    label: l10n.danmaku_delay,
                    value: commentDelayLabel(halves / 2),
                    onDecrement: () => set(halves - 1),
                    onIncrement: () => set(halves + 1),
                  ),
                  Slider(
                    value: halves.toDouble(),
                    min: -120,
                    max: 120,
                    divisions: 240,
                    label: commentDelayLabel(halves / 2),
                    onChanged: (v) => set(v.round()),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s16,
                    ),
                    child: Text(
                      l10n.danmaku_delay_hint,
                      style: tokens.caption.copyWith(
                        color: tokens.color.fgMuted,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
            child: named(
              l10n.danmaku_outline,
              ShioriSegmentedControl<int>(
                segments: [
                  ShioriSegment(value: 0, label: l10n.danmaku_outline_none),
                  ShioriSegment(value: 1, label: l10n.danmaku_outline_thin),
                  ShioriSegment(value: 2, label: l10n.danmaku_outline_thick),
                ],
                selected: o.outline,
                onSelected: (v) => notifier.set((o) => o.outline = v),
              ),
            ),
          ),
          slider(
            l10n.color_opacity,
            o.opacityPct,
            10,
            100,
            5,
            (o, v) => o.opacityPct = v,
            percent,
          ),
          slider(
            l10n.danmaku_size,
            o.fontScalePct,
            50,
            200,
            10,
            (o, v) => o.fontScalePct = v,
            percent,
          ),
          slider(
            l10n.speed,
            o.speedPct,
            25,
            400,
            25,
            (o, v) => o.speedPct = v,
            percent,
          ),
          slider(
            l10n.danmaku_area,
            o.areaPct,
            10,
            100,
            5,
            (o, v) => o.areaPct = v,
            percent,
          ),
          // No limit, stored as 0, is the most comments: at the right end.
          slider(
            l10n.danmaku_density,
            o.maxOnScreen == 0 ? 210 : o.maxOnScreen,
            10,
            210,
            10,
            (o, v) => o.maxOnScreen = v > 200 ? 0 : v,
            (v) => v > 200 ? l10n.danmaku_no_limit : '$v',
          ),
          slider(
            l10n.danmaku_hide_spam,
            o.minWeight,
            0,
            11,
            1,
            (o, v) => o.minWeight = v,
          ),
          ShioriSwitchRow(
            title: l10n.bold,
            value: o.bold,
            onChanged: (v) => notifier.set((o) => o.bold = v),
          ),
          ShioriSwitchRow(
            title: l10n.danmaku_white,
            value: o.blockColour,
            onChanged: (v) => notifier.set((o) => o.blockColour = v),
          ),
          SettingsSectionLabel(l10n.danmaku_hide_types),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            child: Wrap(
              spacing: ShioriSpace.s8,
              runSpacing: ShioriSpace.s8,
              children: [
                hide(
                  l10n.danmaku_scrolling,
                  o.blockScroll,
                  (o, v) => o.blockScroll = v,
                ),
                hide(l10n.danmaku_top, o.blockTop, (o, v) => o.blockTop = v),
                hide(
                  l10n.danmaku_bottom,
                  o.blockBottom,
                  (o, v) => o.blockBottom = v,
                ),
                hide(
                  l10n.danmaku_repeats,
                  o.blockRepeat,
                  (o, v) => o.blockRepeat = v,
                ),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
              child: TextButton(
                onPressed: notifier.reset,
                child: Text(l10n.reset),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
