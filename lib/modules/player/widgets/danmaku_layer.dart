import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_find.dart';
import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/modules/settings/setting_segments.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// Where each comment is follows from the video's time alone, so they stop,
/// speed up and go back with it.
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
  Set<(double, String)> _keys = {};

  /// Counted up when comments went away, which places them all anew.
  int _placing = 0;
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
        ref.watch(episodeDanmakuProvider(widget.episode)).value ??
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
      if (!identical(all, _all)) {
        final keys = {for (final d in all) (d.time, d.text)};
        if (!keys.containsAll(_keys)) _placing++;
        _keys = keys;
      }
      _all = all;
      _filterKey = filterKey;
      _shown = filterDanmaku(all, options);
    }
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          // Only the video area, not the bars around it.
          final size = shownSize(
            widget.fit,
            Size(width.toDouble(), height.toDouble()),
            box.biggest,
          );
          final key = (_placing, filterKey, options, size, pixelRatio);
          if (key == _painterKey) {
            if (!identical(_painter?._added, _shown)) {
              _painter?.add(_shown);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _sync();
              });
            }
          } else {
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

/// Ems, near enough to keep comments apart; each character is measured once,
/// as laying out thousands of comments would hold the app.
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
       // 48 px at 1080p, kept readable on a phone held upright.
       fontSize =
           (size.height * 48 / 1080).clamp(14.0, 40.0) *
           options.fontScalePct /
           100,
       scrollSecs = 10 * 100 / options.speedPct,
       super(repaint: redraw) {
    _paint.color = Color.fromRGBO(0, 0, 0, options.opacityPct / 100);
    _rows = (size.height / laneHeight).floor();
    // The two lowest rows are the subtitles'.
    final lanes = min(
      (size.height * options.areaPct / 100 / laneHeight).floor(),
      _rows - 2,
    );
    _placer = DanmakuPlacer(
      width: size.width,
      // A small share of a small picture still has room for a line.
      lanes: max(1, lanes),
      scrollSecs: scrollSecs,
      most: options.maxOnScreen,
      repeats: !options.blockRepeat,
      // Half a character between one and the next.
      widthOf: (d) => (_emsOf(d.text, weight) + .5) * fontSize + outline,
    );
    add(shown);
  }

  late final DanmakuPlacer _placer;

  /// How many lines the picture holds.
  late final int _rows;
  List<Danmaku>? _added;

  /// Takes in what has arrived; what is on screen stays where it is.
  void add(List<Danmaku> shown) {
    if (identical(shown, _added)) return;
    _added = shown;
    _placer.add(shown);
  }

  final double pixelRatio;
  final VideoClock clock;
  final SeriesPicks picks;
  final FontWeight weight;
  final double outline;
  final double fontSize;

  /// How long one takes to cross the picture, in the video's time.
  final double scrollSecs;

  List<PlacedDanmaku> get placed => _placer.placed;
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
        // On the lines of the others, or it would lie across two of them.
        final row = p.atBottom ? _rows - 1 - p.lane : p.lane;
        final y = row * laneHeight;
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

/// Every setting of the comments, as Settings lists them.
class DanmakuSettingsSection extends ConsumerWidget {
  const DanmakuSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = _DanmakuRows(context, ref);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          rows.shown,
          rows.outline,
          rows.opacity,
          rows.size,
          rows.speed,
          rows.area,
          ...rows.rest,
        ],
      ),
    );
  }
}

/// The comments' settings under the picture they change: what is turned while
/// watching first, the rest a tap further.
class DanmakuPanel extends ConsumerStatefulWidget {
  const DanmakuPanel({super.key, required this.picks, required this.episode});

  /// The series' picks, which keep the comment delay.
  final SeriesPicks picks;
  final Chapter episode;

  @override
  ConsumerState<DanmakuPanel> createState() => _DanmakuPanelState();
}

class _DanmakuPanelState extends ConsumerState<DanmakuPanel> {
  bool _more = false;
  bool _find = false;

  @override
  Widget build(BuildContext context) {
    if (_find) {
      return DanmakuFind(
        episode: widget.episode,
        onBack: () => setState(() => _find = false),
      );
    }
    final l10n = context.l10n;
    final rows = _DanmakuRows(context, ref);
    final o = rows.o;
    return PicturePanel(
      title: _more ? l10n.more : l10n.danmaku,
      onBack: _more ? () => setState(() => _more = false) : null,
      trailing: _more
          ? null
          : Semantics(
              label: l10n.show_danmaku,
              child: Switch(
                value: o.enabled,
                onChanged: (v) => rows.set((o) => o.enabled = v),
              ),
            ),
      children: _more
          ? rows.rest
          : [
              rows.opacity,
              rows.size,
              rows.speed,
              rows.area,
              ListenableBuilder(
                listenable: widget.picks,
                builder: (context, _) => rows.delay(widget.picks),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ShioriSpace.s16,
                  ShioriSpace.s8,
                  ShioriSpace.s16,
                  ShioriSpace.s4,
                ),
                child: ShioriSegmentedControl<int>(
                  segments: [
                    ShioriSegment(value: 0, label: l10n.danmaku_no_outline),
                    ShioriSegment(value: 1, label: l10n.danmaku_outline_thin),
                    ShioriSegment(value: 2, label: l10n.danmaku_outline_thick),
                  ],
                  selected: o.outline,
                  onSelected: (v) => rows.set((o) => o.outline = v),
                ),
              ),
              DanmakuElsewhereRow(
                episode: widget.episode,
                onTap: () => setState(() => _find = true),
              ),
              ShioriSettingRow(
                title: l10n.more,
                arrow: true,
                onTap: () => setState(() => _more = true),
              ),
            ],
    );
  }
}

/// The way to the other sites' comments, saying how many came from them.
class DanmakuElsewhereRow extends ConsumerWidget {
  const DanmakuElsewhereRow({
    super.key,
    required this.episode,
    required this.onTap,
  });

  final Chapter episode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final count = ref.watch(danmakuElsewhereProvider(episode));
    return ShioriSettingRow(
      title: l10n.danmaku_other_sites,
      subtitle: count == 0
          ? null
          : l10n.danmaku_comments_count(commentCount(context, count)),
      arrow: true,
      onTap: onTap,
    );
  }
}

class _DanmakuRows {
  _DanmakuRows(this.context, WidgetRef ref)
    : o = ref.watch(danmakuOptionsStateProvider),
      _notifier = ref.read(danmakuOptionsStateProvider.notifier);

  final BuildContext context;
  final DanmakuOptions o;
  final DanmakuOptionsState _notifier;

  AppLocalizations get l10n => context.l10n;

  void set(void Function(DanmakuOptions o) apply) => _notifier.set(apply);

  static String _percent(int v) => '$v%';

  Widget _slider(
    String label,
    int value,
    int from,
    int to,
    int step,
    void Function(DanmakuOptions o, int v) apply, [
    String Function(int v)? text,
  ]) => ShioriSliderRow(
    inline: true,
    title: label,
    value: value.clamp(from, to).toDouble(),
    min: from.toDouble(),
    max: to.toDouble(),
    divisions: (to - from) ~/ step,
    valueLabel: (v) => (text ?? (v) => '$v')(v.round()),
    onChanged: (v) => set((o) => apply(o, v.round())),
  );

  Widget get shown => ShioriSwitchRow(
    title: l10n.show_danmaku,
    subtitle: l10n.show_danmaku_subtitle,
    value: o.enabled,
    onChanged: (v) => set((o) => o.enabled = v),
  );

  Widget get outline => SettingSegments<int>(
    title: l10n.danmaku_outline,
    value: o.outline,
    values: {
      0: l10n.danmaku_outline_none,
      1: l10n.danmaku_outline_thin,
      2: l10n.danmaku_outline_thick,
    },
    onChanged: (v) => set((o) => o.outline = v),
  );

  Widget get opacity => _slider(
    l10n.color_opacity,
    o.opacityPct,
    10,
    100,
    5,
    (o, v) => o.opacityPct = v,
    _percent,
  );

  Widget get size => _slider(
    l10n.danmaku_size,
    o.fontScalePct,
    50,
    200,
    10,
    (o, v) => o.fontScalePct = v,
    _percent,
  );

  Widget get speed => _slider(
    l10n.speed,
    o.speedPct,
    25,
    400,
    25,
    (o, v) => o.speedPct = v,
    _percent,
  );

  Widget get area => _slider(
    l10n.danmaku_area,
    o.areaPct,
    10,
    100,
    5,
    (o, v) => o.areaPct = v,
    _percent,
  );

  /// In half seconds.
  Widget delay(SeriesPicks picks) => Tooltip(
    message: l10n.danmaku_delay_hint,
    child: ShioriSliderRow(
      inline: true,
      title: l10n.danmaku_delay,
      value: (picks.commentDelaySecs * 2).roundToDouble(),
      min: -120,
      max: 120,
      divisions: 240,
      valueLabel: (v) => commentDelayLabel(l10n, v.round() / 2),
      stepTooltips: (l10n.decrease, l10n.increase),
      onChanged: (v) => picks.commentDelaySecs = v.round().clamp(-120, 120) / 2,
    ),
  );

  Widget _hide(
    String label,
    bool value,
    void Function(DanmakuOptions o, bool v) apply,
  ) => FilterChip(
    label: Text(label),
    selected: value,
    onSelected: (v) => set((o) => apply(o, v)),
  );

  List<Widget> get rest => [
    // No limit, stored as 0, is the most comments: at the right end.
    _slider(
      l10n.danmaku_density,
      o.maxOnScreen == 0 ? 210 : o.maxOnScreen,
      10,
      210,
      10,
      (o, v) => o.maxOnScreen = v > 200 ? 0 : v,
      (v) => v > 200 ? l10n.danmaku_no_limit : '$v',
    ),
    _slider(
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
      onChanged: (v) => set((o) => o.bold = v),
    ),
    ShioriSwitchRow(
      title: l10n.danmaku_white,
      value: o.blockColour,
      onChanged: (v) => set((o) => o.blockColour = v),
    ),
    SettingsSectionLabel(l10n.danmaku_hide_types),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: ShioriChips(
        children: [
          _hide(
            l10n.danmaku_scrolling,
            o.blockScroll,
            (o, v) => o.blockScroll = v,
          ),
          _hide(l10n.danmaku_top, o.blockTop, (o, v) => o.blockTop = v),
          _hide(
            l10n.danmaku_bottom,
            o.blockBottom,
            (o, v) => o.blockBottom = v,
          ),
          _hide(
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
        child: TextButton(onPressed: _notifier.reset, child: Text(l10n.reset)),
      ),
    ),
  ];
}
